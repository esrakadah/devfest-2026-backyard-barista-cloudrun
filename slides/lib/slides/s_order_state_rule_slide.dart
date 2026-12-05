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
            title: '14. Kural 2: geçersiz async durum derlenemesin',
            steps: _stepCount,
            speakerNotes: 'SAY\n'
                "- [1:25] [STEP 1] Görev 3'e geldik. Servis Et'e bastınız, hemen ardından Sıradaki Müşteri dediniz.\n"
                '- Ekrandaki eski üç değişken şu beş kombinasyona izin veriyordu. Sizce hangileri mantıksız? [DURAKSA 2 sn]\n'
                '- [CLICK -> STEP 2] [İŞARET ET] Şu iki kırmızı satır. Boş tepsiye 5 yıldız ya da jürideyken kartın ekranda kalması.\n'
                '- Unutulan tek bir sıfırlama satırı, önceki müşterinin kartını yeni müşteriye yapıştırıyordu.\n'
                '- [CLICK -> STEP 3] `sealed class OrderState` ile artık bu iki satır hiç yazılamaz.\n'
                '- Dördüncü bir ihtimali denerseniz kod daha derlenirken durur.\n'
                'NEXT  "Peki tek başına sealed class yeter mi? Dart\'ın sinsi const tuzağını kodda görelim."',
          ),
        );

  static const int _stepCount = 3;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'KURAL 2 / 5 · ASYNC CONCURRENCY',
          title: 'Geçersiz async durum derlenemesin',
          subtitle: 'Görev 3 tuzağı: eski kart neden yapıştı?',
          act: StoryAct.realNumbers,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => LessonPictureBody(
              picture: OrderStateDiagram(step: OrderStateStep.fromStepNumber(stepNumber)),
            ),
          ),
        );
      },
    );
  }
}
