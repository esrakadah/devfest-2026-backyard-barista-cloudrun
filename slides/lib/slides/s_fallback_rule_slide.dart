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
            title: '18. Kural 4: Tipli hata + 30 sn Circuit Breaker',
            speakerNotes: 'SAY\n'
                "- [1:20] [EL KALDIRT] Şimdi Görev 2'de aklınızda tuttuğunuz rozetlere bakalım: kimde \"Canlı Gemini\" yazdı, kimde \"Yerel JSON\" çıktı? [DURAKSA 2 sn]\n"
                '- Eski kodumuz her hatayı tek bir `null` değerine gömüp yutuyordu. Oysa her hata aynı şey değildir.\n'
                '- Espresso makinesi arızalanınca 850 kez aynı tuşa basmaya devam etmezsiniz; 30 saniye şalteri indirip hazır demliğe geçersiniz. Yazılımda buna Circuit Breaker, yani devre kesici diyoruz, evdeki sigorta mantığı.\n'
                '- [SOLA İŞARET ET] `sealed JudgeAttemptResult` hatayı 7 tipe ayırır. HTTP 429 ("çok fazla istek attın, biraz dur") ve 8 saniye timeout ("cevap zamanında gelmedi") gelirse şalter atar.\n'
                '- [SAĞA İŞARET ET] Şalter atınca sonraki istekler buluta hiç gitmez, 0 milisaniyede B veya C planına geçer. 30 saniye sonra `HALF-OPEN` konumunda tek bir test isteği yollar; bulut düzeldiyse geri açılır.\n'
                '- Ama önemli bir ayrım var: müşteri kahveye tuz attı diye makinenin sigortasını kapatmazsınız. Yani HTTP 422 tuz reddi iş kuralıdır, devreyi asla açmaz.\n'
                'NEXT  "Peki şalter indiğinde devreye giren B planı gerçekten canlı çalışıyor mu? Şimdi burada, bu laptopta görelim."',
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
