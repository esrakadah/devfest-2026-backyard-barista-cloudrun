#!/usr/bin/env python3
"""Intent-only BFF evaluator for the Backyard Barista game.

Accepts only ``{cityId, ingredientIds}`` from the browser, validates both against
server-side allowlists, constructs the stateless Gemini prompt and schema on the
server, injects ``GEMINI_API_KEY`` in process memory, and enforces the taste
invariant before returning a clean review JSON object.
"""

from __future__ import annotations

from http import HTTPStatus
import json
import os
import socket
import time
import urllib.error
import urllib.request

DEFAULT_EDITIONS_PATH = "/opt/barista/city_editions.json"
FALLBACK_EDITIONS_PATH = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..",
    "assets",
    "editions",
    "city_editions.json",
)
DEFAULT_GEMINI_MODEL = "gemini-3.5-flash-lite"
GEMINI_API_BASE = "https://generativelanguage.googleapis.com/v1beta/models"

MAX_INGREDIENTS_PER_TRAY = 8
MIN_RATING_STARS = 1
MAX_RATING_STARS = 5
MAX_CITY_BONUS_TIP = 50
ALLOWED_VERDICTS = ("sweet_perfection", "salty_sabotage", "spicy_chaos")
ALLOWED_FACES = ("happy", "shocked", "salty_disgusted")
PROMPT_LANGUAGE_NAMES = {
    "tr": "Turkish (Türkçe)",
    "en": "English",
}
GEMINI_TIMEOUT_SECONDS = 8
ALLOWED_REQUEST_KEYS = frozenset({"cityId", "ingredientIds"})

INGREDIENT_CATALOG: dict[str, dict[str, str]] = {
    "espresso": {"id": "espresso", "titleEn": "Double Espresso", "prankKind": "none"},
    "milk": {"id": "milk", "titleEn": "Steamed Milk", "prankKind": "none"},
    "menengic_coffee": {
        "id": "menengic_coffee",
        "titleEn": "Menengiç Pistachio Coffee",
        "prankKind": "none",
    },
    "croissant": {"id": "croissant", "titleEn": "Butter Croissant", "prankKind": "none"},
    "san_sebastian": {
        "id": "san_sebastian",
        "titleEn": "San Sebastian Cheesecake",
        "prankKind": "none",
    },
    "baklava": {"id": "baklava", "titleEn": "Pistachio Baklava", "prankKind": "none"},
    "izmir_bomba": {"id": "izmir_bomba", "titleEn": "İzmir Bomba", "prankKind": "none"},
    "custom_katmer_roll": {
        "id": "custom_katmer_roll",
        "titleEn": "AI Custom: Katmer Roll",
        "prankKind": "none",
    },
    "sugar_jar": {
        "id": "sugar_jar",
        "titleEn": "Sweet Sugar (Şeker)",
        "prankKind": "none",
    },
    "salt_shaker": {
        "id": "salt_shaker",
        "titleEn": "Salt Shaker (Tuz!)",
        "prankKind": "salt",
    },
    "chili_sauce": {
        "id": "chili_sauce",
        "titleEn": "Red Glaze / Chili Sauce",
        "prankKind": "chili",
    },
    "custom_isot_pepper": {
        "id": "custom_isot_pepper",
        "titleEn": "AI Flakes: İsot Pepper",
        "prankKind": "chili",
    },
}

_editions_cache: dict[str, dict[str, object]] | None = None


class JudgeValidationError(ValueError):
    """Raised when an incoming judge request fails server-side allowlist validation."""

    def __init__(self, code: str) -> None:
        super().__init__(code)
        self.code = code


def load_city_editions() -> dict[str, dict[str, object]]:
    """Loads city edition metadata once from disk."""
    global _editions_cache
    if _editions_cache is not None:
        return _editions_cache

    configured_path = os.environ.get("CITY_EDITIONS_PATH", "").strip()
    candidate_paths = [
        path
        for path in (configured_path, DEFAULT_EDITIONS_PATH, FALLBACK_EDITIONS_PATH)
        if path
    ]
    for path in candidate_paths:
        if os.path.isfile(path):
            with open(path, encoding="utf-8") as handle:
                decoded = json.load(handle)
            editions = decoded.get("editions")
            if isinstance(editions, dict):
                _editions_cache = editions
                return editions

    raise FileNotFoundError("Could not locate city_editions.json for judge BFF")


