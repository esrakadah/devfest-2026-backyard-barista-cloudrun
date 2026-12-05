import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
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
            title: "11. Kural 1, kod: Nginx proxy'den Intent-Only BFF'e",
            speakerNotes: 'SAY\n'
                "- [1:25] [SOLA İŞARET ET] Soldaki eski nginx ayarı: tarayıcıdan gelen 1.583 byte metni olduğu gibi Gemini'ye geçiriyordu. Kurallar istemcide kaldığı için dışarıdan gelen serbest bir isteği durduracak kapı yoktu.\n"
                '- [SAĞA İŞARET ET] Sağdaki `judge_bff.py` ise allowlist kullanıyor, yani sadece izin verdiği `cityId` ve `ingredientIds` alanlarını kabul ediyor. Toplam 78 byte.\n'
                '- [ORTAYA İŞARET ET] Üç tane net kapımız var. Tanımsız bir alan ya da serbest metin gelirse HTTP 400 ile istek kapıdan dönüyor.\n'
                '- Format doğru ama içinde tuz varsa HTTP 422 dönüyor. Yani yapay zeka şakasına kanıp 5 yıldız verse bile deterministik sunucu kuralı bunu reddediyor.\n'
                '- İstek temizse 200 dönüyor. Özetle kararı modelin keyfine değil, sunucudaki koda bağlıyoruz.\n'
                'NEXT  "Gelen isteği kilitledik. Peki ya bu kez modelin kendisi boş {} ya da beklediğimiz dışında saçma bir metin dönerse?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · BFF KODU',
          title: "Nginx proxy'den Intent-Only BFF'e",
          act: StoryAct.realNumbers,
          child: LessonCodeBody(
            expandPanels: false,
            left: DeckReveal(
              delay: Duration(milliseconds: 80),
              offset: Offset(0, 20),
              child: LessonCodeCard(
                expandBody: false,
                label: 'ÖNCE · OPEN RELAY',
                filePathLabel: 'nginx/default.conf.template',
                accentColor: DeckColors.googleRed,
                lines: [
                  CodeLine('location = /api/gemini/generate {'),
                  CodeLine.pointAt('  proxy_pass https://.../generateContent;'),
                  CodeLine('  proxy_set_header x-goog-api-key'),
                  CodeLine(r'      "${GEMINI_API_KEY}";'),
                  CodeLine.comment('} // 1.583 B ham prompt: kural istemcide'),
                ],
              ),
            ),
            right: DeckReveal(
              delay: Duration(milliseconds: 180),
              offset: Offset(0, 20),
              child: LessonCodeCard(
                expandBody: false,
                label: 'SONRA · INTENT-ONLY BFF',
                filePathLabel: 'nginx/judge_bff.py',
                accentColor: DeckColors.googleGreen,
                lines: [
                  CodeLine('ALLOWED = frozenset({"cityId","ingredientIds"})'),
                  CodeLine('if not set(payload).issubset(ALLOWED):'),
                  CodeLine('  return 400, "invalid_request_schema"'),
                  CodeLine.pointAt('if guarded is None: return 422, GUARD_ERR'),
                  CodeLine.comment('# 78 B istek + X-Judge-Latency-Ms'),
                ],
              ),
            ),
            middleStrip: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 320),
                        child: _StatusBanner(
                          code: '400',
                          text: 'serbest prompt reddedilir',
                          color: DeckColors.googleRed,
                        ),
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 400),
                        child: _StatusBanner(
                          code: '422',
                          text: 'tuz guard yakalar',
                          color: DeckColors.googleYellow,
                        ),
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 480),
                        child: _StatusBanner(
                          code: '200',
                          text: '78 B + X-Judge-Latency-Ms',
                          color: DeckColors.googleGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18),
                DeckReveal(
                  delay: Duration(milliseconds: 560),
                  child: ProofStrip(
                    testName: 'test_judge_bff.py · 7/7',
                    outcome: 'allowlist + sunucu guard kontratı yeşil',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.code, required this.text, required this.color});

  final String code;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Row(
        children: [
          PillTag(label: code, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
