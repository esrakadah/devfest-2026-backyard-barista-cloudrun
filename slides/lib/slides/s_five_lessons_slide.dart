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
                '- [0:55] Az önce oynadığınız oyunda beş ipucu vardı. Bu pano o beş dedektif ipucunun haritası.\n'
                "- Bir: Görev 1. Tuzlu Bomba'ya kim karar verir? İki: Görev 3. Hızlı basışta eski kart neden yapışır?\n"
                '- Üç: liderlik tablosu ortada. Giriş yoksa skor hilesini ne durdurur?\n'
                "- Dört: Görev 2'deki o rozet. 850 telefonda neden değişti? Beş: Konya yükü, Wi-Fi kesilmesi ve Wasm gerçeği.\n"
                'NEXT  "İlk ipucuyla açalım: Görev 1\'deki tuzu yapay zeka mı yakaladı, sunucu mu?"',
          ),
        );

  static const List<BoundaryItemData> _items = [
    BoundaryItemData(
      number: 1,
      area: 'AI SINIRI',
      question: 'Görev 1: Tuzlu Bomba kararını kim verir?',
      color: DeckColors.googleRed,
    ),
    BoundaryItemData(
      number: 2,
      area: 'ASYNC DURUM',
      question: "Görev 3'te hızlı basışta eski kart neden yapışır?",
      color: DeckColors.googleBlue,
    ),
    BoundaryItemData(
      number: 3,
      area: 'GÜVENLİK',
      question: "Giriş yoksa DevTools'tan 99.999 puan nasıl kesilir?",
      color: DeckColors.googleGreen,
    ),
    BoundaryItemData(
      number: 4,
      area: 'DAYANIKLILIK',
      question: "Görev 2'de rozet neden değişti? (850 telefon)",
      color: DeckColors.googleYellow,
    ),
    BoundaryItemData(
      number: 5,
      area: 'EKONOMİ',
      question: '3.581 çağrının faturası ve Wasm gerçeği',
      color: DeckColors.halftoneBlue,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'AZ ÖNCE OYNADIKLARINIZ',
          title: 'Yeşil teste rağmen 5 canlı sınır',
          act: StoryAct.realNumbers,
          child: BoundaryMapList(items: _items),
        );
      },
    );
  }
}
