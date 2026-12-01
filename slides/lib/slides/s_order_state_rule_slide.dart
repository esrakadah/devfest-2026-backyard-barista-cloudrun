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
                "- [STEP 1] Görev 3'te Servis Et'ten hemen sonra Sıradaki Müşteri'ye bastınız. Eski üç değişken bu beş satıra izin veriyordu: hangileri mantıksız?\n"
                '- [CLICK -> STEP 2] Kod bu iki kırmızı satırı engellemiyordu; unutulan tek sıfırlama satırı yeni müşteriye beş yıldız basıyordu.\n'
                '- [CLICK -> STEP 3] `sealed class OrderState` ile o iki satır artık derlenemez.\n'
                'NEXT  "Buradaki sinsi Dart tuzağını kodda görelim: `const` neden tehlikeli?"',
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
          subtitle: '3 gevşek değişken yerine kapalı state makinesi',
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
