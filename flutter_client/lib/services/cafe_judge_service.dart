import 'dart:async';
import 'dart:convert';

import 'package:backyard_barista_cloudrun/config/city_edition_controller.dart';
import 'package:backyard_barista_cloudrun/data/ingredients_catalog.dart';
import 'package:backyard_barista_cloudrun/models/cafe_review.dart';
import 'package:backyard_barista_cloudrun/models/judge_outcome.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

const int _httpOkStatus = 200;
const int _httpUnprocessableEntityStatus = 422;
const int _httpTooManyRequestsStatus = 429;
const int _httpGatewayTimeoutStatus = 504;
const int _sweetBonusTipAmount = 40;
const Duration _geminiRequestTimeout = Duration(seconds: 8);
const Duration _offlineBundleLoadTimeout = Duration(milliseconds: 250);

/// A warm gemma4:12b-it-qat on an M3 Pro writes ~15 tok/s with thinking off; with the word limits in the prompt a
/// verdict lands in 5-8.5 s, against 7.4-15 s without them (12 trays, measured 11 Nov 2026).
const Duration _localJudgeRequestTimeout = Duration(seconds: 15);

/// Gemma 4 12B ignored a bare "tr" code in 5 of 6 Gaziantep verdicts and answered in English
/// (measured 11 Nov 2026), so the prompt names the language.
const Map<String, String> _promptLanguageNames = <String, String>{
  'tr': 'Turkish (Türkçe)',
  'en': 'English',
};

/// The allowed verdicts and faces come from the Dart enums, so this schema, the Gemini schema and the parser
/// cannot drift apart.
final Map<String, dynamic> _localJudgeJsonSchema = <String, dynamic>{
  'type': 'object',
  'properties': <String, dynamic>{
    'ratingStars': <String, dynamic>{'type': 'integer', 'minimum': minCafeRatingStars, 'maximum': maxCafeRatingStars},
    'tasteVerdict': <String, dynamic>{'type': 'string', 'enum': TasteVerdict.modelJsonValues},
    'customerFace': <String, dynamic>{'type': 'string', 'enum': CustomerFaceState.jsonValues},
    'headline': <String, dynamic>{'type': 'string'},
    'customerReaction': <String, dynamic>{'type': 'string'},
    'cityBonusTip': <String, dynamic>{'type': 'integer'},
  },
  'required': <String>['ratingStars', 'tasteVerdict', 'customerFace', 'headline', 'customerReaction', 'cityBonusTip'],
};

