import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, rule slide: a closed list instead of free text.
class TypedOutputRuleSlide extends FlutterDeckSlideWidget {
  const TypedOutputRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/typed-output-rule',
            title: '13. Kural 2: serbest metin yerine kapalı liste',
            speakerNotes: 'SAY\n'
                '- İkinci kural: serbest String yerine kapalı enum. Eski kodda üç karar metni 21 ayrı yerde elle yazılıydı; tek harf hatası sessizce geçiyordu.\n'
                "- Üstelik Gemini'ye giden şemada bu enum listesi hiç yoktu; structured output sadece JSON biçimini garanti eder, değeri enum ile siz kilitlersiniz.\n"
                'NEXT  "Kodda iki şemayı tek kaynağa nasıl indirdik?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5',
          title: 'Serbest metin yerine kapalı liste',
          act: StoryAct.realNumbers,
          child: LessonPictureBody(
            word: 'Enum',
            definition: 'İzin verilen değerlerin kapalı listesi. Listede olmayan değer kabul edilmez.',
            picture: ClosedListDiagram(),
            advanced: 'Structured output: modele JSON şeması verip cevabı o kalıpta isteriz. '
                'Şema biçimi garanti eder, değerin doğru olduğunu değil',
          ),
        );
      },
    );
  }
}
