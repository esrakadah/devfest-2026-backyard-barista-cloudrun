import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 1, code slide: the call site before and after the guard.
class GuardBeforeAfterSlide extends FlutterDeckSlideWidget {
  const GuardBeforeAfterSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/guard-before-after',
            title: '12. Kural 1, kod: önce ve sonra',
            speakerNotes: 'SAY\n'
                '- Solda model null dönmediği sürece ekrana basılıyordu; sağda _verdictMatchesPranks kontrolü uymazsa cevabı çöpe atıyor.\n'
                '- İkinci bug ise guard\'ın içindeydi: ilk hali sadece tasteVerdict etiketine bakıyordu, yani model "tuzlu" deyip 5 yıldız verse geçiyordu; artık yıldızı da kod zorluyor.\n'
                '- Özet: modelin cevabı bir öneridir, nihai karar değil.\n'
                'NEXT  "Peki bu karar metinleri kodda nasıl tutuluyordu?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 1 / 5 · KOD',
          title: 'Önce: cevap geldiyse göster. Sonra: uyuşuyorsa göster',
          act: StoryAct.realNumbers,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'ÖNCE',
              filePathLabel: 'cafe_judge_service.dart · sadeleştirildi',
              accentColor: DeckColors.googleRed,
              lines: [
                CodeLine('final liveReview ='),
                CodeLine('    await _tryCallGemini(...);'),
                CodeLine(''),
                CodeLine.pointAt('if (liveReview != null) {'),
                CodeLine('  return liveReview;'),
                CodeLine('}'),
                CodeLine.comment('// model ne derse ekranda o'),
              ],
            ),
            right: LessonCodeCard(
              label: 'SONRA',
              filePathLabel: 'cafe_judge_service.dart · sadeleştirildi',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('if (liveReview != null &&'),
                CodeLine.pointAt('    _verdictMatchesPranks(liveReview,'),
                CodeLine('        containsSaltPrank: ...,'),
                CodeLine('        containsChiliPrank: ...)) {'),
                CodeLine('  return liveReview;'),
                CodeLine('}'),
                CodeLine.comment('// uymuyorsa: sıradaki jüri, sonra hazır yanıt'),
              ],
            ),
            proof: ProofStrip(
              testName: 'a Gemini verdict that misses the salt prank falls back to the offline roast',
              outcome: 'kontrolü sil: kırmızı',
            ),
            advanced:
                "ilk guard yalnızca tasteVerdict'e bakıyordu; 'tuzlu' deyip 5 yıldız veren cevap geçiyordu: artık yıldızı da kod zorluyor",
          ),
        );
      },
    );
  }
}
