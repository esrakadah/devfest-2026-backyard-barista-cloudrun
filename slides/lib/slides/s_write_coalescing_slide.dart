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
            title: '16. Kural 2, kod: write coalescing',
            speakerNotes: 'SAY\n'
                "- [1:00] Görev 3'te ikinci bir gizli yarış daha vardı: skor tablosu.\n"
                '- Bunu bir garson gibi düşünün. Garson mutfağa giderken masadan iki kahve daha istenir.\n'
                '- Arkadan iki garson daha koşmaz. İlk garson dönünce tek seferde en güncel toplamı götürür.\n'
                '- Solda `_isSending` ve `_hasUnsentTotals` deseni var. Ağ meşgulken yeni istek atılmaz.\n'
                '- Yalnızca bayrak kalkar. Uçuş bitince son toplam tek idempotent `:commit` çağrısıyla gider.\n'
                '- Pazartesi kuralı: Ağ meşgulken istek atma; bayrağı kaldır, uçuş bitince son toplamı yolla.\n'
                'NEXT  "Kendi ekranımızı ve ağ yarışını kilitledik. Peki ya salondan biri DevTools\'u açıp kendine 99.999 puan yazarsa?"',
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
