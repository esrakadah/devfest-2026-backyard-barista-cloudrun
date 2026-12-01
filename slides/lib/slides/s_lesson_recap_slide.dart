import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 24: five senior production architecture boundaries summarized cleanly, with repo QR.
class LessonRecapSlide extends FlutterDeckSlideWidget {
  const LessonRecapSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/lesson-recap',
            title: '24. Özet: beş mimari sınır, iki sütun',
            speakerNotes: 'SAY\n'
                '- Beş mimari sınır tek ekranda: (1) Open Relay değil Intent-Only BFF ve tek kaynak şema, (2) non-const async lease ve write coalescing, (3) girişsiz Firestore anti-cheat ve Cloud Run sidecar, (4) tipli Circuit Breaker, NAT tek kova ve hibrit Gemma 4, (5) `thinkingLevel` ekonomisi ve gerçek Wasm ölçümü.\n'
                '- Bütün bu mimari, 105 Dart ve 7 Python BFF testi sağdaki QR kodda açık kaynak.\n'
                '- Açılıştaki sorunun net cevabı: tuzu kim yakalayacak, yapay zeka mı kod mu? Şakayı model yazar, kararı kodunuz verir.\n'
                'NEXT  "Şimdi söz verdiğimiz podyum."',
          ),
        );

  static const double _gap = 20;
  static const double _columnTitleSize = 34;
  static const double _ruleSize = 31;
  static const double _qrSize = 400;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'ÖZET · 105 DART + 7 PYTHON TESTİ AÇIK KAYNAK',
          title: 'Beş mimari sınır, iki sütun',
          act: StoryAct.buildAndShip,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DeckFeatureCard(
                  badge: 'AI VE ASYNC SINIRI',
                  title: 'Sözleşme ve yarış güvenliği',
                  talkTitleFontSize: _columnTitleSize,
                  talkBulletFontSize: _ruleSize,
                  accentColor: DeckColors.googleRed,
                  bullets: [
                    '1. Intent-Only BFF (/api/judge, 78 B) + tek kaynak şema + 422 guard.',
                    '2. Non-const OrderEvaluating lease + kirli-bayrak write coalescing.',
                  ],
                ),
              ),
              SizedBox(width: _gap),
              Expanded(
                child: DeckFeatureCard(
                  badge: 'GÜVENLİK, DAYANIKLILIK, MALİYET',
                  title: 'Kalabalık ve bütçe koruması',
                  talkTitleFontSize: _columnTitleSize,
                  talkBulletFontSize: _ruleSize,
                  accentColor: DeckColors.googleGreen,
                  bullets: [
                    '3. Girişsiz Firestore kuralları + 127.0.0.1 Workload Identity sidecar.',
                    '4. JudgeAttemptResult + 30 sn Circuit Breaker + NAT tek kova + Gemma 4.',
                    '5. MINIMAL thinkingLevel (322 tok) + dürüst --wasm ölçümü.',
                  ],
                ),
              ),
              SizedBox(width: _gap),
              Center(
                child: QrCodeCard(
                  assetPath: 'assets/images/starter_repo_qr.png',
                  caption: 'Kod, BFF ve 112 test',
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
