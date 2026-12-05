import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Clean three-part agenda: live game, 5 architectural lessons, and podium + Q&A.
class TodayPlanSlide extends FlutterDeckSlideWidget {
  const TodayPlanSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/today-plan',
            title: '3. Bugün neler yapacağız?',
            speakerNotes: 'SAY\n'
                '- [0:40] Bugün üç adımda ilerleyeceğiz: önce birlikte canlı oyun oynayacağız, sonra kodu açıp beş mimari dersi konuşacağız, sonda podyum ve soru-cevap yapacağız.\n'
                '- Göstereceğim oyun bir localhost demosu değil: geçen ay 850 kişilik salonda aynı anda canlı yüke girdi, 3.581 Gemini çağrısında gerçek sınırları gördük. Teknik bölümde o beş dersi açacağız, arada laptopta yerel Gemma 4 de canlı çalışacak.\n'
                '- Canlı oyunda ilk üçe ödül var: birinciye Dash, ikinciye Google Cloud gözlüğü, üçüncüye Dart tişörtü.\n'
                'NEXT  "Hemen oyuna geçelim: sadece üç adım."',
          ),
        );

  static const double _verticalPadding = 12;
  static const double _cardGap = 22;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'AJANDA',
          title: 'Bugün neler yapacağız?',
          act: StoryAct.hook,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: _verticalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: DeckReveal(
                    delay: Duration(milliseconds: 120),
                    child: _HorizontalPartStrip(
                      badge: '01',
                      icon: Icons.sports_esports_rounded,
                      title: 'Canlı oyun',
                      scope: 'Salonda QR ile birlikte oynuyoruz',
                      accentColor: DeckColors.googleGreen,
                    ),
                  ),
                ),
                SizedBox(height: _cardGap),
                Expanded(
                  child: DeckReveal(
                    delay: Duration(milliseconds: 220),
                    child: _HorizontalPartStrip(
                      badge: '02',
                      icon: Icons.architecture_rounded,
                      title: '5 mimari ders',
                      scope: 'Gerçek kod + laptopta yerel Gemma 4',
                      accentColor: DeckColors.googleYellow,
                    ),
                  ),
                ),
                SizedBox(height: _cardGap),
                Expanded(
                  child: DeckReveal(
                    delay: Duration(milliseconds: 320),
                    child: _HorizontalPartStrip(
                      badge: '03',
                      icon: Icons.emoji_events_rounded,
                      title: 'Podyum ve Soru-Cevap',
                      scope: 'Kazananlar, ödüller ve sorularınız',
                      accentColor: DeckColors.googleBlue,
                      trailingPills: ['Dash', 'Gözlük', 'Dart Tişörtü'],
                    ),
                  ),
                ),
              ],
            ),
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

  static const double _badgeWidth = 96;
  static const double _titleWidth = 440;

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
            width: _badgeWidth,
            child: DeckBadge(label: badge, color: accentColor),
          ),
          const SizedBox(width: 20),
          SizedBox(
            width: _titleWidth,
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
