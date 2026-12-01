import 'package:backyard_barista_deck/leaderboard/hall_board_views.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The prize moment before the closing slide: each click forward reveals one place, third first.
class WinnersPodiumSlide extends FlutterDeckSlideWidget {
  const WinnersPodiumSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/winners-podium',
            title: '25. Podyum: en hızlı üç barista',
            steps: _stepCount,
            footer: FlutterDeckFooterConfiguration(showFooter: false),
            speakerNotes: 'SAY\n'
                '- [STEP 1] Podyuma geçiyoruz. İsminiz açıldığı an sahneye doğru yürümeye başlayın!\n'
                '- [CLICK 1 -> 3.] Üçüncü sırada sticker seti kazanan...\n'
                '- [CLICK 2 -> 2.] İkinci sırada Google Cloud gözlük kazanan...\n'
                '- [CLICK 3 -> 1.] Ve birinci sırada Dash kazanan! Üçünüzü de fotoğraf için sahneye bekliyorum.\n'
                'NEXT  "Ve son sözüm, sorularınız."',
          ),
        );

  /// The empty podium, then one step for each of the three places.
  static const int _stepCount = 4;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'ÖDÜL ANI',
          title: 'Podyum: en hızlı üç barista',
          subtitle: '3 -> 2 -> 1 açılıyor · İsmin çıkınca sahneye!',
          act: StoryAct.buildAndShip,
          showStoryArc: false,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => WinnersPodiumView(revealedPlaces: stepNumber - 1),
          ),
        );
      },
    );
  }
}
