import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, architecture slide: Cloud Run 127.0.0.1 sidecar using Workload Identity and constant-time key check.
class CloudrunSidecarSlide extends FlutterDeckSlideWidget {
  const CloudrunSidecarSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/cloudrun-sidecar',
            title: '18. Kural 3, mimari: Cloud Run sidecar',
            speakerNotes: 'SAY\n'
                "- Tarayıcıya silme izni vermediğimiz için tabloyu dondurma ve sıfırlama işi Cloud Run içindeki 127.0.0.1 sidecar'da çalışıyor.\n"
                "- Container içinde statik servis hesabı JSON dosyası yok: sidecar kısa ömürlü OAuth token'ını doğrudan GCP metadata sunucusundan Workload Identity ile alıyor.\n"
                "- Admin anahtarı Secret Manager'dan belleğe geliyor, `hmac.compare_digest` ile sabit zamanda doğrulanıyor.\n"
                'NEXT  "Güvenlik ve veri tutarlılığı tamam. Peki 850 telefon aynı anda hata alırsa ne olur?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 3 / 5 · CLOUD RUN SIDECAR',
          title: 'Tarayıcı silemez; reset işi 127.0.0.1 sidecar ile çalışır',
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'WORKLOAD IDENTITY + 2 SN CACHE',
              filePathLabel: 'nginx/admin_api.py · 127.0.0.1:8081',
              accentColor: DeckColors.googleBlue,
              lines: [
                CodeLine('METADATA_TOKEN_URL = ".../service-accounts/default/token"'),
                CodeLine.pointAt('request = Request(url, headers={"Metadata-Flavor": "Google"})'),
                CodeLine('STATE_CACHE_TTL_SECONDS = 2.0 // Firestore okuma koruması'),
                CodeLine.comment('# container içinde sıfır statik servis hesabı JSON anahtarı'),
              ],
            ),
            right: LessonCodeCard(
              label: 'SABİT ZAMANLI DOĞRULAMA',
              filePathLabel: 'nginx/admin_api.py + default.conf.template',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('limit_req_zone ... zone=admin_auth:1m rate=1r/s;'),
                CodeLine.pointAt('hmac.compare_digest(provided.encode(), expected.encode())'),
                CodeLine('DELETES_PER_COMMIT = 300 // toplu silme işlemi'),
                CodeLine('state = write_event_pause_state(event_id, is_paused=False)'),
              ],
            ),
            proof: ProofStrip(
              testName: 'hall_leaderboard_page_test.dart',
              outcome: 'LEADERBOARD_ADMIN_KEY imaja ve confige asla girmez',
            ),
            advanced:
                'tek container içinde nginx + Python sidecar: 25-leaderboard-admin.sh 127.0.0.1:8081 soketi açılana dek bekler, cold-start 502 önlenir',
          ),
        );
      },
    );
  }
}
