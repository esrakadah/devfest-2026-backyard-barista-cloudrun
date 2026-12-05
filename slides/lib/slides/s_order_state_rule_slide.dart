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
            title: '13. Kural 2: geçersiz async durum derlenemesin',
            steps: _stepCount,
            speakerNotes: 'SAY\n'
                "- [1:25] [STEP 1] Geldik ikinci sınıra: Görev 3'te Servis Et'e bastıktan hemen sonra Sıradaki Müşteri'ye basanlar bunu fark etmiştir.\n"
                '- Ekranda veriyi üç ayrı değişkende tutuyorduk. Buna async yarış durumu (race condition) denir: iki ağ isteği sırasız dönüp birbirinin üstüne yazar.\n'
                '- Ekrandaki tabloya bakın, bu üç değişken beş farklı kombinasyona izin veriyordu. Sizce hangileri mantıksız? [DURAKSA 2 sn]\n'
                '- [CLICK -> STEP 2] [İŞARET ET] Şu iki kırmızı satır: boş tepsiye 5 yıldız göstermek ya da jüriden yanıt beklerken önceki kartı ekranda tutmak.\n'
                '- Unutulan tek bir sıfırlama satırı, önceki müşterinin sonucunu yeni gelen müşterinin üstüne yapıştırıyordu.\n'
                "- [CLICK -> STEP 3] Çözüm Dart'taki `sealed class`. Sealed class, bir durumun alabileceği tüm geçerli halleri kapalı bir listeye kilitler.\n"
                '- Artık `OrderState` sadece üç hal alabiliyor ve bu iki kırmızı satırı isteseniz bile yazamıyorsunuz; kod daha derlenirken duruyor.\n'
                'NEXT  "Peki tek başına sealed class koymak bu yarışı önlemeye yetiyor mu? Şimdi Dart\'ta az bilinen çok sinsi bir const tuzağını görelim."',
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
