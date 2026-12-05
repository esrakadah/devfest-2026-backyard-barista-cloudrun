import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The game in three steps, shown before the speaker plays two trays in the live tab.
class HowToPlaySlide extends FlutterDeckSlideWidget {
  const HowToPlaySlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/how-to-play',
            title: '6. Oyun: üç adımda bir tepsi',
            speakerNotes: 'SAY\n'
                "- [1:45] Oyun üç adım: raftan tepsiyi diz, Servis Et'e bas, alttaki jüri rozetini oku.\n"
                '- Doğru tepsi 100 puan.\n'
                '- [ALT-TAB] Şimdi canlı sekmede iki hızlı örnek: bir tatlı, bir tuzlu İzmir Bomba. (~1:15 max) [ALT-TAB ile dön]\n'
                'NEXT  "İki tepsiyi gördünüz. Şimdi QR ile sıra sizde!"',
          ),
        );

  static const double _gap = 20;
  static const double _bannerPaddingHorizontal = 30;
  static const double _bannerPaddingVertical = 20;
  static const double _bannerTextSize = 34;
  static const double _bannerRadius = 18;
  static const double _bannerBorderOpacity = 0.7;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'OYUN NASIL OYNANIR',
          title: 'Üç adımda bir tepsi',
          act: StoryAct.tools,
          accentColor: DeckColors.googleGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 80),
                        offset: Offset(DeckMotion.slideNudge, 0),
                        child: _StepCard(
                          step: 'ADIM 1',
                          title: 'Raftan seç',
                          line: isIzmirDeck ? 'Kahve + İzmir Bomba + şeker' : 'Kahve + tatlı + şeker',
                          accentColor: DeckColors.googleYellow,
                          visual: _TrayVisual(),
                        ),
                      ),
                    ),
                    _StepArrow(delay: Duration(milliseconds: 160)),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 220),
                        offset: Offset(DeckMotion.slideNudge, 0),
                        child: _StepCard(
                          step: 'ADIM 2',
                          title: 'Servis Et',
                          line: 'Tepsiyi gönder',
                          accentColor: DeckColors.googleBlue,
                          visual: DeckPulseHalo(
                            color: DeckColors.coreBlue,
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.all(Radius.circular(999)),
                            maxScale: 1.22,
                            child: _ServeButtonMockup(),
                          ),
                        ),
                      ),
                    ),
                    _StepArrow(delay: Duration(milliseconds: 300)),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 360),
                        offset: Offset(DeckMotion.slideNudge, 0),
                        child: _StepCard(
                          step: 'ADIM 3',
                          title: 'Jüri kartı',
                          line: 'Yıldız + rozet',
                          accentColor: DeckColors.googleGreen,
                          visual: _ReviewCardReplica(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: _gap),
              DeckReveal(
                delay: const Duration(milliseconds: 480),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _bannerPaddingHorizontal,
                    vertical: _bannerPaddingVertical,
                  ),
                  decoration: BoxDecoration(
                    color: DeckColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(_bannerRadius),
                    border:
                        Border.all(color: DeckColors.googleYellow.withValues(alpha: _bannerBorderOpacity), width: 2),
                  ),
                  child: const Text(
                    'Doğru tepsi = 100 puan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _bannerTextSize,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.googleYellow,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.line,
    required this.accentColor,
    required this.visual,
  });

  static const double _padding = 26;
  static const double _titleSize = 40;
  static const double _lineSize = 28;
  static const double _lineGap = 8;

  final String step;
  final String title;
  final String line;
  final Color accentColor;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    return DeckCard(
      padding: const EdgeInsets.all(_padding),
      borderColor: accentColor.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeckBadge(label: step, color: accentColor),
          Expanded(child: Center(child: visual)),
          Text(
            title,
            style: const TextStyle(
              fontFamily: DeckFonts.cardDisplay,
              fontSize: _titleSize,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          const SizedBox(height: _lineGap),
          Text(
            line,
            style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: _lineSize, color: DeckColors.offWhite),
          ),
        ],
      ),
    );
  }
}

class _TrayVisual extends StatelessWidget {
  const _TrayVisual();

  static const double _itemSize = 132;
  static const double _itemGap = 12;
  static const double _itemRadius = 18;
  static const List<String> _items = [
    'espresso.png',
    if (isIzmirDeck) 'izmir_bomba.png' else 'baklava.png',
    'sugar_jar.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, item) in _items.indexed) ...[
          if (index > 0) const SizedBox(width: _itemGap),
          ClipRRect(
            borderRadius: BorderRadius.circular(_itemRadius),
            child: Image.asset('assets/cafe/$item', width: _itemSize, height: _itemSize, fit: BoxFit.cover),
          ),
        ],
      ],
    );
  }
}

class _ServeButtonMockup extends StatelessWidget {
  const _ServeButtonMockup();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 310,
          height: 118,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.35), width: 3),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 22),
          decoration: BoxDecoration(
            color: DeckColors.googleBlue,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: DeckColors.googleBlue.withValues(alpha: 0.32),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_rounded, color: DeckColors.navy, size: 34),
              SizedBox(width: 12),
              Text(
                'Servis Et',
                style: TextStyle(
                  fontFamily: DeckFonts.sans,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: DeckColors.navy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCardReplica extends StatelessWidget {
  const _ReviewCardReplica();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.65), width: 1.6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: Transform.scale(
                    scale: 1.22,
                    alignment: const Alignment(0, -0.25),
                    child: Image.asset('assets/cafe/customer_happy.png', fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var star = 0; star < 5; star++)
                        const Icon(Icons.star_rounded, size: 28, color: DeckColors.googleYellow),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tam kıvamında şeker!',
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const PillTag(
            label: 'Jüri: Canlı Gemini',
            color: DeckColors.googleGreen,
            icon: Icons.verified_rounded,
          ),
        ],
      ),
    );
  }
}

class _StepArrow extends StatelessWidget {
  const _StepArrow({required this.delay});

  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: DeckReveal(
          delay: delay,
          offset: const Offset(12, 0),
          child: const DeckFlowConnector(
            color: DeckColors.onGroundAccent,
            width: 44,
          ),
        ),
      ),
    );
  }
}
