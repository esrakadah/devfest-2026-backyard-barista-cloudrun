import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Proportional 40-minute agenda map: 5 min live game, 21 min tech, 10 min podium + Q&A.
class TodayPlanSlide extends FlutterDeckSlideWidget {
  const TodayPlanSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/today-plan',
            title: '4. Bugün: üç parça, kırk dakika',
            speakerNotes: 'SAY\n'
                '- Kırk dakikamız üç parça: önce beş dakika telefonunuzla canlı oynuyorsunuz, ilk üçe ödül var.\n'
                '- İkinci parça yirmi bir dakika: doğrudan koda dalıp bu oyunda bulduğum beş sınırı ve beş kuralı açıyoruz; arada laptopta yerel Gemma 4 çalışacak.\n'
                '- Son on dakika: üç dakika podyum ve ödüller, ardından yedi dakika soru-cevap.\n'
                'NEXT  "Oyuna geçmeden önce salonla tek bir soru oynayalım."',
          ),
        );

  static const double _gap = 18;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'BUGÜN · 40 DAKİKA',
          title: 'Üç parça, kırk dakika',
          subtitle: 'Yapmak kolay. Canlıya alınca ne oluyor?',
          act: StoryAct.hook,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RoundTimelineBar(
                rounds: [
                  (label: '1 · OYUN', minutes: 5, color: DeckColors.googleGreen),
                  (label: '2 · 5 KURAL + GEMMA', minutes: 21, color: DeckColors.googleYellow),
                  (label: '3 · PODYUM + S&C', minutes: 10, color: DeckColors.googleBlue),
                ],
                captionText: '4 dk açılış + 5 dk canlı oyun + 21 dk mimari + 10 dk podyum ve sorular',
              ),
              SizedBox(height: _gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _HorizontalPartStrip(
                        badge: '1 · 5 DK',
                        icon: Icons.sports_esports_rounded,
                        title: 'Canlı oyun',
                        scope: "QR ile katıl · İlk 3'e ödül",
                        accentColor: DeckColors.googleGreen,
                      ),
                    ),
                    SizedBox(height: 14),
                    Expanded(
                      child: _HorizontalPartStrip(
                        badge: '2 · 21 DK',
                        icon: Icons.rule_rounded,
                        title: 'Beş prod kuralı',
                        scope: 'Kod + yerel Gemma 4',
                        accentColor: DeckColors.googleYellow,
                      ),
                    ),
                    SizedBox(height: 14),
                    Expanded(
                      child: _HorizontalPartStrip(
                        badge: '3 · 10 DK',
                        icon: Icons.emoji_events_rounded,
                        title: 'Podyum ve S&C',
                        scope: 'Ödül (3 dk) + Soru-cevap (7 dk)',
                        accentColor: DeckColors.googleBlue,
                        trailingPills: ['Dash', 'Gözlük', 'Sticker'],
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

class _HorizontalPartStrip extends StatelessWidget {
  const _HorizontalPartStrip({
    required this.badge,
    required this.icon,
    required this.title,
    required this.scope,
    required this.accentColor,
    this.trailingPills = const [],
  });

  final String badge;
  final IconData icon;
  final String title;
  final String scope;
  final Color accentColor;
  final List<String> trailingPills;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.48), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: accentColor.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, size: 42, color: accentColor),
          ),
          const SizedBox(width: 24),
          SizedBox(
            width: 170,
            child: DeckBadge(label: badge, color: accentColor),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: 390,
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: DeckFonts.cardDisplay,
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              scope,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          if (trailingPills.isNotEmpty)
            Wrap(
              spacing: 10,
              children: [
                for (final pill in trailingPills) PillTag(label: pill, color: DeckColors.googleYellow),
              ],
            ),
        ],
      ),
    );
  }
}
