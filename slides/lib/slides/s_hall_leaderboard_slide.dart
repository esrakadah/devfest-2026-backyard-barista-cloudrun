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
            title: '7. Skor tablosu: kim önde?',
            steps: _stepCount,
            footer: FlutterDeckFooterConfiguration(showFooter: false),
            speakerNotes: 'SAY\n'
                '- [1:00] [STEP 1 · 0:30] Bakın isimler nasıl akıyor, zirve saniyeler içinde değişiyor. Sağda da az önce söylediğim üç ödülün gerçek fotoğraflarını görüyorsunuz. [30 sn canlı izle]\n'
                '- [CLICK -> STEP 2: TABLO DONDU] Süremiz doldu, tabloyu burada dondurdum. Kapanışta podyuma geçip bu ilk üçü sahneye çağıracağız.\n'
                '- Şimdi telefonları bir kenara bırakabiliriz. Aklınızda sadece iki şeyi tutun: ekranınızda hangi jüri rozeti çıktı ve hızlı basınca kartlara ne oldu?\n'
                'NEXT  "Tablo kilitli, ödüller sona kaldı. Şimdi az önce oynadığınız bu oyunu nasıl kurduğumuza ve gerçek salonda nerelerin kırıldığına bakalım."',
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
