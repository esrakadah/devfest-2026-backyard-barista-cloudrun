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
              _TokenRuleBanner(),
              SizedBox(height: _gap),
              Expanded(child: TokenCacheScaleChart()),
              SizedBox(height: _gap),
              ProofStrip(
                testName: 'cafe_counter_test.dart',
                outcome: 'dizmede 0 çağrı · serviste 1 çağrı (322 tok · MINIMAL)',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TokenRuleBanner extends StatelessWidget {
  const _TokenRuleBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.65), width: 1.6),
      ),
      child: const Row(
        children: [
          PillTag(label: 'KARAR KURALI', color: DeckColors.googleYellow, icon: Icons.payments_rounded),
          SizedBox(width: 18),
          Expanded(
            child: Text(
              "Önce gereksiz çağrıyı Dart'ta kes (0 tok); kısa 322 tok istekte cache zorlama, 4.096+ tok olunca sabit öneki başa al.",
              style: TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 25,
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
