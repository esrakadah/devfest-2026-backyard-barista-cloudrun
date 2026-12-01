import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 5, engineering benchmark slide: honest JS vs --wasm measurement on our own Flame + Flutter game.
class WasmBenchmarkSlide extends FlutterDeckSlideWidget {
  const WasmBenchmarkSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/wasm-benchmark',
            title: '23. Kural 5, ölçüm: Flutter Web --wasm',
            speakerNotes: 'SAY\n'
                '- Kapanıştan önce bir 2026 mühendislik ölçümü: bu oyunun kendisini hem JS/CanvasKit hem de `--wasm` (Skwasm) ile derleyip ölçtüm.\n'
                "- Sıfır paket engeliyle Wasm derlendi ve ham dosya %11,3 küçüldü (2,61 MiB vs 2,94 MiB). Ama sürpriz gzip'te çıktı: JS metni daha iyi sıkıştığı için Wasm gzip ile +82 KiB daha ağır kaldı (984 KiB vs 902 KiB).\n"
                "- Ayrıca çok iş parçacıklı skwasm için COOP/COEP header gerekir; bu da çapraz kaynak Firestore istekleriyle çakışabilir. Konferans Wi-Fi'ında JS/CanvasKit bilinçli bir seçim.\n"
                'NEXT  "Beş mimari sınırı tek ekranda toparlayalım."',
          ),
        );

  static const double _gap = 20;
  static const double _cardTitleSize = 32;
  static const double _cardLineSize = 27;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 5 / 5 · FLUTTER WEB 2026',
          title: 'Flutter Web --wasm: hype değil, gerçek ölçüm',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'JS / CANVASKIT (PROD)',
                        title: 'Konferans Wi-Fi için kazanan transfer',
                        talkTitleFontSize: _cardTitleSize,
                        talkBulletFontSize: _cardLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          'Derleme: 49,6 sn · main.dart.js 2,94 MiB ham',
                          'Gzip transfer: 902 KiB (tek JS paketi)',
                          'COOP/COEP header istemez; Konya 850 telefonda sıfır sorun.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: '--WASM / SKWASM (ÖLÇÜLDÜ)',
                        title: '0 paket engeli, ama transfer sürprizi',
                        talkTitleFontSize: _cardTitleSize,
                        talkBulletFontSize: _cardLineSize,
                        accentColor: DeckColors.googleYellow,
                        bullets: [
                          'Derleme: 64,2 sn · .wasm + .mjs 2,61 MiB ham (%11,3 küçük)',
                          'Gzip transfer: 984 KiB (+%9,1 daha ağır, metin sıkıştırma farkı)',
                          'Ek olarak 3,4 MiB skwasm.wasm + otomatik JS fallback.',
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              Row(
                children: [
                  Expanded(
                    child: StatChip(
                      value: '902 vs 984 KiB',
                      label: 'Gzip transfer (JS önde)',
                      accentColor: DeckColors.googleGreen,
                    ),
                  ),
                  SizedBox(width: _gap),
                  Expanded(
                    child: StatChip(
                      value: '-11,3% ham',
                      label: 'main.dart.wasm + .mjs',
                      accentColor: DeckColors.googleYellow,
                    ),
                  ),
                  SizedBox(width: _gap),
                  Expanded(
                    child: StatChip(
                      value: 'COOP / COEP',
                      label: 'Skwasm thread sınırı',
                      accentColor: DeckColors.googleRed,
                    ),
                  ),
                ],
              ),
              SizedBox(height: _gap),
              AdvancedNote(
                'Wasm kazancı JIT-siz başlatma ve kare kararlılığıdır, gzip ağ boyutu değil; hedef ağ ve CORS/Firestore topolojisine göre seçin',
              ),
            ],
          ),
        );
      },
    );
  }
}
