import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 24: five senior production architecture boundaries summarized cleanly, with thesis banner and repo QR.
class LessonRecapSlide extends FlutterDeckSlideWidget {
  const LessonRecapSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/lesson-recap',
            title: '24. Beş kural, tek cevap',
            speakerNotes: 'SAY\n'
                '- Beş mimari sınır tek ekranda: (1) Open Relay değil Intent-Only BFF ve tek kaynak şema, (2) non-const async lease ve write coalescing, (3) girişsiz Firestore anti-cheat ve Cloud Run sidecar, (4) tipli Circuit Breaker, NAT tek kova ve hibrit Gemma 4, (5) thinkingLevel ekonomisi ve gerçek Wasm ölçümü.\n'
                '- Bütün bu mimari, 105 Dart ve 7 Python BFF testi sağdaki QR kodda açık kaynak.\n'
                '- Açılıştaki sorunun net cevabı (3 sn bekle): tuzu kim yakalayacak, yapay zeka mı kod mu? Şakayı model yazar, kararı kodunuz verir.\n'
                'NEXT  "Şimdi söz verdiğimiz podyum."',
          ),
        );

  static const double _qrSize = 400;

  static const List<(int, String, Color)> _rules = [
    (1, 'Intent-Only BFF (78 B) + tek şema', DeckColors.googleRed),
    (2, 'Non-const lease + PATCH coalescing', DeckColors.googleBlue),
    (3, 'Zero-auth kurallar + 127.0.0.1 sidecar', DeckColors.googleGreen),
    (4, 'Circuit Breaker + NAT kova + Gemma 4', DeckColors.googleYellow),
    (5, 'MINIMAL thinking + --wasm ölçümü', DeckColors.halftoneBlue),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'ÖZET · AÇIK KAYNAK',
          title: 'Beş kural, tek cevap',
          act: StoryAct.buildAndShip,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < _rules.length; index++) ...[
                      Expanded(child: _RecapRow(rule: _rules[index])),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      decoration: BoxDecoration(
                        color: DeckColors.googleYellow.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: DeckColors.googleYellow, width: 2.2),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome_rounded, color: DeckColors.googleYellow, size: 34),
                          SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Şakayı model yazar, kararı kodunuz verir.',
                              style: TextStyle(
                                fontFamily: DeckFonts.sans,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: DeckColors.googleYellow,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              const Center(
                child: QrCodeCard(
                  assetPath: 'assets/images/starter_repo_qr.png',
                  caption: 'Kod + 112 test',
                  url: 'github.com/esrakadah/devfest-2026-backyard-barista-cloudrun',
                  size: _qrSize,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RecapRow extends StatelessWidget {
  const _RecapRow({required this.rule});

  final (int, String, Color) rule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rule.$3.withValues(alpha: 0.48), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: rule.$3, shape: BoxShape.circle),
            child: Text(
              '${rule.$1}',
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: DeckColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Text(
              rule.$2,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
