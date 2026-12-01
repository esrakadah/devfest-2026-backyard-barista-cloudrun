import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, first code slide: non-const OrderEvaluating lease token vs Dart const canonicalization trap.
class SealedOrderSlide extends FlutterDeckSlideWidget {
  const SealedOrderSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/sealed-order',
            title: '15. Kural 2, kod: const tuzağı ve identical()',
            speakerNotes: 'SAY\n'
                '- Buradaki sinsi Dart tuzağı `const` kanonikleştirme: eğer `OrderEvaluating()` sınıfını `const` yapsaydınız, 1. ve 2. sipariş bellekte aynı tekil nesne olurdu ve geç kalan eski cevap `identical()` kontrolünü delip yeni müşteriye yazılırdı.\n'
                '- Bu yüzden `OrderIdle` ve `OrderServed` sabit olabilir ama `OrderEvaluating()` bilerek `const` değildir: her Servis Et basışı benzersiz bir lease token üretir.\n'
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
          title: 'Non-const OrderEvaluating: sıfır sayaçsız async iptali',
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'TİP · BİLEREK NON-CONST',
              filePathLabel: 'order_state.dart',
              accentColor: DeckColors.googleYellow,
              lines: [
                CodeLine('sealed class OrderState { const OrderState(); }'),
                CodeLine('final class OrderIdle extends OrderState { const OrderIdle(); }'),
                CodeLine.comment('// ASLA const yapma: iki servis identical() olmasın'),
                CodeLine.pointAt('final class OrderEvaluating extends OrderState { OrderEvaluating(); }'),
                CodeLine('final class OrderServed extends OrderState { final CafeReview review; }'),
              ],
            ),
            right: LessonCodeCard(
              label: 'SIFIRLAMA + REFERANS KİLİDİ',
              filePathLabel: 'cafe_counter_screen.dart · sadeleştirildi',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('void _advanceToNextCustomer() {'),
                CodeLine('  _order = const OrderIdle();'),
                CodeLine('  _selectedTray.clear();'),
                CodeLine('}'),
                CodeLine.comment('// sayaç yok; eski Future dönerse referans tutmaz'),
                CodeLine.pointAt('if (!identical(_order, evaluatingOrder)) return;'),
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