def validate_judge_request(payload: object) -> tuple[dict[str, object], list[dict[str, str]]]:
    """Validates an intent-only judge payload against server allowlists."""
    if not isinstance(payload, dict):
        raise JudgeValidationError("invalid_request_schema")
    if not set(payload.keys()).issubset(ALLOWED_REQUEST_KEYS):
        raise JudgeValidationError("invalid_request_schema")

    city_id = payload.get("cityId")
    editions = load_city_editions()
    if not isinstance(city_id, str) or city_id not in editions:
        raise JudgeValidationError("unknown_city")

    ingredient_ids = payload.get("ingredientIds")
    if (
        not isinstance(ingredient_ids, list)
        or not (1 <= len(ingredient_ids) <= MAX_INGREDIENTS_PER_TRAY)
    ):
        raise JudgeValidationError("unknown_ingredient")

    ingredients: list[dict[str, str]] = []
    for item_id in ingredient_ids:
        if not isinstance(item_id, str) or item_id not in INGREDIENT_CATALOG:
            raise JudgeValidationError("unknown_ingredient")
        ingredients.append(INGREDIENT_CATALOG[item_id])

    city = editions[city_id]
    if not isinstance(city, dict):
        raise JudgeValidationError("unknown_city")
    return city, ingredients


def build_gemini_request(city: dict[str, object], ingredients: list[dict[str, str]]) -> dict[str, object]:
    """Builds the server-owned Gemini prompt, JSON schema, and minimal thinking config."""
    contains_salt = any(item["prankKind"] == "salt" for item in ingredients)
    contains_chili = any(item["prankKind"] == "chili" for item in ingredients)
    item_descriptions = ", ".join(
        f"{item['id']} ({item['titleEn']} / prank={item['prankKind']})"
        for item in ingredients
    )
    raw_language = str(city.get("defaultLanguage", "tr"))
    language_name = PROMPT_LANGUAGE_NAMES.get(raw_language, raw_language)
    city_name = str(city.get("cityName", ""))

    prompt_text = (
        f"You are the witty food & coffee critic at {city.get('eventTitle', '')} "
        f"({city.get('cafeSubtitle', '')}).\n"
        f"The 2-player barista team just served a tray with: [{item_descriptions}].\n"
        f"Active city: {city_name} ({city.get('flagEmoji', '')}).\n"
        f"Contains salt prank: {'true' if contains_salt else 'false'}. "
        f"Contains chili prank: {'true' if contains_chili else 'false'}.\n"
        f"If a salt or chili prank item is present in a sweet order, you MUST return "
        f'ratingStars={MIN_RATING_STARS}, tasteVerdict="salty_sabotage" (or "spicy_chaos"), '
        f'customerFace="salty_disgusted" (or "shocked"), and a hilarious roast referencing {city_name}.\n'
        f"Otherwise return ratingStars={MAX_RATING_STARS}, "
        f'tasteVerdict="sweet_perfection", customerFace="happy", and a warm local compliment.\n'
        f"Write in {language_name} only: headline at most 6 words, "
        f"customerReaction one sentence of at most 20 words."
    )

    return {
        "contents": [{"parts": [{"text": prompt_text}]}],
        "generationConfig": {
            "responseMimeType": "application/json",
            "thinkingConfig": {"thinkingLevel": "MINIMAL"},
            "responseSchema": {
                "type": "OBJECT",
                "properties": {
                    "ratingStars": {"type": "INTEGER"},
                    "tasteVerdict": {
                        "type": "STRING",
                        "format": "enum",
                        "enum": list(ALLOWED_VERDICTS),
                    },
                    "customerFace": {
                        "type": "STRING",
                        "format": "enum",
                        "enum": list(ALLOWED_FACES),
                    },
                    "headline": {"type": "STRING"},
                    "customerReaction": {"type": "STRING"},
                    "cityBonusTip": {"type": "INTEGER"},
                },
                "required": [
                    "ratingStars",
                    "tasteVerdict",
                    "customerFace",
                    "headline",
                    "customerReaction",
                    "cityBonusTip",
                ],
            },
        },
    }


def parse_and_guard_review(
    raw_review: object,
    *,
    contains_salt: bool,
    contains_chili: bool,
) -> dict[str, object] | None:
    """Validates strict field types, bounds, and the deterministic prank invariant."""
    if not isinstance(raw_review, dict):
        return None

    verdict = raw_review.get("tasteVerdict")
    face = raw_review.get("customerFace")
    stars = raw_review.get("ratingStars")
    headline = raw_review.get("headline")
    reaction = raw_review.get("customerReaction")
    tip = raw_review.get("cityBonusTip")

    if (
        verdict not in ALLOWED_VERDICTS
        or face not in ALLOWED_FACES
        or type(stars) is not int
        or not (MIN_RATING_STARS <= stars <= MAX_RATING_STARS)
        or not isinstance(headline, str)
        or not headline.strip()
        or not isinstance(reaction, str)
        or not reaction.strip()
        or type(tip) is not int
    ):
        return None

    if not contains_salt and not contains_chili:
        if verdict != "sweet_perfection" or stars != MAX_RATING_STARS:
            return None
    else:
        matches_prank = (contains_salt and verdict == "salty_sabotage") or (
            contains_chili and verdict == "spicy_chaos"
        )
        if not matches_prank or stars != MIN_RATING_STARS:
            return None

    return {
        "ratingStars": stars,
        "tasteVerdict": verdict,
        "customerFace": face,
        "headline": headline.strip(),
        "customerReaction": reaction.strip(),
        "cityBonusTip": max(0, min(MAX_CITY_BONUS_TIP, tip)),
    }


