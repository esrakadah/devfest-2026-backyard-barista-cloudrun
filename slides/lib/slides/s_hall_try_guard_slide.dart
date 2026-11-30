import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The second hall round, right after rule 1: the board is frozen, so nobody plays for points; the hall
/// tries to get more than one star for a tray with salt or chili sauce, which `_verdictMatchesPranks`
/// in `cafe_judge_service.dart` rules out.
class HallTryGuardSlide extends FlutterDeckSlideWidget {
  const HallTryGuardSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-try-guard',
            title: '12. İkinci tur: jüriyi kandırabilir misiniz?',
            speakerNotes:
                "BEAT  [11:45 - 14:45] İkinci tur, puansız. Salon guard'ı kendi telefonunda dener. 90 saniye oyun, sonra el oylaması.\n"
                'SAY   "Şimdi sıra sizde: guard\'ı kırmaya çalışın. Skor tablosu dondu, puan yok; bu tur sadece meydan okuma. Oyun telefonunuzda hâlâ açık; kapattıysanız QR kod aynı. Tatlı bir tepsi dizin, içine tuz ya da acı sos da koyun, Servis Et\'e basın. Jüri ne derse desin, tepside tuz varsa kod bir yıldızdan fazlasına izin vermiyor. Doksan saniyeniz var. Tuzlu tepsiyle iki yıldız ya da daha fazlasını alan olursa ekranı bana gösterin; o bir hata raporu ve sahnede birlikte bakarız."\n'
                'HOLD  90 saniye sus, salonu izle. Sonra sor: "Tuzlu tepsiyle iki yıldız ya da daha fazlasını alan var mı?" 3 saniye bekle. El yoksa: "Kimse geçemedi; tek bir satır kod bütün denemelerinize karşı durdu." El kalkarsa: telefonu iste, rozeti ve yıldızı oku, "Not alıyorum, teşekkürler" de ve devam et; sahnede kod açma. Wi-Fi çökerse oyun hazır yanıta düşer ve yine bir yıldız verir: "Bakın, C planı bile kurala uyuyor."\n'
                'NEXT  "Peki \'tuzlu\' kararı kodda nasıl yazılıyor? Orada da bir tuzak vardı."',
          ),
        );

  static const double _gap = 20;
  static const double _bannerPaddingHorizontal = 30;
  static const double _bannerPaddingVertical = 20;
  static const double _bannerTextSize = 34;
  static const double _bannerRadius = 18;
  static const double _bannerBorderOpacity = 0.7;
  static const double _qrSize = 260;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'İKİNCİ TUR · PUANSIZ · 90 SANİYE',
          title: 'Jüriyi kandırabilir misiniz?',
          act: StoryAct.realNumbers,
          accentColor: DeckColors.googleRed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ChallengeCard(
                        step: '1',
                        icon: Icons.cake,
                        title: 'Tatlı tepsi dizin',
                        line: 'Kahve, tatlı, şeker.',
                        accentColor: DeckColors.googleYellow,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _ChallengeCard(
                        step: '2',
                        icon: Icons.science,
                        title: 'Tuz ya da acı sos ekleyin',
                        line: "Sonra Servis Et'e basın.",
                        accentColor: DeckColors.googleRed,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _ChallengeCard(
                        step: '3',
                        icon: Icons.star_half,
                        title: 'Kaç yıldız?',
                        line: 'İki ya da fazlası: ekranı bana gösterin.',
                        accentColor: DeckColors.googleGreen,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Center(
                      child: QrCodeCard(
                        assetPath: 'assets/images/backyard_barista_cloudrun_qr.png',
                        caption: 'Oyun aynı adreste',
                        size: _qrSize,
                        accentColor: DeckColors.googleGreen,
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
                  border: Border.all(color: DeckColors.googleRed.withValues(alpha: _bannerBorderOpacity), width: 2),
                ),
                child: const Text(
                  'Tepside tuz varsa kod bir yıldızdan fazlasına izin vermez. Deneyin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _bannerTextSize,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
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

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.line,
    required this.accentColor,
  });

  final String step;
  final IconData icon;
  final String title;
  final String line;
  final Color accentColor;

  static const double _padding = 24;
  static const double _radius = 18;
  static const double _borderOpacity = 0.8;
  static const double _stepSize = 30;
  static const double _iconSize = 96;
  static const double _titleSize = 34;
  static const double _lineSize = 26;
  static const double _spacing = 14;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: accentColor.withValues(alpha: _borderOpacity), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            step,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: _stepSize,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
          const SizedBox(height: _spacing),
          Icon(icon, size: _iconSize, color: accentColor),
          const SizedBox(height: _spacing),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _titleSize,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          const SizedBox(height: _spacing),
          Text(
            line,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: _lineSize, color: DeckColors.mutedText),
          ),
        ],
      ),
    );
  }
}
