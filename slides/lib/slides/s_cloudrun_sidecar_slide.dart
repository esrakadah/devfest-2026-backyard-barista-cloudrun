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
                "- Tarayıcıya silme izni vermediğimiz için tabloyu dondurma ve sıfırlama işi Cloud Run içindeki 127.0.0.1 sidecar'da çalışıyor.\n"
                "- Container içinde statik servis hesabı JSON dosyası yok: sidecar kısa ömürlü OAuth token'ını doğrudan GCP metadata sunucusundan Workload Identity ile alıyor; `25-leaderboard-admin.sh` soket açılana dek bekleyip 502'yi önlüyor.\n"
                "- Admin anahtarı Secret Manager'dan belleğe geliyor ve `hmac.compare_digest` ile sabit zamanda doğrulanıyor.\n"
                'NEXT  "Güvenlik ve veri tutarlılığı tamam. Peki 850 telefon aynı anda hata alırsa ne olur?"',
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
