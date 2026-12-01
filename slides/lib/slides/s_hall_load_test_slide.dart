import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, proof slide: the hall was the load test, and the judge badge says who answered.
class HallLoadTestSlide extends FlutterDeckSlideWidget {
  const HallLoadTestSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-load-test',
            title: '21. Kural 4, kanıt: yük testini salon yaptı',
            speakerNotes: 'SAY\n'
                '- İkinci görev: rozetinde "Canlı Gemini" yazanlar? "Yerel JSON Şeması" yazanlar?\n'
                "- Gerçek kanıt Konya'dan: 850 kişilik salonda 3.581 canlı çağrı, dakikada 341 istek zirvesi ve sıfır kesinti.\n"
                '- Proxy saniyede 10 istek + burst 20 ile koruyor; üstüne HTTP 429 dönerse uygulama C planına düşüyor ve rozette yazıyor.\n'
                'NEXT  "Son kural para ve güvenlikle ilgili."',
          ),
        );

  static const double _tileTitleSize = 36;
  static const double _tileLineSize = 30;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5 · KANIT',
          title: 'Az önce yük testini siz yaptınız',
          act: StoryAct.underTheHood,
          subtitle: 'HTTP 429: sunucunun "çok fazla istek geldi, yavaşla" demesi',
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'KİM CEVAPLADI? · ÖNCE VE SONRA',
              filePathLabel: 'cafe_review.dart',
              lines: [
                CodeLine.comment('// eskiden: evet ya da hayır'),
                CodeLine('final bool isFromLiveGemini;'),
                CodeLine(''),
                CodeLine.comment('// üçüncü jüri gelince: üç isim'),
                CodeLine.pointAt('enum JudgeSource {'),
                CodeLine('  liveGemini,'),
                CodeLine('  localGemma,'),
                CodeLine('  offlineBundle,'),
                CodeLine('}'),
              ],
            ),
            right: DeckFeatureCard(
              badge: 'GERÇEK ÖLÇÜM VE ROZETİNİZ',
              title: 'Konya kanıtı ve bugünkü rozet',
              talkTitleFontSize: _tileTitleSize,
              talkBulletFontSize: _tileLineSize,
              accentColor: DeckColors.googleGreen,
              bullets: [
                'Konya (21 Kas): 3.581 canlı çağrı, 341/dk zirve, 0 hata.',
                '"Canlı Gemini 3.5 Flash-Lite": bulut yanıtı.',
                '"Yerel JSON Şeması":\n429 veya timeout sonrası C planı.',
              ],
              footerText:
                  'nginx limit_req 10 r/s + burst 20 · sunucu kopyası başına tek kova: harcamayı sınırlar, kötüye kullanımı değil',
            ),
            proof: ProofStrip(
              testName: 'Proxy errors such as a 429 rate limit fall back to the offline roast',
              outcome: 'yeşil',
            ),
          ),
        );
      },
    );
  }
}
