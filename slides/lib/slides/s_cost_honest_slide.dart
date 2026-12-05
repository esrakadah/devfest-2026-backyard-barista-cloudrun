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
                '- [1:20] 2026 Gemini modellerinde gizli akıl yürütme tokenları da output fiyatından faturalanır.\n'
                '- Bu yüzden basit şakada `thinkingLevel: "MINIMAL"` şart. Eski `thinkingBudget` artık HTTP 400 verir.\n'
                '- Tepsi dizerken 0 token harcıyoruz. Yalnız Servis Et anında ~78 B BFF ile 322 token gidiyor.\n'
                "- Konya'daki 3.581 çağrının toplamı yaklaşık 1,15 milyon token tuttu.\n"
                '- [DURAKSA 2 sn] Peki 322 token için neden cache açmadık? Eşik 4.096 token.\n'
                '- Tek bir İzmir Bomba siparişi için toptancıdan kasa kasa depo kiralamak gibi: maliyeti kurtarmaz.\n'
                '- Kural: Önce gereksiz çağrıyı kodda kes; 4.096 token altında cache zorlama.\n'
                'NEXT  "Token faturasını küçülttük. Peki 850 telefonun salonda indireceği Flutter Web paketinde --wasm gerçekten daha mı hafif?"',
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
                testName: 'cafe_judge_service_test.dart · test_judge_bff.py',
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
              "En ucuz token, hiç atmadığın çağrı: dizmede 0 tok, 322 tok istekte cache'siz kal.",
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
