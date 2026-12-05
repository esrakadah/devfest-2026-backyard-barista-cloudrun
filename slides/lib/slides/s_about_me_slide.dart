import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Who is talking: stage and community photos, the communities she hosts and the book.
class AboutMeSlide extends FlutterDeckSlideWidget {
  const AboutMeSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/about-me',
            title: '2. Merhaba, ben Esra',
            speakerNotes: 'SAY\n'
                "- [0:40] Merhaba, ben Esra. Berlin'de Antigua Mobile'da Tech Lead olarak çalışıyorum, aynı zamanda Flutter ve Dart alanında Google Developer Expert'im.\n"
                "- [SOLA İŞARET ET] Solda gördüğünüz gibi toplulukla sahnede olmayı çok seviyorum: Fluttercon'lar, Google I/O Connect Berlin ve Mountain View'daki Google I/O'dan kareler var.\n"
                '- [SAĞA İŞARET ET] Sağda ise ortak yazarlarından olduğum Flutter Design Patterns and Best Practices kitabını ve yürüttüğüm toplulukları görüyorsunuz:\n'
                "- Flutter Berlin: Berlin'deki Flutter geliştiricileriyle düzenli buluşmalar yaptığımız topluluk.\n"
                '- GDG Cloud Berlin: buradaki DevFest gibi Google Developer Groups çatısı altındaki bulut topluluğumuz.\n'
                '- Flutteristas: kadınlar ve non-binary geliştiriciler için kurduğumuz global Flutter topluluğu.\n'
                '- Flutter Community AI Circle: Flutter ve yapay zeka kesişiminde içerik ve etkinlik ürettiğimiz topluluk.\n'
                'NEXT  "Şimdi gelelim bugüne: kırk dakikada birlikte ne yapacağız?"',
          ),
        );

  static const double _gap = 24;
  static const double _photoAspectRatio = 1408 / 792;
  static const double _photoRadius = 22;
  static const double _photoBorderWidth = 3;
  static const double _captionGap = 12;
  static const double _captionSize = 28;
  static const int _shortFactFlex = 3;
  static const int _bookFactFlex = 5;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KİM KONUŞUYOR',
          title: 'Merhaba, ben Esra',
          act: StoryAct.hook,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 80),
                        initialScale: 0.97,
                        offset: Offset(0, 22),
                        child:
                            _PhotoCard(assetPath: 'assets/images/about_photos.png', caption: 'Sahnede ve toplulukta'),
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 170),
                        initialScale: 0.97,
                        offset: Offset(0, 22),
                        child: _PhotoCard(
                          assetPath: 'assets/images/about_communities.png',
                          caption: 'Yürüttüğüm topluluklar ve kitap',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: _shortFactFlex,
                      child: DeckReveal(
                        delay: Duration(milliseconds: 260),
                        child: _GdeBadgeChip(),
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      flex: _shortFactFlex,
                      child: DeckReveal(
                        delay: Duration(milliseconds: 330),
                        child: _FactChip(label: 'TECH LEAD', value: 'Antigua Mobile, Berlin'),
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      flex: _bookFactFlex,
                      child: DeckReveal(
                        delay: Duration(milliseconds: 400),
                        child: _FactChip(label: 'KİTAP', value: 'Flutter Design Patterns and Best Practices'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.assetPath, required this.caption});

  final String assetPath;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: AspectRatio(
            aspectRatio: AboutMeSlide._photoAspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AboutMeSlide._photoRadius),
                border: Border.all(color: DeckColors.onGroundAccent, width: AboutMeSlide._photoBorderWidth),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AboutMeSlide._photoRadius),
                child: Image.asset(assetPath, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        const SizedBox(height: AboutMeSlide._captionGap),
        Text(
          caption,
          style: const TextStyle(
            fontFamily: DeckFonts.sans,
            fontSize: AboutMeSlide._captionSize,
            fontWeight: FontWeight.w700,
            color: DeckColors.onGroundAccent,
          ),
        ),
      ],
    );
  }
}

class _GdeBadgeChip extends StatelessWidget {
  const _GdeBadgeChip();

  static const double _paddingHorizontal = 16;
  static const double _paddingVertical = 10;
  static const double _radius = 16;
  static const double _borderOpacity = 0.6;
  static const double _badgeHeight = 56;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _paddingHorizontal, vertical: _paddingVertical),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: _borderOpacity), width: 1.5),
      ),
      child: Center(
        child: Image.asset(
          'assets/images/gde_lockup_dark.png',
          height: _badgeHeight,
          fit: BoxFit.contain,
          semanticLabel: 'Google Developer Experts',
        ),
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.label, required this.value});

  static const double _paddingHorizontal = 22;
  static const double _paddingVertical = 16;
  static const double _radius = 16;
  static const double _borderOpacity = 0.6;
  static const double _labelSize = 20;
  static const double _valueSize = 28;
  static const double _labelGap = 4;

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _paddingHorizontal, vertical: _paddingVertical),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: _borderOpacity), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: _labelSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: DeckColors.googleYellow,
            ),
          ),
          const SizedBox(height: _labelGap),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _valueSize,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
        ],
      ),
    );
  }
}
