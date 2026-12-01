import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, code slide: Open-Relay nginx passthrough vs Intent-Only BFF in nginx/judge_bff.py.
class GuardBeforeAfterSlide extends FlutterDeckSlideWidget {
  const GuardBeforeAfterSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-before-after',
            title: '12. Kural 1, kod: Open Relay -> Intent-Only BFF',
            speakerNotes: 'SAY\n'
                "- Solda eski nginx şablonumuz var: tarayıcıdan gelen gövdeyi doğrudan generativelanguage.googleapis.com'a paslıyor, envsubst ile anahtarı config'e gömüyordu.\n"
                '- Sağda yeni judge_bff.py: yalnız `{"cityId", "ingredientIds"}` alıyor; `contents` ya da `prompt` gören istek HTTP 400 yiyor.\n'
                '- Kritik 2026 detayı: Gemini 3.5 Flash-Lite\'da eski `thinkingBudget` sayısal alanı 400 hatası verir; `thinkingConfig: {"thinkingLevel": "MINIMAL"}` ile hız + maliyet kilitlenir, model tuzluya 5 yıldız derse sunucu HTTP 422 ile keser.\n'
                'NEXT  "Peki iki taraflı JSON sözleşmesi ve A2UI tarafı nasıl kilitleniyor?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · BFF KODU',
          title: "Ham proxy'den sunucu tarafı allowlist ve guard'a",
          act: StoryAct.realNumbers,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'ÖNCE · OPEN-RELAY NGINX',
              filePathLabel: 'nginx/default.conf.template',
              accentColor: DeckColors.googleRed,
              lines: [
                CodeLine('location = /api/gemini/generate {'),
                CodeLine('  client_max_body_size 16k;'),
                CodeLine.pointAt('  proxy_pass https://.../models/...:generateContent;'),
                CodeLine(r'  proxy_set_header x-goog-api-key "${GEMINI_API_KEY}";'),
                CodeLine('}'),
                CodeLine.comment('// tarayıcıdan 1.583 B ham prompt + serbest enjeksiyon riski'),
              ],
            ),
            right: LessonCodeCard(
              label: 'SONRA · INTENT-ONLY BFF',
              filePathLabel: 'nginx/judge_bff.py · 127.0.0.1:8081',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('ALLOWED_REQUEST_KEYS = frozenset({"cityId", "ingredientIds"})'),
                CodeLine('if not set(payload.keys()).issubset(ALLOWED_REQUEST_KEYS):'),
                CodeLine('    return 400, {"error": "invalid_request_schema"}'),
                CodeLine('"thinkingConfig": {"thinkingLevel": "MINIMAL"},'),
                CodeLine.pointAt('if guarded is None: return 422, {"error": "guard_rejected"}'),
                CodeLine.comment('# 78 B istek + headerda X-Judge-Latency-Ms'),
              ],
            ),
            proof: ProofStrip(
              testName: 'test_judge_bff.py · 7/7 + judge_proxy_safety_test.dart',
              outcome: 'serbest prompt 400 · tuz hatası 422 · 78 B yük',
            ),
            advanced:
                'Gemini 3.5 Flash-Lite eski sayısal thinkingBudget alanını 400 ile reddeder; thinkingConfig.thinkingLevel: MINIMAL kullanılır',
          ),
        );
      },
    );
  }
}
