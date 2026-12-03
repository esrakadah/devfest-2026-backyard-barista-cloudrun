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
                '- İkinci yarış skor tablosundaydı: art arda hızlı servis yapınca Firestore PATCH istekleri birbirini ezmeye çalışıyordu.\n'
                '- Solda `_isSending` + `_hasUnsentTotals` dirty-flag deseni: ağ meşgulken yeni tur gelirse ikinci istek atılmaz, yalnız bayrak kalkar ve uçuş bitince en güncel toplam tek idempotent PATCH ile gider.\n'
                '- Not: `LeaderboardSessionSnapshot` da sayfa yenilense 3 dakikalık pencereyi korur.\n'
                'NEXT  "Şimdi üçüncü kurala geçelim: giriş olmadan 850 kişiyi hileden nasıl koruduk?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5 · WRITE COALESCING',
          title: 'Hızlı serviste tek PATCH: write coalescing',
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
                            CodeLine('void recordRound(int score) {'),
                            CodeLine.pointAt('  if (_isSending) { _hasUnsentTotals = true; }'),
                            CodeLine('  unawaited(_flush(sendTimeout: 3));'),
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
                outcome: 'eşzamanlı serviste 1 idempotent PATCH',
              ),
            ],
          ),
        );
      },
    );
  }
}
