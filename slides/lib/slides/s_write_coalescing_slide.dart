import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, second code slide: single dirty-flag card alongside CoalescingSwimlaneDiagram.
class WriteCoalescingSlide extends FlutterDeckSlideWidget {
  const WriteCoalescingSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/write-coalescing',
            title: '15. Kural 2, kod: write coalescing',
            speakerNotes: 'SAY\n'
                "- [1:00] Görev 3'te arka planda bir yarış daha vardı: skor tablosu güncellemesi.\n"
                '- Garson gibi düşünün. Garson mutfağa yürürken masadan iki kahve daha istenirse, arkadan iki garson daha koşmaz. İlk garson işini bitirip döndüğünde en güncel toplamı tek seferde götürür.\n'
                '- Yazılımda buna write coalescing diyoruz: art arda gelen yazma işlerini kuyruğa dizip sunucuyu boğmak yerine, bekleyen değişiklikleri tek bir güncel gönderimde birleştirmek.\n'
                '- [SOLA İŞARET ET] Kodda sadece iki boolean var: `_isSending` ve `_hasUnsentTotals`. Ağ zaten meşgulse yeni HTTP isteği açmıyoruz, sadece "gönderilecek yeni veri var" bayrağını kaldırıyoruz.\n'
                '- [SAĞA İŞARET ET] Mevcut istek bitince bekleyen son toplam tek bir idempotent commit ile gidiyor. Idempotent şu demek: aynı istek ağ aksaklığı yüzünden iki kez gitse bile skoru ikiye katlamaz, sonuç aynı kalır.\n'
                'NEXT  "Kendi ekranımızı ve skor yazma yarışını kilitledik. Peki ya salondan biri tarayıcıda DevTools\'u açıp kendine 99.999 puan yazmaya kalkarsa?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5 · WRITE COALESCING',
          title: 'Hızlı serviste tek commit: write coalescing',
          act: StoryAct.realNumbers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Center(
                        child: LessonCodeCard(
                          expandBody: false,
                          fontSize: 24,
                          label: 'DIRTY FLAG · TEK UÇUŞ',
                          filePathLabel: 'leaderboard_service.dart',
                          accentColor: DeckColors.googleGreen,
                          lines: [
                            CodeLine('bool _isSending = false;'),
                            CodeLine('bool _hasUnsentTotals = false;'),
                            CodeLine('void recordRound(int pointsGained) {'),
                            CodeLine.pointAt('  _hasUnsentTotals = true; // kuyruk yok'),
                            CodeLine('  if (!_isSending) {'),
                            CodeLine('    unawaited(_sendLatestTotals());'),
                            CodeLine('  }'),
                            CodeLine('}'),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 18),
                    Expanded(flex: 7, child: CoalescingSwimlaneDiagram()),
                  ],
                ),
              ),
              SizedBox(height: 16),
              ProofStrip(
                testName: 'leaderboard_service_test.dart',
                outcome: 'eşzamanlı serviste 1 idempotent commit',
              ),
            ],
          ),
        );
      },
    );
  }
}