def _extract_gemini_json_text(payload: object) -> str | None:
    if not isinstance(payload, dict):
        return None
    candidates = payload.get("candidates")
    if not isinstance(candidates, list) or not candidates:
        return None
    first_candidate = candidates[0]
    if not isinstance(first_candidate, dict):
        return None
    content_node = first_candidate.get("content")
    if not isinstance(content_node, dict):
        return None
    parts = content_node.get("parts")
    if not isinstance(parts, list) or not parts:
        return None
    first_part = parts[0]
    if not isinstance(first_part, dict):
        return None
    text = first_part.get("text")
    return text if isinstance(text, str) and text.strip() else None


def evaluate_tray_via_gemini(
    payload: object,
    *,
    opener=None,
) -> tuple[int, dict[str, object], dict[str, str]]:
    """Validates an intent-only tray, calls Gemini with server credentials, and guards the reply."""
    try:
        city, ingredients = validate_judge_request(payload)
    except JudgeValidationError as exc:
        return HTTPStatus.BAD_REQUEST, {"error": exc.code}, {}

    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        return HTTPStatus.SERVICE_UNAVAILABLE, {"error": "gemini_not_configured"}, {}

    model = os.environ.get("GEMINI_MODEL", DEFAULT_GEMINI_MODEL).strip() or DEFAULT_GEMINI_MODEL
    endpoint_url = f"{GEMINI_API_BASE}/{model}:generateContent"
    request_body = build_gemini_request(city, ingredients)
    encoded_body = json.dumps(request_body).encode("utf-8")

    request = urllib.request.Request(
        endpoint_url,
        data=encoded_body,
        method="POST",
        headers={
            "Content-Type": "application/json",
            "x-goog-api-key": api_key,
        },
    )

    open_fn = opener if opener is not None else urllib.request.urlopen
    started_at = time.monotonic()

    def latency_headers() -> dict[str, str]:
        elapsed_ms = max(0, int((time.monotonic() - started_at) * 1000))
        return {"X-Judge-Latency-Ms": str(elapsed_ms)}

    try:
        with open_fn(request, timeout=GEMINI_TIMEOUT_SECONDS) as response:
            raw_body = response.read()
    except urllib.error.HTTPError as exc:
        status_code = exc.code
        exc.close()
        headers = latency_headers()
        if status_code == HTTPStatus.TOO_MANY_REQUESTS:
            return HTTPStatus.TOO_MANY_REQUESTS, {"error": "upstream_rate_limited"}, headers
        return HTTPStatus.BAD_GATEWAY, {"error": "upstream_failed"}, headers
    except (TimeoutError, socket.timeout):
        return HTTPStatus.GATEWAY_TIMEOUT, {"error": "upstream_timeout"}, latency_headers()
    except urllib.error.URLError as exc:
        if isinstance(exc.reason, (TimeoutError, socket.timeout)):
            return HTTPStatus.GATEWAY_TIMEOUT, {"error": "upstream_timeout"}, latency_headers()
        return HTTPStatus.BAD_GATEWAY, {"error": "upstream_failed"}, latency_headers()
    except Exception:  # noqa: BLE001
        return HTTPStatus.BAD_GATEWAY, {"error": "upstream_failed"}, latency_headers()

    headers = latency_headers()
    try:
        gemini_payload = json.loads(raw_body.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        return HTTPStatus.BAD_GATEWAY, {"error": "invalid_model_payload"}, headers

    raw_text = _extract_gemini_json_text(gemini_payload)
    if raw_text is None:
        return HTTPStatus.BAD_GATEWAY, {"error": "invalid_model_payload"}, headers

    try:
        raw_review = json.loads(raw_text)
    except json.JSONDecodeError:
        return HTTPStatus.BAD_GATEWAY, {"error": "invalid_model_payload"}, headers

    if not isinstance(raw_review, dict):
        return HTTPStatus.BAD_GATEWAY, {"error": "invalid_model_payload"}, headers

    contains_salt = any(item["prankKind"] == "salt" for item in ingredients)
    contains_chili = any(item["prankKind"] == "chili" for item in ingredients)
    required_keys = (
        "ratingStars",
        "tasteVerdict",
        "customerFace",
        "headline",
        "customerReaction",
        "cityBonusTip",
    )
    if not all(key in raw_review for key in required_keys):
        return HTTPStatus.BAD_GATEWAY, {"error": "invalid_model_payload"}, headers

    guarded = parse_and_guard_review(
        raw_review,
        contains_salt=contains_salt,
        contains_chili=contains_chili,
    )
    if guarded is None:
        return HTTPStatus.UNPROCESSABLE_ENTITY, {"error": "guard_rejected"}, headers

    return HTTPStatus.OK, guarded, headers
