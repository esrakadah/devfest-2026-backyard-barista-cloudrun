import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_visuals.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Lesson 5, engineering benchmark slide: grouped JS/CanvasKit vs --wasm chart + 3 enlarged decision chips.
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

  static const double _gap = 18;

  static const List<WasmMetricRowData> _rows = [
    WasmMetricRowData(
      label: 'Derleme',
      jsLabel: '49,6 sn',
      wasmLabel: '64,2 sn',
      jsRatio: 49.6 / 65,
      wasmRatio: 64.2 / 65,
      deltaTag: '+%29,4 süre',
      deltaColor: DeckColors.googleYellow,
    ),
    WasmMetricRowData(
      label: 'Ham Paket',
      jsLabel: '2,94 MiB',
      wasmLabel: '2,61 MiB',
      jsRatio: 2.94 / 3.1,
      wasmRatio: 2.61 / 3.1,
      deltaTag: '-%11,3 ham',
      deltaColor: DeckColors.googleGreen,
    ),
    WasmMetricRowData(
      label: 'Gzip Transfer',
      jsLabel: '902 KiB',
      wasmLabel: '984 KiB',
      jsRatio: 902 / 1000,
      wasmRatio: 984 / 1000,
      deltaTag: '+%9,1 · JS önde',
      deltaColor: DeckColors.googleRed,
    ),
    WasmMetricRowData(
      label: 'Skwasm + Yedek',
      jsLabel: '0 ek',
      wasmLabel: '+3,4 MiB',
      jsRatio: 0.02,
      wasmRatio: 0.9,
      deltaTag: 'COOP / COEP şart',
      deltaColor: DeckColors.googleRed,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'KURAL 5 / 5 · AĞ EKONOMİSİ (2/2)',
          title: 'Flutter Web --wasm: gerçek ölçüm',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: WasmBenchmarkBarChart(rows: _rows)),
              const SizedBox(height: _gap),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                decoration: BoxDecoration(
                  color: DeckColors.googleGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.65), width: 1.6),
                ),
                child: const Row(
                  children: [
                    PillTag(label: 'KARAR', color: DeckColors.googleGreen, icon: Icons.check_circle_rounded),
                    SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        "Konferans Wi-Fi'ında JS/CanvasKit seçtik (902 vs 984 KiB gzip, 0 COOP/COEP riski). Ölçmeden flag açma.",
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
              ),
            ],
          ),
        );
      },
    );
  }
}
