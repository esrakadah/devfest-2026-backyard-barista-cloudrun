import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, contract slide: full-canvas ClosedListDiagram + fail-closed ProofStrip.
class EnumFeedsSchemaSlide extends FlutterDeckSlideWidget {
  const EnumFeedsSchemaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/enum-feeds-schema',
            title: '13. Kural 1, şema: tek kaynak ve fail-closed parser',
            speakerNotes: 'SAY\n'
                '- BFF tek başına yetmez: modelin cevabı şema dışına çıkabiliyor.\n'
                '- Tek kaynak `TasteVerdict.modelJsonValues`: Dart Gemini ve yerel Gemma 4 şeması buradan beslenir, Python BFF ise aynı üç değeri `ALLOWED_VERDICTS` ile aynalar.\n'
                '- Parser fail-closed çalışır: model boş `{}` döndürürse `tryParse` null döner, sessizce 5 yıldıza tamamlamaz; bahşiş `clamp(0, 50)` ile sınırlıdır.\n'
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
              SizedBox(height: 16),
              ProofStrip(
                testName: 'taste_verdict_test.dart + model_reply_validation_test.dart',
                outcome: 'boş {} -> null · 5 yıldıza tamamlama · bahşiş clamp(0, 50)',
              ),
            ],
          ),
        );
      },
    );
  }
}
