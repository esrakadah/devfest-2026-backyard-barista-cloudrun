import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, rule slide: make the state that must not exist impossible to write.
class OrderStateRuleSlide extends FlutterDeckSlideWidget {
  const OrderStateRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/order-state-rule',
            title: '16. Kural 3: olmaması gereken durum, yazılamasın',
            steps: _stepCount,
            speakerNotes: 'SAY\n'
                "- Üçüncü görevde kim Servis Et'in hemen ardından Sıradaki Müşteri'ye bastı? Bugün garip bir şey görmediniz çünkü düzelttim.\n"
                '- Eski sürümde önceki siparişin 5 yıldızı, yeni müşterinin boş tepsisine yazılıyordu.\n'
                '- Çözüm sealed class OrderState: sadece Boşta, Jüride ve Servis Edildi halleri var; dördüncü saçma kombinasyon derlenemiyor.\n'
                'NEXT  "Hata tek bir unutulan satırdan çıkmıştı."',
          ),
        );

  static const int _stepCount = 3;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'KURAL 3 / 5',
          title: 'Olmaması gereken durum, yazılamasın',
          act: StoryAct.underTheHood,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => LessonPictureBody(
              word: 'Sealed class',
              definition: '"Sipariş ya boşta, ya jüride, ya servis edildi" diyen tip. Dördüncü hal yok.',
              picture: OrderStateDiagram(step: OrderStateStep.fromStepNumber(stepNumber)),
              advanced: 'geç gelen cevap identical() ile reddediliyor; '
                  'enum yetmez, çünkü 1. siparişi 2. siparişten ayıramaz',
            ),
          ),
        );
      },
    );
  }
}
