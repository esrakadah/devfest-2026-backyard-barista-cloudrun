import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, contract slide: ClosedListDiagram + compact 5-line fail-closed parser card.
class EnumFeedsSchemaSlide extends FlutterDeckSlideWidget {
  const EnumFeedsSchemaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/enum-feeds-schema',
            title: '13. Kural 1, şema: tek kaynak ve fail-closed parser',
            speakerNotes: 'SAY\n'
                '- BFF tek başına yetmez: modelin cevabı şema dışına çıkabiliyor.\n'
                '- Üstte tek gerçek kaynak `TasteVerdict.modelJsonValues`: hem Python BFF hem yerel Gemma 4 şeması buradan beslenir.\n'
                '- Altta fail-closed parser: model boş `{}` döndürürse `tryParse` null döner, sessizce 5 yıldıza tamamlamaz; bahşiş ise `clamp(0, 50)` ile sınırlıdır. A2UI 1.0 ile dinamik widget üretirken de temel aynı kapalı şema kilididir.\n'
                'NEXT  "Model cevabı sözleşmesini kilitledik. Peki model doğruyken uygulamanın kendi state\'i nasıl bozuluyor?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · ŞEMA VE FAIL-CLOSED',
          title: 'Tek kaynak şema ve fail-closed parser',
          act: StoryAct.realNumbers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClosedListDiagram()),
              SizedBox(height: 12),
              LessonCodeCard(
                expandBody: false,
                fontSize: 23,
                label: 'FAIL-CLOSED PARSER',
                filePathLabel: 'cafe_review.dart',
                accentColor: DeckColors.googleGreen,
                lines: [
                  CodeLine('if (verdict == null || face == null ||'),
                  CodeLine('    ratingStars is! int || outOfRange)'),
                  CodeLine.pointAt('  return null; // boş {} 5 yıldıza dönmez'),
                  CodeLine('cityBonusTip: tip.clamp(0, maxCityBonusTip),'),
                ],
              ),
              SizedBox(height: 12),
              ProofStrip(
                testName: 'taste_verdict_test.dart + validation_test',
                outcome: 'boş {} -> null · 0 şema drifti',
              ),
            ],
          ),
        );
      },
    );
  }
}
