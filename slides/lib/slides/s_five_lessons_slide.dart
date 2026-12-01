import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 10: problem-first 5-boundary roadmap tying Slide 07 gameplay directly to Rules 1-5.
class FiveLessonsSlide extends FlutterDeckSlideWidget {
  const FiveLessonsSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/five-lessons',
            title: '10. Yeşil teste rağmen 5 canlı sınır',
            speakerNotes: 'SAY\n'
                '- Az önce oynadığınız oyunda testler yeşilken karşımıza beş canlı soru çıktı.\n'
                '- Bir: tatlıya tuz attığınızda ya da bir curl isteği geldiğinde kararı kim verir? İki: hızlı ardışık basışta eski kart yeni müşteriye neden yapışır?\n'
                '- Üç: giriş yoksa skor hilesi nasıl durdurulur? Dört: 850 telefonda rozet neden değişti? Beş: 3.581 çağrının faturası ve Wasm gerçeği.\n'
                'NEXT  "İlk soruyla başlayalım: Görev 1\'deki tuzu model mi, kod mu yakaladı?"',
          ),
        );

  static const List<BoundaryItemData> _items = [
    BoundaryItemData(
      number: 1,
      area: '1 · AI SINIRI',
      question: 'Tuzlu Bomba + açık proxy: kararı kim verir?',
      color: DeckColors.googleRed,
    ),
    BoundaryItemData(
      number: 2,
      area: '2 · ASYNC DURUM',
      question: "Görev 3'te hızlı basışta eski kart neden yapışır?",
      color: DeckColors.googleBlue,
    ),
    BoundaryItemData(
      number: 3,
      area: '3 · GÜVENLİK',
      question: "Login yoksa DevTools'tan 99.999 puan nasıl kesilir?",
      color: DeckColors.googleGreen,
    ),
    BoundaryItemData(
      number: 4,
      area: '4 · DAYANIKLILIK',
      question: "Görev 2'de rozet neden değişti? (850 telefon)",
      color: DeckColors.googleYellow,
    ),
    BoundaryItemData(
      number: 5,
      area: '5 · EKONOMİ',
      question: '3.581 çağrının faturası ve Wasm gerçeği',
      color: DeckColors.halftoneBlue,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'BUGÜN NE GÖRECEĞİZ',
          title: 'Yeşil teste rağmen 5 canlı sınır',
          act: StoryAct.realNumbers,
          child: BoundaryMapList(items: _items),
        );
      },
    );
  }
}
