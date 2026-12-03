import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, first code slide: non-const OrderEvaluating lease vs Dart const canonicalization heap diagram.
class SealedOrderSlide extends FlutterDeckSlideWidget {
  const SealedOrderSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/sealed-order',
            title: '15. Kural 2, kod: Non-const OrderEvaluating',
            speakerNotes: 'SAY\n'
                '- Buradaki sinsi Dart tuzağı `const` kanonikleştirme: eğer `OrderEvaluating()` sınıfını `const` yapsaydınız, 1. ve 2. sipariş bellekte aynı tekil nesne olurdu ve geç kalan eski cevap `identical()` kontrolünü delip yeni müşteriye yazılırdı.\n'
                '- Bu yüzden `OrderIdle` sabit olabilir ama `OrderEvaluating()` bilerek `const` değildir: her Servis Et basışı benzersiz bir lease token üretir.\n'
                '- Dürüst not: `cafe_counter_screen.dart` hâlâ 2.830 satır ve 22 sınıf; dosyayı bölmeden önce state modelini bozulamaz hale getirdik.\n'
                'NEXT  "Ekran state\'i tamam. Peki arka planda skor PATCH\'leri yarışa girerse?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5 · DART CONST TUZAĞI',
          title: 'Non-const OrderEvaluating: sayaçsız async iptali',
          act: StoryAct.realNumbers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LessonCodeCard(
                      expandBody: false,
                      label: 'TİP · NON-CONST',
                      filePathLabel: 'order_state.dart',
                      accentColor: DeckColors.googleYellow,
                      lines: [
                        CodeLine('sealed class OrderState { const OrderState(); }'),
                        CodeLine('final class OrderIdle extends OrderState {'),
                        CodeLine('  const OrderIdle();'),
                        CodeLine('}'),
                        CodeLine('final class OrderEvaluating extends OrderState {'),
                        CodeLine.pointAt('  OrderEvaluating(); // const değil: yeni adres'),
                        CodeLine('}'),
                      ],
                    ),
                  ),
                  SizedBox(width: 18),
                  Expanded(
                    child: LessonCodeCard(
                      expandBody: false,
                      label: 'REFERANS KİLİDİ',
                      filePathLabel: 'cafe_counter_screen.dart',
                      accentColor: DeckColors.googleGreen,
                      lines: [
                        CodeLine('void _nextCustomer() {'),
                        CodeLine('  _order = const OrderIdle();'),
                        CodeLine('  _selectedTray.clear();'),
                        CodeLine('}'),
                        CodeLine.pointAt('if (!identical(_order, evalOrder)) return;'),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Expanded(child: HeapIdentityDiagram()),
              SizedBox(height: 14),
              ProofStrip(
                testName: 'order_state_test.dart',
                outcome: 'geç kalan cevap düşer (yeşil)',
              ),
            ],
          ),
        );
      },
    );
  }
}
