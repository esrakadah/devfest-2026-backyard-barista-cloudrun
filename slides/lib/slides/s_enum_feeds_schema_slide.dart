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
                '- [1:00] Model bazen boş {} ya da "fena değil" diye serbest metin döner. Varsayılan 5 yıldız verirseniz tuzlu Bomba alkışlanır.\n'
                '- Bunu bir mutfak fişi gibi düşünün. Fişte yalnız üç kutucuk var: Tatlı, Tuzlu, Acı.\n'
                '- Kenara serbest not karalanırsa o fiş tezgaha girmeden yırtılır.\n'
                '- Tek kaynak `TasteVerdict.modelJsonValues`. Python BFF bunu `ALLOWED_VERDICTS` ile aynalar.\n'
                '- `tryParse` fail-closed çalışır: boş JSON gelirse null döner, bahşiş `clamp(0, 50)` içinde kalır.\n'
                '- Pazartesi kuralı: Modelden String değil kapalı enum oku; boş JSON gelirse varsayma, reddet.\n'
                'NEXT  "Model cevabını kilitledik. Peki model masumken Görev 3\'te kendi UI state\'imiz nasıl karıştı?"',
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
