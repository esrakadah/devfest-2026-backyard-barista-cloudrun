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
            title: '12. Kural 1, şema: tek kaynak ve fail-closed parser',
            speakerNotes: 'SAY\n'
                '- [1:00] Bazen model boş süslü parantez `{}` ya da "eh fena değil" gibi serbest bir metin dönebiliyor. Eğer kodumuz "bir sorun varsa varsayılan 5 yıldız ver" derse, tuzlu Bomba alkışlanır.\n'
                '- Bunu bir mutfak fişi gibi düşünün. Fişte sadece kapalı bir seçenek listesi, yani enum var: Tatlı, Tuzlu, Acı.\n'
                '- Garson fişin kenarına serbest not karalarsa o fiş tezgaha girmeden reddedilir. Yazılımda buna fail-closed yaklaşım diyoruz: bozuk veya emin olamadığın veriyi geçirme, reddet.\n'
                '- Bizde bunu besleyen tek bir kaynak var: Flutter tarafındaki `TasteVerdict.modelJsonValues`. Python BFF de aynı listeyi aynalıyor.\n'
                '- Gelen JSON boşsa `tryParse` null dönüp duruyor, bahşiş puanını da `clamp(0, 50)` ile sınırlıyoruz.\n'
                'NEXT  "Model tarafındaki giriş ve çıkışı kilitledik. Şimdi Görev 3\'e dönelim: model tamamen masumken kendi ekranımız nasıl karıştı?"',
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
