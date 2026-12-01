import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, second code slide: an empty reply used to parse as 5 stars.
class EmptyReplySlide extends FlutterDeckSlideWidget {
  const EmptyReplySlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/empty-reply',
            title: '15. Kural 2, kod: boş cevap başarı değildir',
            speakerNotes: 'SAY\n'
                '- Modele boş bir JSON `{}` döndürttüm; oyun 5 yıldız, Tatlı Mükemmellik ve tam puan verdi.\n'
                '- Sebep solda: eksik alanlar `maxCafeRatingStars` ve `sweet_perfection` varsayılanıyla sessizce başarıya tamamlanıyordu.\n'
                '- Sağda parser eksik veya yanlış tipteki cevabı `null` dönüp sıradaki jüriye düşürüyor: boş cevap başarı değildir.\n'
                'NEXT  "Buraya kadar modelin cevabıydı. Şimdi model doğru olsa bile uygulamanın kendi içinde nasıl bozulduğuna bakalım."',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5 · KOD',
          title: 'Boş cevap, başarı değildir',
          act: StoryAct.realNumbers,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'ÖNCE · BOŞLUK BAŞARIYLA DOLUYORDU',
              filePathLabel: 'cafe_review.dart · sadeleştirildi',
              accentColor: DeckColors.googleRed,
              lines: [
                CodeLine('final parsedStars = rawStars is num'),
                CodeLine('    ? rawStars.toInt()'),
                CodeLine.pointAt('    : maxCafeRatingStars;'),
                CodeLine.comment('// yıldız yoksa: 5 yıldız'),
                CodeLine(''),
                CodeLine("tasteVerdict: json['tasteVerdict']"),
                CodeLine("    ?? 'sweet_perfection',"),
              ],
            ),
            right: LessonCodeCard(
              label: 'SONRA · EKSİK CEVAP, CEVAP DEĞİL',
              filePathLabel: 'cafe_review.dart · sadeleştirildi',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('if (tasteVerdict == null ||'),
                CodeLine('    ratingStars is! int ||'),
                CodeLine('    headline is! String || ...) {'),
                CodeLine.pointAt('  return null;'),
                CodeLine('}'),
                CodeLine.comment('// null: sıradaki jüriye düş'),
              ],
            ),
            proof: ProofStrip(
              testName: 'a Gemini reply with no fields does not score a sweet tray',
              outcome: 'kırmızıydı, artık yeşil',
            ),
            advanced: 'Google dokümanı: "always validate values in your application." '
                '(aistudio.google.com/docs/structured-output)',
          ),
        );
      },
    );
  }
}
