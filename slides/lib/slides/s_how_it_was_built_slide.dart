import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 9: how the game was built across four DevFest stages, and why green tests still left five architecture gaps.
class HowItWasBuiltSlide extends FlutterDeckSlideWidget {
  const HowItWasBuiltSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/how-it-was-built',
            title: '9. Bu oyun nasıl yazıldı',
            speakerNotes: 'SAY\n'
                '- Dört araç: AI Studio ilk prototipi çıkardı, Antigravity dosya yapısını ve testleri yazdı, Flame + Flutter sahneyi kurdu, Cloud Run yayına aldı.\n'
                '- Bugün repoda 105 Dart ve 7 Python testi yeşil.\n'
                '- Yine de Antep, Konya ve Eskişehir sahnelerinde oyunu gerçek salona çıkarınca prod mimarisinde beş kritik sınır keşfettim.\n'
                'NEXT  "Bu beş mimari sınırı şimdi tek haritada görelim."',
          ),
        );

  static const double _gap = 18;
  static const double _toolTitleSize = 34;
  static const double _toolLineSize = 30;
  static const double _bannerPaddingHorizontal = 30;
  static const double _bannerPaddingVertical = 22;
  static const double _bannerTextSize = 38;
  static const double _bannerRadius = 18;
  static const double _bannerBorderOpacity = 0.7;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'BU OYUN NASIL YAZILDI',
          title: 'Dört araç, 112 yeşil test, çalışan bir oyun',
          act: StoryAct.tools,
          accentColor: DeckColors.halftoneBlue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'AI STUDIO',
                        title: 'Prototip birkaç dakika',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        bullets: [
                          'Tarayıcıda çalışan ilk oyun akışı.',
                          'Prompt sözleşmeleri GitHub reposunda.',
                          'Hız muazzam; sınırları ise siz koymalısınız.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'ANTIGRAVITY',
                        title: '105 Dart + 7 Python testi',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleYellow,
                        bullets: [
                          'Çok dosyalı refactor ve test üretimi.',
                          'Widget + BFF + circuit breaker testleri.',
                          'Yeşil suite temel şart, ama tek başına yetmez.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'FLAME + FLUTTER',
                        title: '60fps sahne ve HUD',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          'Sahne Flame, raflar ve tepsi Flutter.',
                          'Aynı kodda hem masaüstü hem mobil web.',
                          'Yarışan async ve ağ yükünü tezgahta yakaladık.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'CLOUD RUN',
                        title: 'Nginx + Python sidecar',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleRed,
                        bullets: [
                          'Statik web + BFF + admin API tek container.',
                          'Konya 850 kişide sıfır sunucu müdahalesi.',
                          'Asıl dersler canlı trafik gelince çıktı.',
                        ],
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
                  border: Border.all(
                    color: DeckColors.googleYellow.withValues(alpha: _bannerBorderOpacity),
                    width: 2,
                  ),
                ),
                child: const Text(
                  'Demo çalışıyor. 112 test yeşil. Yine de prod sınırlarını canlı salon gösterdi.',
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
