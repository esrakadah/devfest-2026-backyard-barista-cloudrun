import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 5, first slide: 2026 token economics + TokenCacheScaleChart (322 tokens vs 4,096 cache threshold).
class CostHonestSlide extends FlutterDeckSlideWidget {
  const CostHonestSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/cost-honest',
            title: '22. Kural 5: 322 token vs 4.096 cache eşiği',
            speakerNotes: 'SAY\n'
                "- Beşinci sınır maliyet ve ağ ekonomisi: 2026 Gemini modellerinde gizli akıl yürütme token'ları da output fiyatından faturalanır; bu yüzden basit şakada `thinkingLevel: \"MINIMAL\"` şart (eski `thinkingBudget` 400 hatası verir).\n"
                "- Eksik tepside ve tepsi dizerken 0 çağrı atıyoruz; yalnızca Servis Et anında 78 byte BFF niyetiyle tek 322 token'lık istek gidiyor (Konya 3.581 çağrı ~ 1,15M token).\n"
                "- Önemli 2026 cache gerçeği: Implicit Caching %75-95 indirim verir ama minimum 4.096 token sabit önek ister; 322 token'lık mikro-prompt'ta stateless kalmak daha ucuzdur.\n"
                'NEXT  "Token faturasını küçülttük. Peki 850 kişinin konferans Wi-Fi\'ından indireceği Flutter paketinde durum ne?"',
          ),
        );

  static const double _gap = 16;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 5 / 5 · TOKEN EKONOMİSİ (1/2)',
          title: '322 token vs 4.096 cache eşiği',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _CompactHeroStat(
                      tag: 'ÖN FİLTRE · DART',
                      value: '0 çağrı',
                      caption: "Eksik tepsi saf Dart'ta",
                      color: DeckColors.googleGreen,
                    ),
                  ),
                  SizedBox(width: _gap),
                  Expanded(
                    child: _CompactHeroStat(
                      tag: 'STATELESS · 78 B',
                      value: '322 token',
                      caption: 'MINIMAL thinking · 3.581 = 1,15M',
                      color: DeckColors.googleYellow,
                    ),
                  ),
                  SizedBox(width: _gap),
                  Expanded(
                    child: _CompactHeroStat(
                      tag: 'IMPLICIT CACHE 2026',
                      value: '4.096+ eşik',
                      caption: 'Sabit öneki başa al (%75-95 indirim)',
                      color: DeckColors.googleBlue,
                    ),
                  ),
                ],
              ),
              SizedBox(height: _gap),
              Expanded(child: TokenCacheScaleChart()),
              SizedBox(height: _gap),
              ProofStrip(
                testName: 'tray_request_test.dart',
                outcome: 'dizmede 0, serviste 1 çağrı',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactHeroStat extends StatelessWidget {
  const _CompactHeroStat({
    required this.tag,
    required this.value,
    required this.caption,
    required this.color,
  });

  final String tag;
  final String value;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DeckBadge(label: tag, color: color),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 44,
              fontWeight: FontWeight.w700,
              color: color,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: DeckColors.offWhite,
            ),
          ),
        ],
      ),
    );
  }
}
