import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 8: how the game was built, bridged into the five production limits.
class HowItWasBuiltSlide extends FlutterDeckSlideWidget {
  const HowItWasBuiltSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/how-it-was-built',
            title: '8. Oyun nasıl kuruldu?',
            speakerNotes: 'SAY\n'
                '- [0:50] Peki az önce oynadığınız bu oyunu nasıl kurduk? Soldan sağa dört parça var.\n'
                '- AI Studio ile ilk fikri ve oyun görsellerini çıkardık. Ardından Antigravity ile kodu modüllere bölüp testlerini yazdık.\n'
                '- Arayüzde Flutter ve oyun motoru Flame ile 60fps sahneyi kurduk. Cloud Run ise hepsini tek paket (container) olarak yayına aldı.\n'
                '- Yayına çıkarken repodaki 112 testin tamamı yeşildi. Ama şunu hep unutuyoruz: testlerin yeşil olması, yüzlerce kişi aynı anda bağlanınca hiçbir şeyin kırılmayacağı anlamına gelmiyor. [DURAKSA 2 sn]\n'
                'NEXT  "Şimdi geliştirme ortamında her şey yeşilken, canlı salonda karşımıza çıkan o beş gerçek sınıra bakalım."',
          ),
        );

  static const List<PipelineStageData> _stages = [
    PipelineStageData(
      step: 1,
      tool: 'AI STUDIO',
      artifact: 'İlk prototip',
      metric: 'Akış + 12 görsel',
      icon: Icons.auto_awesome_rounded,
      color: DeckColors.googleBlue,
    ),
    PipelineStageData(
      step: 2,
      tool: 'ANTIGRAVITY',
      artifact: 'Çok dosyalı yapı',
      metric: '105 Dart + 7 Python',
      icon: Icons.account_tree_rounded,
      color: DeckColors.googleYellow,
    ),
    PipelineStageData(
      step: 3,
      tool: 'FLAME + FLUTTER',
      artifact: '60fps sahne + HUD',
      metric: 'Masaüstü + mobil web',
      icon: Icons.layers_rounded,
      color: DeckColors.googleGreen,
    ),
    PipelineStageData(
      step: 4,
      tool: 'CLOUD RUN',
      artifact: 'Tek container',
      metric: '850 kişi · 0 müdahale',
      icon: Icons.cloud_done_rounded,
      color: DeckColors.googleRed,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'ARKA PLAN',
          title: 'Oyun nasıl kuruldu?',
          act: StoryAct.realNumbers,
          accentColor: DeckColors.halftoneBlue,
          child: BuildPipelineFlow(
            stages: _stages,
            testLabel: '112 / 112 test yeşil',
            pivotLine: 'Testler yeşil. Peki canlı salon aynı fikirde mi?',
          ),
        );
      },
    );
  }
}
