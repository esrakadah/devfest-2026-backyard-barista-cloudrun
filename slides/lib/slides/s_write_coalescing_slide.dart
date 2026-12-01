import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_layouts.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 2, second code slide: dirty-flag write coalescing + localStorage snapshot in LeaderboardService.
class WriteCoalescingSlide extends FlutterDeckSlideWidget {
  const WriteCoalescingSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/write-coalescing',
            title: '16. Kural 2, kod: write coalescing',
            speakerNotes: 'SAY\n'
                '- İkinci concurrency tuzağı skor tablosundaydı: bir oyuncu art arda hızlı servis yapınca Firestore PATCH istekleri yarışa giriyordu.\n'
                '- Solda _isSending + _hasUnsentTotals kirli bayrak desenimiz var: ağ meşgulken yeni tur gelirse ikinci istek sıraya konmuyor, sadece bayrak kalkıyor ve uçuş bitince en güncel toplam tek PATCH olarak gidiyor.\n'
                "- Sağda LeaderboardSessionSnapshot localStorage'a yazılıyor; yani sayfa yenilense bile 3 dakikalık pencere ve kimlik düşmüyor.\n"
                'NEXT  "Şimdi üçüncü kurala geçelim: login olmadan 850 kişiyi hileden nasıl koruduk?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 2 / 5 · YAZMA BİRLEŞTİRME',
          title: 'Hızlı servislerde PATCH birikmez, son skor düşmez',
          act: StoryAct.underTheHood,
          child: LessonCodeBody(
            left: LessonCodeCard(
              label: 'KIRLI BAYRAK · TEK UÇUŞ',
              filePathLabel: 'leaderboard_service.dart',
              accentColor: DeckColors.googleGreen,
              lines: [
                CodeLine('bool _isSending = false;'),
                CodeLine('bool _hasUnsentTotals = false;'),
                CodeLine(''),
                CodeLine('void recordRound(int roundScore) {'),
                CodeLine.pointAt('  if (_isSending) { _hasUnsentTotals = true; return; }'),
                CodeLine('  unawaited(_flushWithTimeout()); // sendTimeout = 3s'),
                CodeLine('}'),
                CodeLine.comment('// uçuş bitince _hasUnsentTotals true ise tek PATCH'),
              ],
            ),
            right: LessonCodeCard(
              label: 'OTURUM ANLIK GÖRÜNTÜSÜ',
              filePathLabel: 'leaderboard_service.dart',
              lines: [
                CodeLine('class LeaderboardSessionSnapshot {'),
                CodeLine('  final String? playerName;'),
                CodeLine('  final int score, rounds;'),
                CodeLine('  final DateTime? windowStartedAt;'),
                CodeLine('}'),
                CodeLine.comment('// sekme değişse veya reload olsa da pencere korunur'),
                CodeLine.pointAt('_onSessionChanged?.call(_snapshot());'),
              ],
            ),
            proof: ProofStrip(
              testName: 'leaderboard_service_test.dart · coalesces concurrent serves',
              outcome: 'tek uçuşta 1 PATCH + son toplam garanti',
            ),
            advanced:
                'tam toplam (idempotent state) göndermek, delta artışı göndermekten daha güvenli: düşen ara paket bir sonraki servisle kendiliğinden onarılır',
          ),
        );
      },
    );
  }
}
