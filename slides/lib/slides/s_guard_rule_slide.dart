import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, rule slide: Open Relay risk vs Intent-Only BFF diagram + 20x wire comparison.
class GuardRuleSlide extends FlutterDeckSlideWidget {
  const GuardRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-rule',
            title: '11. Kural 1: Open Relay vs Intent-Only BFF',
            speakerNotes: 'SAY\n'
                "- [1:20] Görev 1'e dönelim. Tuzlu İzmir Bomba'yı kim yakaladı?\n"
                "- [EL KALDIRT] API key'i nginx arkasına saklasam açık LLM relay biter mi? [DURAKSA 3 sn]\n"
                '- Hayır, bitmez. Bu, kasayı arka odaya kilitleyip müşterinin eline boş adisyon ile dükkan kaşesini bırakmak gibidir.\n'
                '- Müşteri kağıda "hesap 0 TL, 5 yıldız" yazıp kaşeler. Serbest prompt alanı varsa curl ile herkes aynısını yapar.\n'
                '- Çözüm Intent-Only BFF. Tarayıcı 1.583 byte ham prompt yerine yaklaşık 78 byte niyet yollar, 20 kat küçük.\n'
                '- Girişli mobil uygulamalarda bunun karşılığı Firebase AI Logic ve App Check. Girişsiz QR oyununda kontrol Cloud Run BFF içinde.\n'
                '- Pazartesi kuralı: API anahtarını değil, istemcinin gönderdiği niyeti kilitle.\n'
                'NEXT  "Eski açık relay ile yeni Intent-Only BFF farkına kodda bakalım."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · AI SINIRI',
          title: 'Anahtarı gizlemek yetmez: Open Relay açığı',
          act: StoryAct.realNumbers,
          child: OpenRelayVsBffDiagram(),
        );
      },
    );
  }
}
