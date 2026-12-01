import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, rule slide: lock-free async safety and impossible state elimination with sealed OrderState.
class OrderStateRuleSlide extends FlutterDeckSlideWidget {
  const OrderStateRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/order-state-rule',
            title: '14. Kural 2: kilitsiz async güvenliği',
            steps: _stepCount,
            speakerNotes: 'SAY\n'
                '- İkinci sınır, model mükemmel cevap verse bile uygulamanın kendi içinde bozulduğu yer: kilitsiz async yarışları.\n'
                '- Eski sürümde `_isEvaluatingOrder`, `_trayGeneration` ve `_latestReview` ayrı üç değişkendi; `_advanceToNextCustomer` içinde sayaç artışı unutulunca önceki müşterinin 5 yıldızı yeni boş tepsiye yapışıyordu.\n'
                '- Üç adımlı tabloda görüyorsunuz: `sealed class OrderState` ile üç geçerli hal dışında hiçbir kombinasyon derlenemiyor.\n'
                'NEXT  "Buradaki asıl Dart derleyici inceliğini kodda görelim: `const` neden tehlikeli?"',
          ),
        );

  static const int _stepCount = 3;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'KURAL 2 / 5 · ASYNC CONCURRENCY',
          title: 'Kilitsiz async güvenliği: geçersiz durum derlenemesin',
          act: StoryAct.underTheHood,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => LessonPictureBody(
              word: 'Sealed Lease',
              definition: 'Kapalı durum tipi + benzersiz nesne referansı: geç gelen async cevap eski tepside düşer.',
              picture: OrderStateDiagram(step: OrderStateStep.fromStepNumber(stepNumber)),
              advanced:
                  'enum burada yetmez çünkü 1. siparişi 2. siparişten ayırt edemez; her servis kendi kimliğini taşımalıdır',
            ),
          ),
        );
      },
    );
  }
}
