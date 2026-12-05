import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Proportional 40-minute agenda map: 4m opening + 6m live game + 19m tech + 11m podium & Q&A.
class TodayPlanSlide extends FlutterDeckSlideWidget {
  const TodayPlanSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/today-plan',
            title: '5. Bugün: kırk dakika',
            speakerNotes: 'SAY\n'
                '- [0:50] Sözleşmemiz kırk dakika: 4 dakika açılış, 6 dakika canlı oyun, 19 dakika teknik bölüm, 11 dakika kapanış.\n'
                '- İlk üç oyuncuya ödül var: Dash, Google Cloud gözlük ve sticker seti.\n'
                '- Teknik bölümde beş canlı kuralı açacağız. Arada laptopta yerel Gemma 4 de canlı çalışacak.\n'
                '- Sonda 4 dakika podyum ve ödül, 7 dakika da soru-cevap yapacağız.\n'
                'NEXT  "Hemen oyuna geçelim: sadece üç adım."',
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
                  (label: 'AÇILIŞ', minutes: 4, color: DeckColors.halftoneBlue),
                  (label: '1 · OYUN', minutes: 6, color: DeckColors.googleGreen),
                  (label: '2 · 5 KURAL + GEMMA', minutes: 19, color: DeckColors.googleYellow),
                  (label: '3 · PODYUM + S&C', minutes: 11, color: DeckColors.googleBlue),
                ],
                captionText: '4 dk açılış + 6 dk canlı oyun + 19 dk 5 kural & Gemma + 11 dk podyum & sorular = 40 dk',
              ),
              SizedBox(height: _gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 220),
                        child: _HorizontalPartStrip(
                          badge: '1 · 6 DK',
                          icon: Icons.sports_esports_rounded,
                          title: 'Canlı oyun',
                          scope: "2 örnek + 3 dk QR yarışı · İlk 3'e ödül",
                          accentColor: DeckColors.googleGreen,
                        ),
                      ),
                    ),
                    SizedBox(height: 14),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 310),
                        child: _HorizontalPartStrip(
                          badge: '2 · 19 DK',
                          icon: Icons.rule_rounded,
                          title: 'Beş canlı mimari kural',
                          scope: 'Kod + yerel Gemma 4',
                          accentColor: DeckColors.googleYellow,
                        ),
                      ),
                    ),
                    SizedBox(height: 14),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 400),
                        child: _HorizontalPartStrip(
                          badge: '3 · 11 DK',
                          icon: Icons.emoji_events_rounded,
                          title: 'Podyum ve S&C',
                          scope: 'Özet & ödül (4 dk) + Soru-cevap (7 dk)',
                          accentColor: DeckColors.googleBlue,
                          trailingPills: ['Dash', 'Gözlük', 'Sticker'],
                        ),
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
