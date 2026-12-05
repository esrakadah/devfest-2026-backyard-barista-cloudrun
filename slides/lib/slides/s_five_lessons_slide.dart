import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 9: problem-first 5-boundary roadmap tying Slide 6 gameplay directly to Rules 1-5.
class FiveLessonsSlide extends FlutterDeckSlideWidget {
  const FiveLessonsSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/five-lessons',
            title: '9. Canlı salonda karşımıza çıkan 5 sınır',
            speakerNotes: 'SAY\n'
                '- [0:55] Az önce oyunda gördüğünüz detaylar aslında gerçek hayattaki beş mimari sorunun birebir karşılığı.\n'
                "- Birinci sınır AI sınırı: Görev 1'de İzmir Bomba'ya tuz attınız, buna yapay zeka mı karar vermeli kod mu?\n"
                "- İkinci sınır async durum: Görev 3'te art arda hızlı bastığınızda önceki kart neden yeninin üstüne yapışabiliyor?\n"
                "- Üçüncü sınır güvenlik: Giriş ekranı koymadan, birisi tarayıcıdan DevTools'u açıp kendine 99.999 puan yazmasın diye ne yapıyoruz?\n"
                "- Dördüncü sınır dayanıklılık: Görev 2'de neden bazılarınızda Canlı Gemini, bazılarınızda Yerel JSON rozeti çıktı ve yüzlerce telefon aynı Wi-Fi'da yüklenince ne oluyor?\n"
                '- Beşinci sınır ise ekonomi: Binlerce çağrının token maliyeti ve tarayıcı paketi için WebAssembly gerçekten daha mı hafif?\n'
                'NEXT  "Hemen ilk sınırla başlayalım: İzmir Bomba\'daki tuzu yapay zeka mı yakalar, kod mu?"',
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
          title: 'Canlı salonda karşımıza çıkan 5 sınır',
          act: StoryAct.realNumbers,
          child: BoundaryMapList(items: _items),
        );
      },
    );
  }
}
