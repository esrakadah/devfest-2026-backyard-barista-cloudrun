import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Five-stop DevFest 2026 tour opener connecting Berlin, Gaziantep, Konya and Eskişehir to İzmir.
class TourArcSlide extends FlutterDeckSlideWidget {
  const TourArcSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/tour-arc',
            title: '3. Dört sahneden süzülen beş kural',
            speakerNotes: 'SAY\n'
                '- Bu oyun tek gecelik bir demo değil: Berlin ile başlayan DevFest turunun beşinci durağı.\n'
                "- Her sahne yeni bir sınır gösterdi: Antep atölyesi, ardından Konya'da 850 kişilik salonda 3.581 canlı Gemini çağrısı ve dakikada 341 istek zirvesi.\n"
                "- Geçen hafta Eskişehir'deki prod derslerinden sonra bugün İzmir'de bu dört sahnenin özünü, beş kurala indirdik.\n"
                'NEXT  "Bugünkü kırk dakikayı üç parçaya böldük."',
          ),
        );

  static const double _gap = 16;
  static const double _arrowSize = 30;
  static const double _bannerPaddingHorizontal = 30;
  static const double _bannerPaddingVertical = 20;
  static const double _bannerTextSize = 36;
  static const double _bannerRadius = 18;
  static const double _bannerBorderOpacity = 0.7;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'DEVFEST 2026 · BEŞ DURAK',
          title: 'Dört sahneden süzülen beş kural',
          act: StoryAct.hook,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _TourStopCard(
                        city: 'Berlin',
                        date: '14 KAS',
                        role: 'Vibe Lounge',
                        finding: 'İlk oyun ve üç katmanlı şehir fikri.',
                        accentColor: DeckColors.googleBlue,
                      ),
                    ),
                    _TourArrow(),
                    Expanded(
                      child: _TourStopCard(
                        city: 'Gaziantep',
                        date: '15 KAS',
                        role: '80 dk atölye',
                        finding: 'Türkçe istemler ve canlı şaka testi.',
                        accentColor: DeckColors.googleRed,
                      ),
                    ),
                    _TourArrow(),
                    Expanded(
                      child: _TourStopCard(
                        city: 'Konya',
                        date: '21 KAS',
                        role: '850 kişilik salon',
                        finding: '3.581 canlı çağrı.\n341/dk zirve, 0 kesinti.',
                        accentColor: DeckColors.googleGreen,
                      ),
                    ),
                    _TourArrow(),
                    Expanded(
                      child: _TourStopCard(
                        city: 'Eskişehir',
                        date: '29 KAS',
                        role: 'Prod dersleri',
                        finding: 'Test yeşil olsa da kalan hatalar.',
                        accentColor: DeckColors.halftoneBlue,
                      ),
                    ),
                    _TourArrow(),
                    Expanded(
                      child: _TourStopCard(
                        city: 'İzmir',
                        date: '5 ARA · BUGÜN',
                        role: '40 dk ana salon',
                        finding: '4 sahnenin özü: 5 mühendislik kuralı.',
                        accentColor: DeckColors.googleYellow,
                        isCurrent: true,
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
                  'Her sahne yeni bir sınır gösterdi. Bugün o 4 sahneden süzülen 5 kuralı açıyoruz.',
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

class _TourStopCard extends StatelessWidget {
  const _TourStopCard({
    required this.city,
    required this.date,
    required this.role,
    required this.finding,
    required this.accentColor,
    this.isCurrent = false,
  });

  static const double _padding = 22;
  static const double _citySize = 38;
  static const double _roleSize = 24;
  static const double _findingSize = 25;
  static const double _borderOpacity = 0.55;

  final String city;
  final String date;
  final String role;
  final String finding;
  final Color accentColor;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return DeckCard(
      padding: const EdgeInsets.all(_padding),
      backgroundColor: isCurrent ? DeckColors.surfaceElevated : DeckColors.surface,
      borderColor: isCurrent ? accentColor : accentColor.withValues(alpha: _borderOpacity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeckBadge(label: date, color: accentColor),
          const Spacer(),
          Text(
            city,
            style: TextStyle(
              fontFamily: DeckFonts.cardDisplay,
              fontSize: _citySize,
              fontWeight: FontWeight.w700,
              color: isCurrent ? accentColor : DeckColors.offWhite,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            role,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: _roleSize,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            finding,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _findingSize,
              height: 1.3,
              color: DeckColors.offWhite,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _TourArrow extends StatelessWidget {
  const _TourArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        child: Icon(Icons.arrow_forward_rounded, size: TourArcSlide._arrowSize, color: DeckColors.mutedText),
      ),
    );
  }
}
