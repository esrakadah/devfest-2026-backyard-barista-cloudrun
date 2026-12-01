import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, second code slide: compact dirty-flag + snapshot cards alongside CoalescingSwimlaneDiagram.
class WriteCoalescingSlide extends FlutterDeckSlideWidget {
  const WriteCoalescingSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/write-coalescing',
            title: '16. Kural 2, kod: write coalescing',
            speakerNotes: 'SAY\n'
                '- İkinci concurrency tuzağı skor tablosundaydı: bir oyuncu art arda hızlı servis yapınca Firestore PATCH istekleri yarışa giriyordu.\n'
                '- Solda _isSending + _hasUnsentTotals dirty-flag desenimiz var: ağ meşgulken yeni tur gelirse ikinci istek kuyruğa girmiyor, sadece bayrak kalkıyor ve uçuş bitince en güncel toplam tek idempotent PATCH olarak gidiyor.\n'
                "- Altta LeaderboardSessionSnapshot localStorage'a yazılıyor; sayfa yenilense bile 3 dakikalık pencere ve kimlik düşmüyor.\n"
                'NEXT  "Şimdi üçüncü kurala geçelim: login olmadan 850 kişiyi hileden nasıl koruduk?"',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LessonCodeCard(
                            expandBody: false,
                            fontSize: 23,
                            label: 'DIRTY FLAG · TEK UÇUŞ',
                            filePathLabel: 'leaderboard_service.dart',
                            accentColor: DeckColors.googleGreen,
                            lines: [
                              CodeLine('bool _isSending = false, _hasUnsent = false;'),
                              CodeLine('void recordRound(int score) {'),
                              CodeLine.pointAt('  if (_isSending) { _hasUnsent = true; return; }'),
                              CodeLine('  unawaited(_flush(sendTimeout: 3));'),
                              CodeLine('}'),
                            ],
                          ),
                          SizedBox(height: 14),
                          LessonCodeCard(
                            expandBody: false,
                            fontSize: 23,
                            label: 'OTURUM SNAPSHOT',
                            filePathLabel: 'localStorage · 3 dk',
                            lines: [
                              CodeLine('class SessionSnapshot { // reload dayanıklı'),
                              CodeLine('  final String? name; final int score, rounds;'),
                              CodeLine('  final DateTime? windowStartedAt;'),
                              CodeLine.pointAt('} // tam toplam idempotent PATCH ile onarılır'),
                            ],
                          ),
                        ],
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
