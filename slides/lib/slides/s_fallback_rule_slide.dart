import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 4, rule slide: 7-type JudgeAttemptResult chip stack + 30s CircuitBreakerStateDiagram.
class FallbackRuleSlide extends FlutterDeckSlideWidget {
  const FallbackRuleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/fallback-rule',
            title: '19. Kural 4: Tipli hata + 30 sn Circuit Breaker',
            speakerNotes: 'SAY\n'
                '- [1:20] [EL KALDIRT] Görev 2\'de rozetini aklında tutanlar: kimde "Canlı Gemini" yazdı, kimde "Yerel JSON Şeması" çıktı?\n'
                '- [DURAKSA 2 sn] Eski kod tüm hataları `null` yapıp yutuyordu. Oysa her hata aynı şeye benzemez.\n'
                '- Espresso makinesi arızalanınca 850 kez aynı tuşa basmazsın. 30 saniye şalteri indirip hazır demliğe geçersin.\n'
                '- Ama müşteri kahveye tuz attı diye makineyi kapatmazsın!\n'
                '- [SOLA İŞARET ET] `sealed JudgeAttemptResult` 7 dalda hatayı ayırır. `429` ve `8 sn` timeout devreyi açar.\n'
                '- [SAĞA İŞARET ET] 3. istek `0 ms` içinde B veya C planına atlar. 30 sn sonra `HALF-OPEN` tek probe atar.\n'
                '- Kritik ayrım: `422` tuz guard reddi iş kuralıdır, devreyi ASLA açmaz.\n'
                "- Kural: Hataları null'a gömme; yalnız altyapı arızasında şalteri indir, iş kuralında indirme.\n"
                'NEXT  "Şalter indiğinde devreye giren B planı gerçekten canlı çalışıyor mu? Şimdi burada, bu laptopta görelim."',
          ),
        );

  static const List<(String, String, Color)> _outcomes = [
    ('Success (200)', 'Geçerli karar', DeckColors.googleGreen),
    ('RateLimited (429)', 'Devreyi açar', DeckColors.googleYellow),
    ('TimedOut (8 sn)', 'Devreyi açar', DeckColors.googleYellow),
    ('GuardRejected (422)', 'Açmaz', DeckColors.googleBlue),
    ('SchemaInvalid', 'Açmaz', DeckColors.googleBlue),
    ('TransportFailed', 'Açmaz', DeckColors.googleRed),
    ('CircuitOpen (0 ms)', 'HTTP atlar', DeckColors.googleRed),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'KURAL 4 / 5 · DAYANIKLILIK',
          title: 'Tipli hata + 30 sn Circuit Breaker',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 4,
                      child: DiagramPanel(
                        label: 'sealed JudgeAttemptResult',
                        tag: 'SESSİZ NULL YOK',
                        accentColor: DeckColors.googleBlue,
                        child: Column(
                          children: [
                            for (var index = 0; index < _outcomes.length; index++) ...[
                              Expanded(child: _OutcomeChipRow(item: _outcomes[index])),
                              if (index < _outcomes.length - 1) const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    const Expanded(flex: 7, child: CircuitBreakerStateDiagram()),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _FallbackLadderStrip(),
              const SizedBox(height: 12),
              const ProofStrip(
                testName: 'judge_circuit_breaker_test.dart · 5/5',
                outcome: '3. istekte 0 HTTP · 30 sn half-open',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FallbackLadderStrip extends StatelessWidget {
  const _FallbackLadderStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.55)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PillTag(label: 'A · Canlı Gemini (8 sn)'),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 22),
          ),
          PillTag(label: 'B · Yerel Gemma 4 (15 sn)', color: DeckColors.googleGreen),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 22),
          ),
          PillTag(label: 'C · Yerel JSON (250 ms)', color: DeckColors.googleYellow),
        ],
      ),
    );
  }
}

class _OutcomeChipRow extends StatelessWidget {
  const _OutcomeChipRow({required this.item});

  final (String, String, Color) item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: item.$3.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: item.$3, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                item.$1,
                style: TextStyle(
                  fontFamily: DeckFonts.mono,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: item.$3,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item.$2,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: DeckColors.offWhite,
            ),
          ),
        ],
      ),
    );
  }
}
