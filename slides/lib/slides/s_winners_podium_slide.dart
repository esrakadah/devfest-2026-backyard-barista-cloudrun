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
            title: '25. Podyum: ilk üç sahneye',
            steps: _stepCount,
            speakerNotes: 'SAY\n'
                '- Söz verdiğimiz podyum: üç tıkla üçüncüden birinciye açıyoruz.\n'
                '- Üçüncüye sticker seti, ikinciye Google Cloud gözlüğü, birinciye Dash.\n'
                '- Üçünüzü de sahneye davet ediyorum, fotoğrafımızı alalım.\n'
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
          act: StoryAct.buildAndShip,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => WinnersPodiumView(revealedPlaces: stepNumber - 1),
          ),
        );
      },
    );
  }
}
