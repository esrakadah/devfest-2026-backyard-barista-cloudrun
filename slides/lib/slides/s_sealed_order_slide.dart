import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 3, the fix: one sealed type and a reset that is a single assignment.
class SealedOrderSlide extends FlutterDeckSlideWidget {
  const SealedOrderSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/sealed-order',
            title: '18. Kural 3, çözüm: sealed OrderState',
            speakerNotes: 'SAY\n'
                '- Üç değişkeni tek `OrderState` altında topladık; kart verisi yalnızca `OrderServed` içinde yaşar, sıfırlama tek satır `_order = const OrderIdle()`.\n'
                '- Kritik detay: `OrderEvaluating` bilerek `const` değil; böylece `identical(_order, evaluatingOrder)` referans kontrolü geç kalan her eski cevabı çöpe atıyor.\n'
                '- Dürüst not: `cafe_counter_screen.dart` hâlâ 2.830 satır ve 22 sınıf; dosyayı değil state modelini düzelttik.\n'
                'NEXT  "Buraya kadar cevap hep geldi. Ya model hiç cevap vermezse?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 3 / 5 · ÇÖZÜM',
          title: 'Tek tip, tek atama',
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'TİP · ÜÇ HAL, DÖRDÜNCÜSÜ YOK',
              filePathLabel: 'order_state.dart · sadeleştirildi',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('sealed class OrderState {}'),
                CodeLine(''),
                CodeLine('final class OrderIdle'),
                CodeLine('    extends OrderState {}'),
                CodeLine('final class OrderEvaluating'),
                CodeLine('    extends OrderState {}'),
                CodeLine('final class OrderServed'),
                CodeLine('    extends OrderState {'),
                CodeLine('  final CafeReview review;'),
                CodeLine('}'),
              ],
            ),
            right: LessonCodeCard(
              label: 'SIFIRLAMA · TEK SATIR',
              filePathLabel: 'cafe_counter_screen.dart · sadeleştirildi',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('void _advanceToNextCustomer() {'),
                CodeLine.pointAt('  _order = const OrderIdle();'),
                CodeLine('  _selectedTray.clear();'),
                CodeLine('}'),
                CodeLine(''),
                CodeLine.comment('// geç gelen cevap: hâlâ aynı sipariş mi?'),
                CodeLine('if (!identical(_order, evaluatingOrder)) {'),
                CodeLine('  return;'),
                CodeLine('}'),
              ],
            ),
            proof: ProofStrip(
              testName: 'a verdict that arrives after Next Customer is dropped',
              outcome: 'kırmızıydı, artık yeşil',
            ),
            advanced: 'açık kalan: cafe_counter_screen.dart hâlâ 2.830 satır ve 22 sınıf; düzelen dosya değil, durum',
          ),
        );
      },
    );
  }
}
