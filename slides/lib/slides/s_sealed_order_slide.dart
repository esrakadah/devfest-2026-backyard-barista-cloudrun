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
                '- [1:25] Cafe fişi gibi düşünün. İki masaya da "Sipariş #42" fişi verirseniz ne olur?\n'
                '- 1. masanın geciken soğuk kahvesi gelir, 2. masanın önüne konur.\n'
                "- Dart'ta sinsi bir tuzak var. [DURAKSA 2 sn] Linter'a uyup `OrderEvaluating()` sınıfını `const` yaparsanız ne olur?\n"
                '- `const` canonicalization yüzünden 1. ve 2. sipariş bellekte aynı heap adresini paylaşır.\n'
                '- Geciken eski Future döndüğünde `identical()` kilidini delip yeni müşteriye yazılır.\n'
                '- Bu yüzden `OrderIdle` sabit kalır ama `OrderEvaluating()` bilerek `const` değildir. Her basış yeni adres üretir.\n'
                '- Dürüst not: `cafe_counter_screen.dart` 2.830 satır ve 22 sınıf. Önce state modelini bozulamaz yaptık.\n'
                '- Pazartesi kuralı: Async kilidi const yapma; her uçuş bellekte kendi benzersiz adresini taşısın.\n'
                'NEXT  "Ekran state\'ini kurtardık. Peki arka planda hızlı basılan skor istekleri yarışa girerse?"',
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
