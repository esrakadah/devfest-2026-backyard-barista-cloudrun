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
            title: '17. Kural 3, mimari: Cloud Run sidecar',
            speakerNotes: 'SAY\n'
                '- [1:00] Az önce sorduğumuz soruya gelelim: tarayıcıya silme kapalıysa sahne öncesi tabloyu nasıl sıfırladım?\n'
                '- Kasa sıfırlama düğmesini müşteri salonuna koymazsınız, tezgahın altındaki kilitli çekmecede tutarsınız.\n'
                "- Sıfırlama işini `127.0.0.1:8081` üzerinde çalışan `admin_api.py` sidecar'a taşıdık. Sidecar şu demek: ana web sunucusunun hemen yanında aynı container içinde çalışan, ama dış internetten doğrudan erişilemeyen küçük yardımcı servis.\n"
                '- Ayrıca imajın içine hiç statik şifre veya JSON anahtarı koymadık. Kısa ömürlü erişim yetkisi Workload Identity ile alınıyor, yani bulut altyapısı bu konteynera o an geçici bir kimlik veriyor.\n'
                '- Yönetici anahtarı ise Secret Manager üzerinden doğrudan belleğe geliyor.\n'
                'NEXT  "Kötü niyetliyi 403 ile durdurduk. Peki ya kimse hile yapmıyorken, bu salondaki herkes aynı anda Servis Et\'e bastığı için bulut 429 dönerse?"',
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
