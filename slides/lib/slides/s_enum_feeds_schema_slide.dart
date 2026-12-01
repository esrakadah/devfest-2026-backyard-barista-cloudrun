import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, contract slide: single-source enum schemas, fail-closed parsing (`{}` is never 5 stars),
/// real Gemma 4 "tr" bug, and forward link to 2026 A2UI 1.0 (`a2ui_flutter`).
class EnumFeedsSchemaSlide extends FlutterDeckSlideWidget {
  const EnumFeedsSchemaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/enum-feeds-schema',
            title: '13. Kural 1, şema: tek kaynak, fail-closed parser ve A2UI',
            speakerNotes: 'SAY\n'
                '- BFF tek başına yetmez: modelin cevabı iki farklı yerde bozulabiliyor.\n'
                '- Solda tek gerçek kaynak `TasteVerdict.modelJsonValues`: Gemini ve yerel Gemma şeması buradan besleniyor; ayrıca Gaziantep\'te Gemma 4 12B yalın "tr" kodunu 6 denemenin 5\'inde yok sayıp İngilizce döndü, bu yüzden prompt "Turkish (Türkçe)" istiyor ve `think: false` 60 saniyeyi 5-8 saniyeye indirdi.\n'
                "- Sağda fail-closed parser: modele boş `{}` döndürtseniz `tryParse` null verir, sessizce 5 yıldıza tamamlamaz; bahşiş ise `clamp(0, 50)` ile sınırlı. 2026'daki A2UI 1.0 (a2ui_flutter) ile LLM'in dinamik Flutter widget üretmesi de tam aynı şema kilidine dayanır.\n"
                'NEXT  "Model cevabı sözleşmesini kilitledik. Peki model doğruyken uygulamanın kendi state\'i nasıl bozuluyor?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · ŞEMA VE FAIL-CLOSED',
          title: 'Tek kaynak şema, boş cevapta sıfır varsayım ve A2UI 1.0',
          act: StoryAct.realNumbers,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'TEK KAYNAK + GEMMA 4',
              filePathLabel: 'cafe_review.dart · service.dart',
              accentColor: DeckColors.googleBlue,
              lines: [
                CodeLine('enum TasteVerdict { sweetPerfection, saltySabotage, spicyChaos }'),
                CodeLine.pointAt("'enum': TasteVerdict.modelJsonValues, // tek kaynak"),
                CodeLine("'think': false, // Gemma 4 60s -> 5,0-8,4s düşüşü"),
                CodeLine("'tr': 'Turkish (Türkçe)', // yalın \"tr\" 5/6 İngilizce döndü"),
              ],
            ),
            right: LessonCodeCard(
              label: 'FAIL-CLOSED PARSER',
              filePathLabel: 'cafe_review.dart · unit test',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('if (tasteVerdict == null || customerFace == null ||'),
                CodeLine('    ratingStars is! int || starsOutOfRange) {'),
                CodeLine.pointAt('  return null; // sessizce 5 yıldıza tamamlama yok'),
                CodeLine('}'),
                CodeLine('cityBonusTip: tip.clamp(0, maxCityBonusTip), // max 50'),
              ],
            ),
            proof: ProofStrip(
              testName: 'taste_verdict_test.dart + model_reply_validation_test.dart',
              outcome: 'şema drifti sıfır · boş {} 5 yıldıza dönmez',
            ),
            advanced:
                '2026 A2UI 1.0 (a2ui_flutter / GenUI) ile AI doğrudan widget ağacı üretirken de güvenlik ve kararlılık aynı kapalı JSON şema kilidine dayanır',
          ),
        );
      },
    );
  }
}
