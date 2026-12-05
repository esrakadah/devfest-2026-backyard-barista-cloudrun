import 'package:backyard_barista_deck/leaderboard/hall_board_views.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The hall's live leaderboard, shown while the game still runs. One click forward closes the
/// round: the board freezes and stays as it is until the podium at the end of the talk.
class HallLeaderboardSlide extends FlutterDeckSlideWidget {
  const HallLeaderboardSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-leaderboard',
            title: '8. Skor tablosu: kim önde?',
            steps: _stepCount,
            footer: FlutterDeckFooterConfiguration(showFooter: false),
            speakerNotes: 'SAY\n'
                '- [1:00] [STEP 1 · 0:30] Bakın isimler nasıl akıyor, zirve saniyeler içinde değişiyor! [30 sn canlı izle]\n'
                '- [CLICK -> STEP 2: TABLO DONDU] Süre doldu, tablo dondu. Kapanışta ilk üç sahneye gelecek.\n'
                '- Telefonlar cebe; sadece iki ipucunu aklınızda tutun: aldığınız jüri rozetini ve hızlı bastığınızda ekranda ne olduğunu.\n'
                'NEXT  "Tablo kilitli, ödüller sona kaldı. Az önce oynadığınız oyun 112 yeşil testle yayındaydı; şimdi perde arkasında nelerin kırıldığına bakalım."',
          ),
        );

  static const int _stepCount = 2;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'CANLI SKOR TABLOSU',
          title: 'Kim önde?',
          act: StoryAct.tools,
          showStoryArc: false,
          accentColor: DeckColors.googleGreen,
          child: FlutterDeckSlideStepsBuilder(
            builder: (context, stepNumber) => HallBoardView(isFrozen: stepNumber >= _stepCount),
          ),
        );
      },
    );
  }
}
