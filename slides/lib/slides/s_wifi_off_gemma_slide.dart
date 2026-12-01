import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Live B-plan demo: `OFFLINE_MODE=true` + `LOCAL_JUDGE_URL` routes directly to local Gemma 4 on the
/// presenter laptop without dropping Wi-Fi (keeping the Firestore podium connected).
class WifiOffGemmaSlide extends FlutterDeckSlideWidget {
  const WifiOffGemmaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/wifi-off-gemma',
            title: '20. Kural 4, canlı: bulut kapalı, jüri bu laptopta',
            speakerNotes: 'SAY\n'
                '- B planı canlı: OFFLINE_MODE=true sekmesine geçiyoruz; bulut çağrısı koddan kapalı ama Wi-Fi açık kalıyor, böylece podyum bağlantısı kopmuyor.\n'
                '- Tuzlu İzmir Bomba gönderiyorum: 5-8 saniye içinde bu laptoptaki gemma4:12b-it-qat yanıt veriyor.\n'
                '- Rozette "Yerel Gemma 4 (çevrimdışı)" yazıyor ve yıldız hâlâ 1: çünkü guard modele değil koda bağlı.\n'
                'NEXT  "C planını ise belki az önce siz test ettiniz."',
          ),
        );

  static const double _gap = 20;
  static const double _stepTitleSize = 34;
  static const double _stepLineSize = 30;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 · B PLANI CANLI',
          title: 'Bulut kapalı: jüri bu laptopta',
          act: StoryAct.underTheHood,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DeckFeatureCard(
                  badge: 'ADIM 1',
                  title: 'OFFLINE_MODE=true sekmesi',
                  talkTitleFontSize: _stepTitleSize,
                  talkBulletFontSize: _stepLineSize,
                  accentColor: DeckColors.googleRed,
                  bullets: ['Gemini çağrısı kodda kapalı.', 'Wi-Fi açık kalır, podyum kopmaz.'],
                ),
              ),
              SizedBox(width: _gap),
              Expanded(
                child: DeckFeatureCard(
                  badge: 'ADIM 2',
                  title: isIzmirDeck ? 'Tuzlu İzmir Bomba servis et' : 'Tuzlu tepsiyi servis et',
                  talkTitleFontSize: _stepTitleSize,
                  talkBulletFontSize: _stepLineSize,
                  accentColor: DeckColors.googleYellow,
                  bullets: ['Kararı laptoptaki Gemma 4 verir.', 'Sınır 15 saniye.'],
                  footerText: 'ölçüm: 5,0 ile 8,4 sn arası · 12 tepsi (gemma4:12b-it-qat)',
                ),
              ),
              SizedBox(width: _gap),
              Expanded(
                child: DeckFeatureCard(
                  badge: 'ADIM 3',
                  title: 'Rozeti oku',
                  talkTitleFontSize: _stepTitleSize,
                  talkBulletFontSize: _stepLineSize,
                  accentColor: DeckColors.googleGreen,
                  bullets: ['"Yerel Gemma 4 (çevrimdışı)"\nB planı.', '"Yerel JSON Şeması"\nC planı.'],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
