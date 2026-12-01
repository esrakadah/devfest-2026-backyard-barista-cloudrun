import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, rule slide: when the model is silent the game is not. Limits are shown as limits and
/// measurements carry their date.
class FallbackRuleSlide extends FlutterDeckSlideWidget {
  const FallbackRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/fallback-rule',
            title: '19. Kural 4: model susarsa oyun susmaz',
            speakerNotes: 'SAY\n'
                '- Dördüncü kural: model susarsa oyun susmaz. Üç katmanlı timeout zincirimiz var.\n'
                '- A planı Canlı Gemini (8 sn sınır, 12 tepside 1,0-1,8 sn ölçüm); B planı laptoptaki Gemma 4 (15 sn sınır, 5,0-8,4 sn ölçüm); C planı paketteki hazır JSON yanıtlar (en geç 250 ms).\n'
                '- Alttaki ileri seviye notu: katmanların null dönmesi 429, timeout ve bozuk JSON farkını gizler; tam prod yolunda burası sealed class JudgeResult olmalı.\n'
                'NEXT  "B planını şimdi bulut kapalıyken canlı görelim."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5',
          title: 'Model susarsa oyun susmaz',
          act: StoryAct.underTheHood,
          child: LessonPictureBody(
            word: 'Timeout',
            definition: 'Zaman aşımı: "en fazla şu kadar beklerim" sınırı. Süre dolunca sıradaki plana geçilir.',
            picture: FallbackTimelineDiagram(),
            advanced: 'her katman CafeReview? döndürüyor: null; 429, zaman aşımı ve bozuk JSON birbirinden ayrılmıyor, '
                'neden düştüğü kayboluyor',
          ),
        );
      },
    );
  }
}
