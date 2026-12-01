import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The whole tool tour on one slide, ending on the frame of the talk: it works, its tests were
/// green, and it still had five bugs.
class HowItWasBuiltSlide extends FlutterDeckSlideWidget {
  const HowItWasBuiltSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/how-it-was-built',
            title: '9. Bu oyun nasıl yazıldı',
            speakerNotes: 'SAY\n'
                '- Dört araç: AI Studio prototipi çıkardı, Antigravity dosya yapısını ve testleri yazdı, Flame + Flutter sahneyi kurdu, Cloud Run yayına aldı.\n'
                '- Tüm testler yeşildi; yine de canlıya çıkınca kodda beş gerçek hata buldum.\n'
                "- Çalışıyor olması ve testlerin yeşil olması, prod'da doğru çalışacağı anlamına gelmiyor.\n"
                'NEXT  "Bu beş hatadan çıkardığım beş kurala geçelim."',
          ),
        );

  static const double _gap = 18;
  static const double _toolTitleSize = 34;
  static const double _toolLineSize = 30;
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
          eyebrow: 'BU OYUN NASIL YAZILDI',
          title: 'Dört araç, çalışan bir oyun',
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
                        title: 'İsteğini yaz, uygulamayı al',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        bullets: [
                          'Google AI Studio: tarayıcıda çalışır, kurulum yok.',
                          'Ne istediğini yazarsın, çalışan bir uygulama üretir.',
                          "İstek metinleri (prompt) GitHub'da.",
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'ANTIGRAVITY',
                        title: 'Bir istek, birçok dosya',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleYellow,
                        bullets: [
                          "Google'ın AI destekli kod editörü.",
                          'Tek istekle birçok dosyayı değiştirir.',
                          'Kodu yazar, testleri çalıştırır.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'FLAME + FLUTTER',
                        title: 'Sahne Flame, tezgah Flutter',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          'Flutter: tek kodla web ve mobil uygulama.',
                          'Flame: Flutter için oyun motoru.',
                          'Oyun sahnesi Flame, raflar ve tepsi Flutter.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'CLOUD RUN',
                        title: 'Uygulamayı internete koyar',
                        talkTitleFontSize: _toolTitleSize,
                        talkBulletFontSize: _toolLineSize,
                        accentColor: DeckColors.googleRed,
                        bullets: [
                          'Google Cloud servisi: sunucu kurmazsın, yönetmezsin.',
                          'Tek komutla yayınlarsın, sana bir https adresi verir.',
                          'Az önce oynadığınız adres orada çalışıyor.',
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
                  'Çalışıyor. Testler yeşil. Yine de 5 gerçek hata buldum.',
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
