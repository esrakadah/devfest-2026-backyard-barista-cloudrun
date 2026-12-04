import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 9: how the game was built across four DevFest stages, bridged into the five production limits.
class HowItWasBuiltSlide extends FlutterDeckSlideWidget {
  const HowItWasBuiltSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/how-it-was-built',
            title: '9. 4 araç, 112 yeşil test',
            speakerNotes: 'SAY\n'
                '- [0:50] Dört araçla kurduk: AI Studio ilk prototipi çıkardı, Antigravity mimariyi ve testleri yazdı.\n'
                '- Flame ve Flutter sahneyi 60fps kurdu, Cloud Run tek container ile yayına aldı.\n'
                '- Repoda 105 Dart, 7 Python, toplam 112 test yeşil. [DURAKSA 2 sn]\n'
                '- Testler yeşil. Peki canlı salon aynı fikirde mi?\n'
                'NEXT  "Şimdi bu dört katmanda bizi durduran beş soruyu dedektif tahtasına açalım."',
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
          eyebrow: 'MİMARİ VE DURUM · KÖPRÜ',
          title: '4 araç, 112 yeşil test',
          act: StoryAct.realNumbers,
          accentColor: DeckColors.halftoneBlue,
          child: BuildPipelineFlow(
            stages: _stages,
            testLabel: '112 / 112 test yeşil',
            pivotLine: 'Testler yeşil. Canlı salon aynı fikirde mi?',
          ),
        );
      },
    );
  }
}
