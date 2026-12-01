import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 10: overview of the five production architecture boundaries and five concrete engineering patterns.
class FiveLessonsSlide extends FlutterDeckSlideWidget {
  const FiveLessonsSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/five-lessons',
            title: '10. Bugün: üretimde beş mimari sınır',
            speakerNotes: 'SAY\n'
                '- Bugün temel sözdizimi değil, canlıda sistemi ayakta tutan beş mimari sınırı konuşacağız.\n'
                '- Sol sütun model ve durum sınırları: açık LLM relay yerine Intent-Only BFF ve tek kaynak şema; ardından kilitsiz async yarışları.\n'
                '- Sağ sütun güvenlik, kalabalık dayanıklılığı ve 2026 ekonomisi: girişsiz Firestore anti-cheat + Cloud Run sidecar, tipli Circuit Breaker + hibrit Gemma 4, ve token / Flutter --wasm ölçümleri.\n'
                'NEXT  "Birinci sınırla başlayalım: API key\'i nginx\'e saklamak neden yetmiyor?"',
          ),
        );

  static const double _gap = 20;
  static const double _ruleTitleSize = 34;
  static const double _ruleLineSize = 32;
  static const double _wordSize = 26;
  static const double _wordLabelSize = 22;
  static const double _wordPaddingHorizontal = 18;
  static const double _wordPaddingVertical = 14;
  static const double _wordRadius = 16;
  static const double _wordBorderOpacity = 0.6;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'BUGÜN NE GÖRECEĞİZ',
          title: 'Üretimde beş mimari sınır',
          act: StoryAct.tools,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'AI VE DURUM SINIRI',
                        title: 'Model önerir, sözleşme kilitler',
                        talkTitleFontSize: _ruleTitleSize,
                        talkBulletFontSize: _ruleLineSize,
                        accentColor: DeckColors.googleRed,
                        bullets: [
                          '1. Intent-Only BFF + tek kaynak şema (Open Relay açığını kapat).',
                          '2. Non-const async lease + write coalescing (yarışı ve PATCH fırtınasını önle).',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'GÜVENLİK, DAYANIKLILIK VE EKONOMİ',
                        title: 'Kalabalık ve maliyet altında ayakta kal',
                        talkTitleFontSize: _ruleTitleSize,
                        talkBulletFontSize: _ruleLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          '3. Zero-auth anti-cheat + Cloud Run sidecar.',
                          '4. Tipli hata + Circuit Breaker + hibrit Gemma 4.',
                          '5. 2026 token ekonomisi + Flutter --wasm ölçümü.',
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              Row(
                children: [
                  Expanded(child: _PatternChip(word: 'Intent-Only BFF', meaning: '1.583 B -> 78 B')),
                  SizedBox(width: _gap),
                  Expanded(child: _PatternChip(word: 'Non-const Lease', meaning: 'identical() + coalescing')),
                  SizedBox(width: _gap),
                  Expanded(child: _PatternChip(word: 'Zero-Auth Rules', meaning: 'request.time + sidecar')),
                  SizedBox(width: _gap),
                  Expanded(child: _PatternChip(word: 'Circuit Breaker', meaning: 'JudgeAttemptResult')),
                  SizedBox(width: _gap),
                  Expanded(child: _PatternChip(word: '2026 Stack', meaning: 'thinkingLevel · Wasm')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PatternChip extends StatelessWidget {
  const _PatternChip({required this.word, required this.meaning});

  final String word;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FiveLessonsSlide._wordPaddingHorizontal,
        vertical: FiveLessonsSlide._wordPaddingVertical,
      ),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(FiveLessonsSlide._wordRadius),
        border: Border.all(
          color: DeckColors.googleYellow.withValues(alpha: FiveLessonsSlide._wordBorderOpacity),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              word,
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: FiveLessonsSlide._wordSize,
                fontWeight: FontWeight.w700,
                color: DeckColors.googleYellow,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              meaning,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: FiveLessonsSlide._wordLabelSize,
                color: DeckColors.offWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
