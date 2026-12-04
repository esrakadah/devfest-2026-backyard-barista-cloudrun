import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Five-stop DevFest 2026 tour opener connecting Berlin, Gaziantep, Konya and Eskişehir to İzmir.
class TourArcSlide extends FlutterDeckSlideWidget {
  const TourArcSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/tour-arc',
            title: '4. Beş durak, beş canlı sınır',
            speakerNotes: 'SAY\n'
                '- [1:00] Bu oyun tek gecelik demo değil: Berlin prototipinden Gaziantep atölyesine dört sahneden geçti.\n'
                "- [İŞARET ET: Konya] Konya'da 850 telefon aynı anda bağlandı: 3.581 Gemini çağrısı, dakikada 341 istek.\n"
                "- Geçen hafta Eskişehir'de son pürüzleri yakaladık. Bugün İzmir'de o dört duraktan süzülen beş kuralı konuşuyoruz.\n"
                'NEXT  "Kırk dakikamızı nasıl böldüğümüze bakalım, sonra hemen oyuna geçiyoruz."',
          ),
        );

  static const List<TourStopData> _stops = [
    TourStopData(
      city: 'Berlin',
      date: '14 KAS',
      roleLine: 'Vibe Lounge',
      metricLine: 'İlk prototip',
      color: DeckColors.googleBlue,
    ),
    TourStopData(
      city: 'Gaziantep',
      date: '15 KAS',
      roleLine: '80 dk atölye',
      metricLine: 'Türkçe prompt',
      color: DeckColors.googleRed,
    ),
    TourStopData(
      city: 'Konya',
      date: '21 KAS',
      roleLine: '850 kişi',
      metricLine: '3.581 çağrı · 0 hata',
      color: DeckColors.googleGreen,
      nodeScale: 1.25,
    ),
    TourStopData(
      city: 'Eskişehir',
      date: '29 KAS',
      roleLine: 'Canlı analiz',
      metricLine: 'Yeşil test, 5 hata',
      color: DeckColors.halftoneBlue,
    ),
    TourStopData(
      city: 'İzmir',
      date: '5 ARA · BUGÜN',
      roleLine: '40 dk',
      metricLine: '5 mimari kural',
      color: DeckColors.googleYellow,
      isCurrent: true,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'DEVFEST 2026 · BEŞ DURAK',
          title: 'Beş durak, beş canlı sınır',
          act: StoryAct.hook,
          child: Center(child: TourMilestoneTrack(stops: _stops)),
        );
      },
    );
  }
}
