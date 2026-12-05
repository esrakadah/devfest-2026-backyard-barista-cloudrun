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
            title: '14. Kural 2, kod: Non-const OrderEvaluating',
            speakerNotes: 'SAY\n'
                '- [1:25] Bunu bir kafe adisyonu gibi düşünün. İki farklı masaya da üzerinde sadece "Sipariş" yazan aynı numaralı fişi verirseniz ne olur? 1. masanın geciken kahvesi gelir, 2. masanın önüne konur.\n'
                "- [SOL ÜSTE İŞARET ET] Şimdi Dart'taki o sinsi tuzağa bakalım: const canonicalization. Nedir bu?\n"
                "- Dart'ta bir sınıfın kurucusunu `const` yaparsanız, aynı parametrelerle iki nesne yarattığınızda bellek tasarrufu için ikisi tek bir ortak nesneye dönüştürülür. Yani bellekte tek bir kutuyu paylaşırlar.\n"
                '- Eğer `OrderEvaluating()` kurucusunu `const` yapsaydık, 1. müşteriyle 2. müşterinin değerlendirme nesneleri bellekte birebir aynı adresi alırdı.\n'
                '- [SAĞ ÜSTE İŞARET ET] Biz cevap döndüğünde `identical()` ile "hala aynı siparişte miyiz" diye bellek adresine bakıyoruz. `identical()` içindeki veriye değil, bellekteki adresin aynı olup olmadığına bakar.\n'
                '- [ALTA İŞARET ET] `OrderEvaluating()` bilerek `const` değil. Böylece her yeni siparişte bellekte yepyeni, benzersiz bir adres oluşuyor ve geç kalan eski istek otomatik düşüyor.\n'
                'NEXT  "Ekranın kendi state\'ini böylece kurtardık. Peki arka planda skor tablosuna art arda giden ağ istekleri yarışa girerse ne oluyor?"',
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
