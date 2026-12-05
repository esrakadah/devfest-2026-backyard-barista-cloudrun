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
            title: '21. Kural 5: 322 token vs 4.096 cache eşiği',
            speakerNotes: 'SAY\n'
                '- [1:20] Geldik beşinci sınıra: ekonomi ve boyut. Yapay zekada maliyet token üzerinden hesaplanır; token kabaca modelin metni böldüğü küçük kelime parçacıkları demek.\n'
                '- Önemli bir detay: 2026 modellerinde cevap vermeden önce içinden düşündüğü adımlar (thinking tokenlar) da çıkış faturasına yazılıyor.\n'
                '- Bu yüzden basit şakalar üreten oyunlarda `thinkingLevel: "MINIMAL"` diyerek gereksiz iç düşünmeyi kapatıyoruz.\n'
                '- Ayrıca tepsi dizerken 0 token harcıyoruz. Yapay zekayı sadece kullanıcı Servis Et dediğinde bir kez çağırıyoruz, o da toplam 322 token tutuyor. Tüm 3.581 çağrının toplamı yaklaşık 1,15 milyon token etti.\n'
                '- [ORTAYA İŞARET ET] Peki "sürekli aynı kuralları yolluyoruz, neden context cache (önbellek) açmadık" diye sorabilirsiniz. Çünkü önbelleğin minimum eşiği 4.096 token.\n'
                '- 322 tokenlik bir istek için önbellek açmaya çalışmak, bir tepsi İzmir Bomba için koca soğuk hava deposu kiralamak gibidir; eşik altında kaldığı için çalışmaz, maliyeti kurtarmaz.\n'
                'NEXT  "Token faturasını küçülttük. Şimdi 850 telefonun salonda indireceği Flutter Web uygulamasına bakalım: WebAssembly, yani --wasm gerçekten daha mı hafif?"',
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
