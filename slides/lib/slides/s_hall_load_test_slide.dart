import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, proof slide: conference Wi-Fi NAT trap (`$binary_remote_addr` vs shared instance bucket)
/// + live Konya Cloud Logging telemetry (`3,581` Gemini calls, `341/min` peak, `0` errors).
class HallLoadTestSlide extends FlutterDeckSlideWidget {
  const HallLoadTestSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/hall-load-test',
            title: '21. Kural 4, kanıt: salon Wi-Fi NAT ve Konya 3.581 çağrı',
            speakerNotes: 'SAY\n'
                r"- Altyapıdaki gerçek konferans sürprizi Wi-Fi NAT tuzağıydı: klasik örnekler `$binary_remote_addr` ile IP başına limit koyar, ama 850 kişilik salonda herkes tek NAT IP'sinin arkasından gelir."
                '\n'
                '- Nginx\'te bu yüzden `map "" \$gemini_bucket { default "all"; }` kullandık: her Cloud Run kopyası kendi sabit havuzundan saniyede 10 istek + 20 burst geçirir; üstüne 429 verirse istemci C planına düşer.\n'
                "- Gerçek kanıt Konya'dan: Cloud Logging üzerinde doğrulanmış 3.581 `/api/gemini/generate` çağrısı, 21 Kasım 11:54 UTC dakikasında 341 istek zirvesi ve sıfır HTTP hatası.\n"
                'NEXT  "Beşinci ve son sınır: token ekonomisi ve Flutter Web --wasm ölçümü."',
          ),
        );

  static const double _tileTitleSize = 32;
  static const double _tileLineSize = 27;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5 · NAT VE CANLI KANIT',
          title: 'Salon Wi-Fi NAT tuzağı ve Konya 3.581 çağrı kanıtı',
          act: StoryAct.underTheHood,
          subtitle: 'Konferans salonunda 850 telefon = dışarıda tek IP adresi',
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'NGINX NAT TEK KOVA LİMİTİ',
              filePathLabel: 'nginx/default.conf.template',
              accentColor: DeckColors.googleYellow,
              lines: [
                CodeLine.comment(r'# 850 cihaz tek NAT IP; $binary_remote_addr burada çöker'),
                CodeLine(r'map "" $gemini_bucket { default "all"; }'),
                CodeLine(r'limit_req_zone $gemini_bucket zone=gemini_all:1m rate=10r/s;'),
                CodeLine.pointAt('limit_req zone=gemini_all burst=20 nodelay; // aşarsa 429'),
                CodeLine('limit_req_status 429;'),
              ],
            ),
            right: DeckFeatureCard(
              badge: 'KONYA CLOUD LOGGING KANITI',
              title: '850 kişilik salonda gerçek trafik',
              talkTitleFontSize: _tileTitleSize,
              talkBulletFontSize: _tileLineSize,
              accentColor: DeckColors.googleGreen,
              bullets: [
                '3.581 canlı Gemini çağrısı · tamamı HTTP 200 (0 hata).',
                'Dakika zirvesi: 21 Kas 11:54Z, 341 istek/dk (~5,7 r/s/salonda).',
                '429 gelirse Circuit Breaker açılır, rozette "Yerel JSON Şeması" yazar.',
              ],
            ),
            proof: ProofStrip(
              testName: 'Cloud Logging (devfest-backyard-barista-2026) · 2026-11-21',
              outcome: '3.581 / 3.581 HTTP 200',
            ),
            advanced:
                'Cloud Run yatayda ölçeklendikçe her container kendi nginx kova limitini taşır; global kota için harici Redis veya API Gateway gerekir',
          ),
        );
      },
    );
  }
}
