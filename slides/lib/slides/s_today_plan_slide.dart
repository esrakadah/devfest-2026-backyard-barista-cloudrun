import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The map of the half hour, shown before the hall is asked to do anything: play, five rules, podium.
class TodayPlanSlide extends FlutterDeckSlideWidget {
  const TodayPlanSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/today-plan',
            title: '4. Bugün: 40 dakika, üç parça',
            speakerNotes: 'SAY\n'
                '- Kırk dakikamız üç parça: önce beş dakika telefonunuzla canlı oynuyorsunuz, ilk üçe ödül var.\n'
                '- İkinci parça yirmi üç dakika: doğrudan koda dalıp bu oyunda bulduğum beş hatayı ve beş kuralı açıyoruz; arada laptopta yerel Gemma 4 çalışacak.\n'
                '- Son sekiz dakika podyum, ödüller ve en az altı dakika rahat soru-cevap.\n'
                'NEXT  "Oyuna geçmeden önce salonla tek bir soru oynayalım."',
          ),
        );

  static const double _gap = 20;
  static const double _bannerPaddingHorizontal = 30;
  static const double _bannerPaddingVertical = 22;
  static const double _bannerTextSize = 40;
  static const double _bannerRadius = 18;
  static const double _bannerBorderOpacity = 0.7;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'BUGÜN NE YAPACAĞIZ',
          title: '40 dakika, üç parça',
          act: StoryAct.hook,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _PartCard(
                        badge: '1 · YAKLAŞIK 5 DK',
                        icon: Icons.sports_esports,
                        title: 'Önce oynuyoruz',
                        lines: ['Telefonunuzla canlı oyuna girin.', 'İlk üçe ödül: Dash, gözlük, sticker.'],
                        accentColor: DeckColors.googleGreen,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _PartCard(
                        badge: '2 · YAKLAŞIK 23 DK',
                        icon: Icons.rule,
                        title: 'Beş kural, sıfır masal',
                        lines: ['Gerçek hatalar, gerçek testler.', 'Arada laptopta canlı Gemma 4.'],
                        accentColor: DeckColors.googleYellow,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _PartCard(
                        badge: '3 · YAKLAŞIK 8 DK',
                        icon: Icons.emoji_events,
                        imageAssetPath: isIzmirDeck ? null : 'assets/images/konya_prizes.jpg',
                        title: 'Podyum ve sorular',
                        lines: ['Kazananlar sahneye.', 'Sonra 6+ dakika soru-cevap.'],
                        accentColor: DeckColors.googleBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: _gap),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: _bannerPaddingHorizontal,
                  vertical: _bannerPaddingVertical,
                ),
                decoration: BoxDecoration(
                  color: DeckColors.surfaceInset,
                  borderRadius: BorderRadius.circular(_bannerRadius),
                  border: Border.all(color: DeckColors.googleYellow.withValues(alpha: _bannerBorderOpacity), width: 2),
                ),
                child: const Text(
                  'Yapmak artık kolay. Bugünün konusu: canlıya aldıktan sonra olanlar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _bannerTextSize,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.googleYellow,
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

class _PartCard extends StatelessWidget {
  const _PartCard({
    required this.badge,
    required this.icon,
    required this.title,
    required this.lines,
    required this.accentColor,
    this.imageAssetPath,
  });

  static const double _padding = 26;
  static const double _iconSize = 170;
  static const double _photoRadius = 18;
  static const double _titleSize = 46;
  static const double _lineSize = 30;
  static const double _lineGap = 8;
  static const double _borderOpacity = 0.45;

  final String badge;
  final IconData icon;
  final String? imageAssetPath;
  final String title;
  final List<String> lines;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final assetPath = imageAssetPath;
    return DeckCard(
      padding: const EdgeInsets.all(_padding),
      borderColor: accentColor.withValues(alpha: _borderOpacity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeckBadge(label: badge, color: accentColor),
          Expanded(
            child: assetPath == null
                ? Center(child: Icon(icon, size: _iconSize, color: accentColor))
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_photoRadius),
                          border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.7), width: 2),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(assetPath, fit: BoxFit.cover),
                      ),
                    ),
                  ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontFamily: DeckFonts.cardDisplay,
              fontSize: _titleSize,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          for (final line in lines) ...[
            const SizedBox(height: _lineGap),
            Text(
              line,
              style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: _lineSize, color: DeckColors.offWhite),
            ),
          ],
        ],
      ),
    );
  }
}
