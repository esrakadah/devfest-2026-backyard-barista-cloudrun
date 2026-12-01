import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, rule slide: the model proposes, code decides.
class GuardRuleSlide extends FlutterDeckSlideWidget {
  const GuardRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-rule',
            title: '11. Kural 1: model önerir, kararı kod verir',
            speakerNotes: 'SAY\n'
                '- Kim tuz attı? Kaç yıldız aldınız? Bir. Peki o bir yıldızı kim verdi?\n'
                "- Öneri Gemini'den geldi ama son sözü kod söyledi: ilk sürümde model tuzu kaçırırsa tuzlu tepsiye beş yıldız verebiliyordu.\n"
                '- Tepside tuz olduğunu kod zaten biliyor; çıktıyı ekrana basmadan önce kontrol eden guard kuralını ekledik.\n'
                'NEXT  "Kodda fark tek bir satır."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5',
          title: 'Model önerir, kararı kod verir',
          act: StoryAct.realNumbers,
          child: LessonPictureBody(
            word: 'Guard',
            definition: 'Koruyucu: modelin cevabı ekrana çıkmadan önce onu kontrol eden kod.',
            picture: GuardFlowDiagram(),
            advanced: 'kontrol önce yalnızca tasteVerdict alanına bakıyordu; '
                '"tuzlu" deyip 5 yıldız veren cevap geçiyordu',
          ),
        );
      },
    );
  }
}
