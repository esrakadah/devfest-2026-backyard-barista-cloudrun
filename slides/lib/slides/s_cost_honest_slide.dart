import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 5, first slide: 2026 token economics (`thinkingLevel: MINIMAL` output billing, zero-call
/// deterministic filter, 78B BFF wire size, and why Implicit Context Caching starts at 4,096 tokens).
class CostHonestSlide extends FlutterDeckSlideWidget {
  const CostHonestSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/cost-honest',
            title: '22. Kural 5: 2026 token ekonomisi ve implicit cache',
            speakerNotes: 'SAY\n'
                "- Beşinci sınır maliyet ve ağ ekonomisi: 2026 Gemini modellerinde gizli akıl yürütme token'ları da output fiyatından faturalanır; bu yüzden basit şakada `thinkingLevel: \"MINIMAL\"` şart.\n"
                "- Eksik tepside ve tepsi dizerken 0 çağrı atıyoruz; yalnızca Servis Et anında 78 byte BFF niyetiyle tek 322 token'lık istek gidiyor (Konya 3.581 çağrı ~ 1,15M token).\n"
                "- Önemli 2026 cache gerçeği: Gemini Implicit Caching %75-95 indirim verir ama minimum 4.096 token sabit önek ister; bizim 322 token'lık mikro-prompt'ta stateless kalmak cache şişirmekten daha ucuzdur.\n"
                'NEXT  "Son teknik sorumuz: peki bu oyunu Flutter Web --wasm ile derlesek sonuç ne oluyor?"',
          ),
        );

  static const double _gap = 18;

  @override
  Widget build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 5 / 5 · 2026 TOKEN EKONOMİSİ',
          title: "322 token'lık mikro-prompt mu, 4.096 token cache mi?",
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NewWordCard(
                word: 'Token / Cache',
                definition:
                    "Gemini'de thinking token'ları output fiyatından faturalanır. Implicit Context Caching (%75-95 indirim) için en az 4.096 token sabit önek gerekir.",
              ),
              SizedBox(height: _gap),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _MetricTile(
                        value: '0',
                        unit: 'çağrı',
                        caption: 'Tepsi dizmede ve eksik istasyonda karar saf Dart kodundadır.',
                        tag: 'ÖN FİLTRE · DART',
                        color: DeckColors.googleGreen,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _MetricTile(
                        value: '322',
                        unit: 'token',
                        caption: "Konya'da tek tepsi (sohbetsiz) + MINIMAL thinkingLevel; 3.581 çağrı ~ 1,15M token.",
                        tag: 'STATELESS · 78 B İSTEK',
                        color: DeckColors.googleYellow,
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: _MetricTile(
                        value: '4.096+',
                        unit: 'eşik',
                        caption:
                            "Büyük katalog/RAG varsa sabit öneki başa alıp Implicit Cache tetiklenir; 322 token'da gerekmez.",
                        tag: 'IMPLICIT CACHING 2026',
                        color: DeckColors.googleBlue,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              ProofStrip(
                testName: 'building, changing and clearing a tray sends no request; serving it sends one',
                outcome: 'yeşil',
              ),
              SizedBox(height: _gap),
              AdvancedNote(
                '322 token 20 Kas Konya tepsisi ölçümüdür; prompt büyürse statik sistem + katalog öneğini başa koyup değişkeni sona ekleyin',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.unit,
    required this.caption,
    required this.tag,
    required this.color,
  });

  static const double _valueSize = 72;
  static const double _unitSize = 30;
  static const double _captionSize = 26;
  static const double _tagGap = 10;

  final String value;
  final String unit;
  final String caption;
  final String tag;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DeckCard(
      borderColor: color.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeckBadge(label: tag, color: color),
          const SizedBox(height: _tagGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: DeckFonts.mono,
                  fontSize: _valueSize,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _unitSize,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: _tagGap),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 480,
                child: Text(
                  caption,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _captionSize,
                    height: 1.28,
                    color: DeckColors.offWhite,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
