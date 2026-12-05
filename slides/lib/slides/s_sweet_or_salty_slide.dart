import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// The cold open: an audience poll on two near-identical jars, which is the whole game in one picture.
class SweetOrSaltySlide extends FlutterDeckSlideWidget {
  const SweetOrSaltySlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/sweet-or-salty',
            title: isTurkishDeck ? '5. Oyunun sürprizi: hangisi şeker?' : '2. Cold Open: Hangisi şeker?',
            speakerNotes: isTurkishDeck
                ? 'SAY\n'
                    '- [1:00] İşte az önce gördüğünüz tezgahta küçük bir sürpriz var: raftaki iki kavanoz neredeyse aynı, arayüz de uyarmıyor.\n'
                    '- Hızlı el oylaması: A şeker diyenler? B diyenler?\n'
                    '- Doğru cevap A şeker, B tuz. ${isIzmirDeck ? "İzmir Bomba" : "Baklava"} siparişine gizlice tuz atarsanız bunu kim yakalayacak: yapay zeka mı, yoksa kod mu?\n'
                    '- [ALT-TAB] Şimdi canlı sekmede iki hızlı örnek: bir tatlı, bir tuzlu ${isIzmirDeck ? "İzmir Bomba" : "baklava"}. (~1:15 max) [ALT-TAB ile dön]\n'
                    'NEXT  "İki tepsiyi gördünüz. Şimdi sıra sizde, ilk göreviniz tam da bu tuzu atmak! QR geliyor."'
                : 'BEAT  [02:00 - 03:30] Soğuk açılış ve salon oylaması. Oyunun tüm fikrini tek bir resimle ver; henüz hiçbir teknoloji adı söyleme.\n'
                    'SAY   "Başlamadan önce küçük bir oylama. Ekrandaki iki kavanozdan biri şeker, biri tuz. A şeker diyenler el kaldırsın. Şimdi B diyenler. Eller nasıl dağıldı, bakalım. Doğru cevap: A şeker, B tuz. İşte bugünkü oyunun bütün fikri bu: iki kavanoz neredeyse aynı ve arayüz hiçbir uyarı vermiyor. Peki tatlıya tuz atıldığını kim fark edecek? Gemini. Sipariş servis edildiği anda yapılandırılmış bir JSON kararı dönüyor: ya beş yıldız ya da şehre özel, bir yıldızlı iğneli bir yorum. Bu oturumun sonunda sizin kafenizin jürisi de bunu her seferinde bilecek."\n'
                    'HOLD  Her oylamadan sonra elleri saymak için 3 saniye bekle. Cevabı söylerken sağdaki iki müşteri yüzünü işaret et (yanlış kavanoz 1 yıldız, doğru kavanoz 5 yıldız).\n'
                    'NEXT  "Bu oyunu bugün bu salondaki herkes kuracak. Kurallarımız ve ödüllerimiz şöyle."',
          ),
        );

  static const double _gap = 28;
  static const double _jarSize = 440;
  static const double _faceSize = 150;

  /// Keeps the closing line above the towers of the konya skyline band.
  static const double _konyaSkylineClearance = 132;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: isTurkishDeck ? 'OYUNUN SÜRPRİZİ · SALON OYLAMASI' : 'AUDIENCE POLL · HANDS UP',
          title: isTurkishDeck ? 'Hangisi şeker?' : 'Hangisi şeker? Which jar is the sugar?',
          act: isTurkishDeck ? StoryAct.tools : StoryAct.hook,
          subtitle: isTurkishDeck
              ? 'Tepsideki tuzak: biri tuz, arayüz uyarmıyor.'
              : 'One of them is salt. The screen will not warn you. Gemini will.',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DeckReveal(
                  delay: Duration(milliseconds: 100),
                  initialScale: 0.95,
                  offset: Offset(0, 24),
                  child: _PollJar(letter: 'A', assetFileName: 'sugar_jar.png', size: _jarSize),
                ),
              ),
              SizedBox(width: _gap),
              Center(
                child: DeckReveal(
                  delay: Duration(milliseconds: 200),
                  initialScale: 0.95,
                  offset: Offset(0, 24),
                  child: DeckPlayfulWiggle(
                    child: _PollJar(
                      letter: 'B',
                      assetFileName: 'salt_shaker.png',
                      size: _jarSize,
                      tightenFraming: true,
                    ),
                  ),
                ),
              ),
              SizedBox(width: _gap * 1.5),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DeckReveal(
                      delay: Duration(milliseconds: 280),
                      offset: Offset(20, 0),
                      child: _Outcome(
                        assetFileName: 'customer_salty_disgusted.png',
                        size: _faceSize,
                        stars: 1,
                        headline: isTurkishDeck
                            ? (isIzmirDeck ? "İzmir Bomba'ya tuz" : 'Baklavaya tuz')
                            : 'Salt in the baklava',
                        verdict: isTurkishDeck ? null : 'tasteVerdict: "salty_sabotage"',
                        color: DeckColors.googleRed,
                      ),
                    ),
                    SizedBox(height: _gap),
                    DeckReveal(
                      delay: Duration(milliseconds: 380),
                      offset: Offset(20, 0),
                      child: _Outcome(
                        assetFileName: 'customer_happy.png',
                        size: _faceSize,
                        stars: 5,
                        headline: isTurkishDeck ? 'Şeker, siparişteki gibi' : 'Sugar, as ordered',
                        verdict: isTurkishDeck ? null : 'tasteVerdict: "sweet_perfection"',
                        color: DeckColors.googleGreen,
                      ),
                    ),
                    SizedBox(height: _gap),
                    DeckReveal(
                      delay: Duration(milliseconds: 480),
                      child: DeckCard(
                        padding: EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                        backgroundColor: DeckColors.surfaceElevated,
                        borderColor: DeckColors.googleYellow,
                        child: Text(
                          isTurkishDeck ? 'Tuzu kim yakalar?' : 'One tray. One JSON verdict.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: DeckFonts.sans,
                            fontSize: DeckTypeScale.title,
                            fontWeight: FontWeight.w700,
                            color: DeckColors.onGroundAccent,
                          ),
                        ),
                      ),
                    ),
                    if (isKonyaTheme) SizedBox(height: _konyaSkylineClearance),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PollJar extends StatelessWidget {
  const _PollJar({
    required this.letter,
    required this.assetFileName,
    required this.size,
    this.tightenFraming = false,
  });

  static const double _letterBadgeSize = 84;

  final String letter;
  final String assetFileName;
  final double size;
  final bool tightenFraming;

  @override
  Widget build(BuildContext context) {
    final scale = tightenFraming && isTurkishDeck ? 1.24 : 1.0;
    final alignment = tightenFraming ? const Alignment(0, -0.35) : Alignment.center;
    return DeckCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: DeckColors.surfaceElevated,
      borderColor: DeckColors.outlineLight,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: size,
              height: size * 1.2,
              child: Transform.scale(
                scale: scale,
                alignment: alignment,
                child: Image.asset('assets/cafe/$assetFileName', fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 16,
            child: Container(
              width: _letterBadgeSize,
              height: _letterBadgeSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: DeckColors.navy, shape: BoxShape.circle),
              child: Text(
                letter,
                style: const TextStyle(
                  fontFamily: DeckFonts.sans,
                  fontSize: DeckTypeScale.header,
                  fontWeight: FontWeight.w700,
                  color: DeckColors.googleYellow,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.assetFileName,
    required this.size,
    required this.stars,
    required this.headline,
    required this.verdict,
    required this.color,
  });

  static const int _maxStars = 5;

  final String assetFileName;
  final double size;
  final int stars;
  final String headline;
  final String? verdict;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DeckCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: DeckColors.surfaceElevated,
      borderColor: color.withValues(alpha: 0.6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: size,
              height: size,
              child: Transform.scale(
                scale: isTurkishDeck ? 1.22 : 1.0,
                alignment: const Alignment(0, -0.25),
                child: Image.asset('assets/cafe/$assetFileName', fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var index = 0; index < _maxStars; index++)
                      Icon(
                        index < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: index < stars ? DeckColors.googleYellow : DeckColors.outlineLight,
                        size: 40,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  headline,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: DeckTypeScale.subtitle,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
                  ),
                ),
                if (verdict != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    verdict!,
                    style: TextStyle(fontFamily: DeckFonts.mono, fontSize: DeckTypeScale.code, color: color),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
