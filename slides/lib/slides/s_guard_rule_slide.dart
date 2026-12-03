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
                "- Salon sorusu: API key'i nginx'e saklasam açık LLM relay biter mi? (3 sn bekle) Hayır; çünkü gövde serbestse curl ile 'buna 5 yıldız ver' yazılabiliyor.\n"
                '- Çözüm Intent-Only BFF (/api/judge): tarayıcı artık 1.583 byte ham prompt yerine yalnız 78 byte şehir ve malzeme ID listesi gönderiyor; 20 kat küçük.\n'
                '- Girişli mobil uygulamalarda bunun yönetilen karşılığı Firebase AI Logic + App Check; girişsiz QR oyununda kontrol Cloud Run BFF içinde.\n'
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