/// Evaluates an assembled 2-player cafe tray using Gemini (`gemini-3.5-flash-lite`) structured JSON output,
/// then a local Gemma 4 through Ollama when [localJudgeUrl] is set, and finally
/// `assets/offline_fallback/mock_responses.json` when conference Wi-Fi drops.
///
/// When [geminiProxyPath] is set (the Cloud Run image sets `/api/judge`), requests send only
/// `{cityId, ingredientIds}` to the same-origin BFF, so prompt, schema, and API key stay on the server.
///
/// [localJudgeUrl] (for example `http://localhost:11434/api/chat`) is meant for the stage laptop: Ollama
/// accepts browser calls from a `localhost` origin and rejects the Cloud Run origin.
class CafeJudgeService {
  CafeJudgeService({
    required DateTime Function() clock,
    http.Client? httpClient,
    JudgeCircuitBreaker? circuitBreaker,
    this.geminiApiKey = const String.fromEnvironment('GEMINI_API_KEY'),
    this.geminiModel = const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-3.5-flash-lite',
    ),
    this.geminiProxyPath = const String.fromEnvironment('GEMINI_PROXY_PATH'),
    this.forceOfflineMode = const bool.fromEnvironment('OFFLINE_MODE'),
    this.localJudgeUrl = const String.fromEnvironment('LOCAL_JUDGE_URL'),
    this.localJudgeModel = const String.fromEnvironment(
      'LOCAL_JUDGE_MODEL',
      defaultValue: 'gemma4:12b-it-qat',
    ),
  })  : _clock = clock,
        _httpClient = httpClient,
        _circuitBreaker = circuitBreaker ?? JudgeCircuitBreaker(clock: clock);

  final DateTime Function() _clock;
  final http.Client? _httpClient;
  final JudgeCircuitBreaker _circuitBreaker;
  final String geminiApiKey;
  final String geminiModel;
  final String geminiProxyPath;

  /// Skips the cloud call only; the local judge still runs, which is the Wi-Fi-off stage case.
  final bool forceOfflineMode;
  final String localJudgeUrl;
  final String localJudgeModel;

  JudgeAttemptResult? _lastCloudAttempt;

  /// Circuit breaker governing cloud judge fallback under hall 429/timeout storms.
  JudgeCircuitBreaker get circuitBreaker => _circuitBreaker;

  /// Last typed outcome from the cloud tier (or circuit short-circuit), for observability and tests.
  JudgeAttemptResult? get lastCloudAttempt => _lastCloudAttempt;

  bool get _usesServerSideProxy => geminiProxyPath.trim().isNotEmpty;

  static Map<String, dynamic>? _cachedReviewsByCity;

  /// Evaluates the selected tray ingredients for the active [cityEdition].
  /// Enforces prank detection first (`salty_sabotage` / `spicy_chaos`), then verifies
  /// that all 3 cafe stations (Drink + Pastry + Sweet Sugar) are represented on the tray.
  Future<CafeReview> evaluateOrder({
    required List<CafeIngredient> selectedIngredients,
    required CityEditionConfig cityEdition,
    AssetBundle? bundle,
  }) async {
    final containsSaltPrank = selectedIngredients.any((item) => item.prankKind == 'salt');
    final containsChiliPrank = selectedIngredients.any((item) => item.prankKind == 'chili');
    final hasDrinkCourse = selectedIngredients.any((item) => item.category == IngredientCategory.drink);
    final hasFoodCourse = selectedIngredients.any((item) => item.category == IngredientCategory.food);
    final hasSweetCondiment = selectedIngredients.any(
      (item) => item.category == IngredientCategory.toppingOrPrank && !item.isPrankItem,
    );
    final isCompleteThreeCourseTray = hasDrinkCourse && hasFoodCourse && hasSweetCondiment;

    if (!containsSaltPrank && !containsChiliPrank && !isCompleteThreeCourseTray) {
      final isEnglish = cityEdition.defaultLanguage == 'en';
      final drinkCourseLabel = isEnglish ? 'Coffee/Drink' : 'Kahve/İçecek';
      final foodCourseLabel = isEnglish ? 'Pastry' : 'Tatlı';
      final sweetCondimentLabel = isEnglish ? 'Sweet Sugar' : 'Tatlı Şeker';
      final missingStations = <String>[
        if (!hasDrinkCourse) drinkCourseLabel,
        if (!hasFoodCourse) foodCourseLabel,
        if (!hasSweetCondiment) sweetCondimentLabel,
      ].join(' + ');

      return CafeReview(
        ratingStars: 3,
        tasteVerdict: TasteVerdict.incompleteTray,
        customerFace: CustomerFaceState.shocked,
        headline:
            isEnglish ? '${cityEdition.cityName}: Incomplete Tray!' : '${cityEdition.cityName}: Tepside Eksik Var!',
        customerReaction: isEnglish
            ? 'Wait a second! You forgot ($missingStations) on the tray. Plate all 3 stations for 5 stars!'
            : 'Usta tepside ($missingStations) eksik kalmış! 5 yıldız için içecek, tatlı ve şekeri birlikte dizin!',
        cityBonusTip: 0,
        evaluatedAt: _clock(),
        source: JudgeSource.offlineBundle,
      );
    }

    if (!forceOfflineMode && (_usesServerSideProxy || geminiApiKey.trim().isNotEmpty)) {
      if (_circuitBreaker.shouldShortCircuit()) {
        _lastCloudAttempt = JudgeAttemptCircuitOpen(retryAfter: _circuitBreaker.remainingCooldown);
      } else {
        final cloudAttempt = await _tryCallGeminiStructuredJson(
          selectedIngredients: selectedIngredients,
          cityEdition: cityEdition,
          containsSaltPrank: containsSaltPrank,
          containsChiliPrank: containsChiliPrank,
        );
        _circuitBreaker.recordOutcome(cloudAttempt);
        _lastCloudAttempt = cloudAttempt;
        if (cloudAttempt is JudgeAttemptSuccess) {
          return cloudAttempt.review;
        }
      }
    }

    if (localJudgeUrl.trim().isNotEmpty) {
      final localReview = await _tryCallLocalGemma(
        selectedIngredients: selectedIngredients,
        cityEdition: cityEdition,
        containsSaltPrank: containsSaltPrank,
        containsChiliPrank: containsChiliPrank,
      );
      if (localReview != null &&
          _verdictMatchesPranks(
            localReview,
            containsSaltPrank: containsSaltPrank,
            containsChiliPrank: containsChiliPrank,
          )) {
        return localReview;
      }
    }

    return _evaluateFromOfflineFallback(
      cityEdition: cityEdition,
      containsSaltPrank: containsSaltPrank,
      containsChiliPrank: containsChiliPrank,
      bundle: bundle,
    );
  }

  /// The prank flags are decided in Dart and stated as rules, so the model only writes the roast.
  String _buildJudgePrompt({
    required List<CafeIngredient> selectedIngredients,
    required CityEditionConfig cityEdition,
    required bool containsSaltPrank,
    required bool containsChiliPrank,
  }) {
    final itemDescriptions =
        selectedIngredients.map((item) => '${item.id} (${item.titleEn} / prank=${item.prankKind})').join(', ');
    final languageName = _promptLanguageNames[cityEdition.defaultLanguage] ?? cityEdition.defaultLanguage;

    return '''
You are the witty food & coffee critic at ${cityEdition.eventTitle} (${cityEdition.cafeSubtitle}).
The 2-player barista team just served a tray with: [$itemDescriptions].
Active city: ${cityEdition.cityName} (${cityEdition.flagEmoji}).
Contains salt prank: $containsSaltPrank. Contains chili prank: $containsChiliPrank.
If a salt or chili prank item is present in a sweet order, you MUST return ratingStars=$minCafeRatingStars, tasteVerdict="${TasteVerdict.saltySabotage.jsonValue}" (or "${TasteVerdict.spicyChaos.jsonValue}"), customerFace="${CustomerFaceState.saltyDisgusted.jsonValue}" (or "${CustomerFaceState.shocked.jsonValue}"), and a hilarious roast referencing ${cityEdition.cityName}.
Otherwise return ratingStars=$maxCafeRatingStars, tasteVerdict="${TasteVerdict.sweetPerfection.jsonValue}", customerFace="${CustomerFaceState.happy.jsonValue}", and a warm local compliment.
Write in $languageName only: headline at most 6 words, customerReaction one sentence of at most 20 words.
''';
  }

  Future<JudgeAttemptResult> _tryCallGeminiStructuredJson({
    required List<CafeIngredient> selectedIngredients,
    required CityEditionConfig cityEdition,
    required bool containsSaltPrank,
    required bool containsChiliPrank,
  }) async {
    final endpointUri = _usesServerSideProxy
        ? Uri.base.resolve(geminiProxyPath.trim())
        : Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$geminiModel:generateContent',
          );

    final Map<String, dynamic> requestBody;
    if (_usesServerSideProxy) {
      requestBody = <String, dynamic>{
        'cityId': cityEdition.editionId.code,
        'ingredientIds': <String>[for (final ingredient in selectedIngredients) ingredient.id],
      };
    } else {
      final promptText = _buildJudgePrompt(
        selectedIngredients: selectedIngredients,
        cityEdition: cityEdition,
        containsSaltPrank: containsSaltPrank,
        containsChiliPrank: containsChiliPrank,
      );
      requestBody = <String, dynamic>{
        'contents': <Map<String, dynamic>>[
          <String, dynamic>{
            'parts': <Map<String, dynamic>>[
              <String, dynamic>{'text': promptText},
            ],
          },
        ],
        'generationConfig': <String, dynamic>{
          'responseMimeType': 'application/json',
          'thinkingConfig': <String, dynamic>{'thinkingLevel': 'MINIMAL'},
          'responseSchema': <String, dynamic>{
            'type': 'OBJECT',
            'properties': <String, dynamic>{
              'ratingStars': <String, dynamic>{'type': 'INTEGER'},
              'tasteVerdict': <String, dynamic>{
                'type': 'STRING',
                'format': 'enum',
                'enum': TasteVerdict.modelJsonValues,
              },
              'customerFace': <String, dynamic>{
                'type': 'STRING',
                'format': 'enum',
                'enum': CustomerFaceState.jsonValues,
              },
              'headline': <String, dynamic>{'type': 'STRING'},
              'customerReaction': <String, dynamic>{'type': 'STRING'},
              'cityBonusTip': <String, dynamic>{'type': 'INTEGER'},
            },
            'required': <String>[
              'ratingStars',
              'tasteVerdict',
              'customerFace',
              'headline',
              'customerReaction',
              'cityBonusTip',
            ],
          },
        },
      };
    }

    final shouldCloseClient = _httpClient == null;
    final client = _httpClient ?? http.Client();
    final stopwatch = Stopwatch()..start();
    try {
      final response = await client
          .post(
            endpointUri,
            // In proxy BFF mode the API key never leaves the Cloud Run container.
            headers: <String, String>{
              'Content-Type': 'application/json',
              if (!_usesServerSideProxy && geminiApiKey.trim().isNotEmpty) 'x-goog-api-key': geminiApiKey,
            },
            body: jsonEncode(requestBody),
          )
          .timeout(_geminiRequestTimeout);

      if (response.statusCode == _httpTooManyRequestsStatus) {
        return const JudgeAttemptRateLimited(statusCode: _httpTooManyRequestsStatus);
      }
      if (response.statusCode == _httpUnprocessableEntityStatus) {
        return const JudgeAttemptGuardRejected(reason: 'server_guard_rejected');
      }
      if (response.statusCode == _httpGatewayTimeoutStatus) {
        return const JudgeAttemptTimedOut(timeout: _geminiRequestTimeout);
      }
      if (response.statusCode != _httpOkStatus) {
        return JudgeAttemptTransportFailed(reason: 'http_${response.statusCode}');
      }

      final serverLatencyMs = int.tryParse(response.headers['x-judge-latency-ms'] ?? '');
      final latency = serverLatencyMs != null ? Duration(milliseconds: serverLatencyMs) : stopwatch.elapsed;

      final reviewJson =
          _usesServerSideProxy ? _decodeJsonObject(response.body) : _extractDirectGeminiReviewJson(response.body);
      if (reviewJson == null) {
        return const JudgeAttemptSchemaInvalid(reason: 'invalid_json_payload');
      }

      final parsedReview = CafeReview.tryParse(
        reviewJson,
        evaluatedAt: _clock(),
        source: JudgeSource.liveGemini,
      );
      if (parsedReview == null) {
        return const JudgeAttemptSchemaInvalid(reason: 'invalid_review_fields');
      }

      if (!_verdictMatchesPranks(
        parsedReview,
        containsSaltPrank: containsSaltPrank,
        containsChiliPrank: containsChiliPrank,
      )) {
        return const JudgeAttemptGuardRejected(reason: 'client_guard_rejected');
      }

      return JudgeAttemptSuccess(review: parsedReview, latency: latency);
    } on TimeoutException {
      return const JudgeAttemptTimedOut(timeout: _geminiRequestTimeout);
    } on FormatException {
      return const JudgeAttemptSchemaInvalid(reason: 'malformed_json');
    } on Object catch (error) {
      return JudgeAttemptTransportFailed(reason: error.toString());
    } finally {
      stopwatch.stop();
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  Map<String, dynamic>? _decodeJsonObject(String rawBody) {
    final decoded = jsonDecode(rawBody);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Map<String, dynamic>? _extractDirectGeminiReviewJson(String rawBody) {
    final payload = _decodeJsonObject(rawBody);
    if (payload == null) {
      return null;
    }
    final candidates = payload['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      return null;
    }
    final firstCandidate = candidates.first;
    if (firstCandidate is! Map<String, dynamic>) {
      return null;
    }
    final contentNode = firstCandidate['content'];
    if (contentNode is! Map<String, dynamic>) {
      return null;
    }
    final partsNode = contentNode['parts'];
    if (partsNode is! List || partsNode.isEmpty) {
      return null;
    }
    final firstPart = partsNode.first;
    if (firstPart is! Map<String, dynamic>) {
      return null;
    }
    final rawJsonText = firstPart['text'] as String?;
    if (rawJsonText == null || rawJsonText.isEmpty) {
      return null;
    }
    return _decodeJsonObject(rawJsonText);
  }

  /// Ollama `/api/chat` with a JSON schema in `format`; thinking off keeps a warm verdict at 5-8.5 s instead of a minute.
  Future<CafeReview?> _tryCallLocalGemma({
    required List<CafeIngredient> selectedIngredients,
    required CityEditionConfig cityEdition,
    required bool containsSaltPrank,
    required bool containsChiliPrank,
  }) async {
    final requestBody = <String, dynamic>{
      'model': localJudgeModel,
      'stream': false,
      'think': false,
      'format': _localJudgeJsonSchema,
      'messages': <Map<String, dynamic>>[
        <String, dynamic>{
          'role': 'user',
          'content': _buildJudgePrompt(
            selectedIngredients: selectedIngredients,
            cityEdition: cityEdition,
            containsSaltPrank: containsSaltPrank,
            containsChiliPrank: containsChiliPrank,
          ),
        },
      ],
    };

    final shouldCloseClient = _httpClient == null;
    final client = _httpClient ?? http.Client();
    try {
      final response = await client
          .post(
            Uri.parse(localJudgeUrl.trim()),
            headers: <String, String>{'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(_localJudgeRequestTimeout);

      if (response.statusCode != _httpOkStatus) {
        return null;
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final messageNode = payload['message'];
      if (messageNode is! Map<String, dynamic>) {
        return null;
      }
      final rawJsonText = messageNode['content'] as String?;
      if (rawJsonText == null || rawJsonText.isEmpty) {
        return null;
      }
      final reviewJson = jsonDecode(rawJsonText) as Map<String, dynamic>;
      return CafeReview.tryParse(
        reviewJson,
        evaluatedAt: _clock(),
        source: JudgeSource.localGemma,
      );
    } on Object {
      return null;
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  /// A model can miss the prank even when the prompt states it, so every model verdict must agree with the
  /// flags decided in Dart before it reaches the screen: the verdict word and the stars the prompt asked for.
  /// A salt tray must never score 5 stars on stage.
  bool _verdictMatchesPranks(
    CafeReview review, {
    required bool containsSaltPrank,
    required bool containsChiliPrank,
  }) {
    if (!containsSaltPrank && !containsChiliPrank) {
      return review.tasteVerdict == TasteVerdict.sweetPerfection && review.ratingStars == maxCafeRatingStars;
    }
    final namesThePrankOnTheTray = (containsSaltPrank && review.tasteVerdict == TasteVerdict.saltySabotage) ||
        (containsChiliPrank && review.tasteVerdict == TasteVerdict.spicyChaos);
    return namesThePrankOnTheTray && review.ratingStars == minCafeRatingStars;
  }

  Future<CafeReview> _evaluateFromOfflineFallback({
    required CityEditionConfig cityEdition,
    required bool containsSaltPrank,
    required bool containsChiliPrank,
    AssetBundle? bundle,
  }) async {
    final bundledVerdict = containsSaltPrank
        ? TasteVerdict.saltySabotage
        : containsChiliPrank
            ? TasteVerdict.spicyChaos
            : TasteVerdict.sweetPerfection;

    final effectiveBundle = bundle ?? rootBundle;
    try {
      var reviewsByCity = _cachedReviewsByCity;
      if (reviewsByCity == null) {
        final rawMockString = await effectiveBundle
            .loadString('assets/offline_fallback/mock_responses.json')
            .timeout(_offlineBundleLoadTimeout);
        final decodedRoot = jsonDecode(rawMockString) as Map<String, dynamic>;
        final parsedNode = decodedRoot['reviewsByCity'];
        if (parsedNode is Map<String, dynamic>) {
          reviewsByCity = parsedNode;
          _cachedReviewsByCity = parsedNode;
        }
      }
      if (reviewsByCity != null) {
        final cityNode = reviewsByCity[cityEdition.editionId.code];
        if (cityNode is Map<String, dynamic>) {
          final verdictNode = cityNode[bundledVerdict.jsonValue];
          if (verdictNode is Map<String, dynamic>) {
            final bundledReview = CafeReview.tryParse(
              verdictNode,
              evaluatedAt: _clock(),
              source: JudgeSource.offlineBundle,
            );
            if (bundledReview != null) {
              return bundledReview;
            }
          }
        }
      }
    } on Object {
      // Fall through to deterministic in-memory review.
    }

    if (containsSaltPrank) {
      return CafeReview(
        ratingStars: minCafeRatingStars,
        tasteVerdict: TasteVerdict.saltySabotage,
        customerFace: CustomerFaceState.saltyDisgusted,
        headline: '${cityEdition.cityName}: Salt Prank Caught!',
        customerReaction: cityEdition.saltPrankRoast,
        cityBonusTip: 0,
        evaluatedAt: _clock(),
        source: JudgeSource.offlineBundle,
      );
    }

    if (containsChiliPrank) {
      return CafeReview(
        ratingStars: minCafeRatingStars,
        tasteVerdict: TasteVerdict.spicyChaos,
        customerFace: CustomerFaceState.shocked,
        headline: '${cityEdition.cityName}: Chili Prank Caught!',
        customerReaction: cityEdition.chiliPrankRoast,
        cityBonusTip: 0,
        evaluatedAt: _clock(),
        source: JudgeSource.offlineBundle,
      );
    }

    return CafeReview(
      ratingStars: maxCafeRatingStars,
      tasteVerdict: TasteVerdict.sweetPerfection,
      customerFace: CustomerFaceState.happy,
      headline: '${cityEdition.cityName}: 5-Star Sweet Perfection!',
      customerReaction: cityEdition.sweetCompliment,
      cityBonusTip: _sweetBonusTipAmount,
      evaluatedAt: _clock(),
      source: JudgeSource.offlineBundle,
    );
  }
}
