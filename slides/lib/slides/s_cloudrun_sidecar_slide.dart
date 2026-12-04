import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, architecture slide: Cloud Run 127.0.0.1 loopback sidecar topology and Workload Identity.
class CloudrunSidecarSlide extends FlutterDeckSlideWidget {
  const CloudrunSidecarSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/cloudrun-sidecar',
            title: '18. Kural 3, mimari: Cloud Run sidecar',
            speakerNotes: 'SAY\n'
                "- [1:00] Az önce Slayt 8'de tek tıkla tabloyu dondurdum. Tarayıcıya silme kapalıysa o tuş nasıl çalıştı?\n"
                '- Kasa sıfırlama düğmesi müşteri salonunda değildir. Tezgah altındaki kilitli çekmecededir ve anahtar duvarda asılı değildir.\n'
                "- İş, Cloud Run konteynerinin içindeki `127.0.0.1:8081` adresli `admin_api.py` sidecar'da çalışır.\n"
                '- İmajda sıfır statik JSON anahtarı var. Kısa ömürlü token doğrudan Workload Identity metadata sunucusundan alınır.\n'
                "- Admin anahtarı Secret Manager'dan belleğe gelir, `hmac.compare_digest` ile doğrulanır. `25-leaderboard-admin.sh` soketi bekleyip soğuk başlangıç 502'sini önler.\n"
                "- Pazartesi kuralı: Tarayıcıya delete verme; admin işini statik anahtarsız 127.0.0.1 sidecar'a taşı.\n"
                'NEXT  "Kötü niyetliyi 403 ile durdurduk. Ya kimse hile yapmıyorken, bu salondaki herkes aynı anda Servis Et\'e bastığı için bulut 429 dönerse?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 3 / 5 · CLOUD RUN SIDECAR',
          title: "Tarayıcı silemez: sıfırlama 127.0.0.1 sidecar'da",
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: CloudRunSidecarTopology()),
              SizedBox(height: 16),
              ProofStrip(
                testName: 'nginx/admin_api.py + 25-leaderboard-admin.sh',
                outcome: 'admin key imaja girmez · 0 statik JSON',
              ),
            ],
          ),
        );
      },
    );
  }
}
