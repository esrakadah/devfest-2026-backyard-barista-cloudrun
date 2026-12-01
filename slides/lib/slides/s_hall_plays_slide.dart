import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The hall plays the live game right after the poll, with three things to try. Each one is picked
/// up again by a lesson later in the talk.
class HallPlaysSlide extends FlutterDeckSlideWidget {
  const HallPlaysSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-plays',
            title: '7. Salon oynuyor: QR ve üç görev',
            speakerNotes: 'SAY\n'
                '- Sıra sizde: telefonun sesini kısın, QR kodu okutun ve bir kullanıcı adı yazın; iki buçuk dakikanız var.\n'
                '- Puanınız tabloya düşecek: birinciye Dash, ikinciye Google Cloud gözlük, üçüncüye sticker seti.\n'
                "- Üç görev: (1) tatlı siparişe gizlice tuz atın, (2) kartın altındaki jüri rozetini okuyun, (3) hızlıysanız Servis Et'in hemen ardından Sıradaki Müşteri'ye basın.\n"
                'NEXT  "Bakalım kim önde."',
          ),
        );

  static const double _gap = 22;
  static const double _qrSize = 500;
  static const double _taskTitleSize = 36;
  static const double _taskLineSize = 28;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'CANLI OYUN · TELEFONUNUZLA KATILIN',
          title: 'Sıra sizde: QR kodu okutun',
          act: StoryAct.tools,
          accentColor: DeckColors.googleGreen,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'GÖREV 1',
                        title: 'Tatlı siparişe gizlice tuz atın',
                        talkTitleFontSize: _taskTitleSize,
                        talkBulletFontSize: _taskLineSize,
                        accentColor: DeckColors.googleYellow,
                        bullets: [
                          if (isIzmirDeck)
                            'Kahve + İzmir Bomba + tuzluk, sonra Servis Et.'
                          else
                            'Kahve + tatlı + tuzluk, sonra Servis Et.',
                        ],
                      ),
                    ),
                    SizedBox(height: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'GÖREV 2',
                        title: 'Kartın altındaki jüri rozetini okuyun',
                        talkTitleFontSize: _taskTitleSize,
                        talkBulletFontSize: _taskLineSize,
                        bullets: ['"Jüri:" yazısından sonra ne geliyor? Aklınızda tutun.'],
                      ),
                    ),
                    SizedBox(height: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'GÖREV 3',
                        title: 'Hızlıysanız: Servis Et, hemen ardından Sıradaki Müşteri',
                        talkTitleFontSize: _taskTitleSize,
                        talkBulletFontSize: _taskLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: ['Jüri düşünürken yetişebildiniz mi?'],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: _gap),
              Center(
                child: QrCodeCard(
                  assetPath: isIzmirDeck
                      ? 'assets/images/backyard_barista_cloudrun_qr.png'
                      : 'assets/images/backyard_barista_konya_qr.png',
                  caption: isIzmirDeck ? 'Canlı kafeyi oyna' : 'Konya kafesini oyna',
                  size: _qrSize,
                  accentColor: DeckColors.googleGreen,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
