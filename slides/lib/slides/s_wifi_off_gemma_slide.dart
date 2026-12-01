import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Live B-plan demo (`OFFLINE_MODE=true` + local Gemma 4 via Ollama) + 2026 production hybrid map
/// (LiteRT-LM on-device/WebGPU vs Cloud Run L4 GPU sidecar).
class WifiOffGemmaSlide extends FlutterDeckSlideWidget {
  const WifiOffGemmaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/wifi-off-gemma',
            title: '20. Kural 4, canlı: yerel Gemma 4 ve 2026 hibrit harita',
            speakerNotes: 'SAY\n'
                '- B planı canlı: `OFFLINE_MODE=true` sekmesine geçiyoruz; bulut çağrısı koddan kapalı ama Wi-Fi açık kalıyor, böylece podyum bağlantısı kopmuyor.\n'
                '- Tuzlu İzmir Bomba gönderiyorum: 5-8 saniye içinde bu laptoptaki `gemma4:12b-it-qat` yanıt veriyor ve rozette "Yerel Gemma 4 (çevrimdışı)" yazıyor.\n'
                '- Gerçek 2026 ürün haritası: laptoptaki Ollama yalnızca sahne demosu; kullanıcı telefonunda ya LiteRT-LM (`.litertlm`, E2B/E4B, 0,8-1,5 GB veya tarayıcıda `@litert-lm/core` WebGPU) ya da sunucuda scale-to-zero Cloud Run L4 GPU (vLLM continuous batching) çalışır.\n'
                'NEXT  "Peki bugün sizin telefonlarınız canlıda hangi yük testinden geçti?"',
          ),
        );

  static const double _gap = 18;
  static const double _stepTitleSize = 32;
  static const double _stepLineSize = 27;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 · CANLI GEMMA 4 + 2026 HİBRİT',
          title: 'Bulut kapalı: laptoptan canlı Gemma 4 ve 2026 prod haritası',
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
                        badge: 'ADIM 1 · SAHNE DEMOSU',
                        title: 'OFFLINE_MODE=true sekmesi',
                        talkTitleFontSize: _stepTitleSize,
                        talkBulletFontSize: _stepLineSize,
                        accentColor: DeckColors.googleRed,
                        bullets: ['Bulut BFF kodda kapalı.', 'Wi-Fi açık kalır, Firestore podyum kopmaz.'],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'ADIM 2 · YEREL ÇIKARIM',
                        title: isIzmirDeck ? 'Tuzlu İzmir Bomba + rozet' : 'Tuzlu tepsi + rozet',
                        talkTitleFontSize: _stepTitleSize,
                        talkBulletFontSize: _stepLineSize,
                        accentColor: DeckColors.googleYellow,
                        bullets: [
                          'gemma4:12b-it-qat · think: false (5,0-8,4 sn).',
                          '"Yerel Gemma 4 (çevrimdışı)" + 1 yıldız guard.',
                        ],
                      ),
                    ),
                    SizedBox(width: _gap),
                    Expanded(
                      child: DeckFeatureCard(
                        badge: 'ADIM 3 · 2026 PROD YOLU',
                        title: 'LiteRT-LM & Cloud Run GPU',
                        talkTitleFontSize: _stepTitleSize,
                        talkBulletFontSize: _stepLineSize,
                        accentColor: DeckColors.googleGreen,
                        bullets: [
                          'İstemci: LiteRT-LM (E2B/E4B, 0,8-1,5 GB) + WebGPU.',
                          'Sunucu: Cloud Run L4 GPU (24 GB VRAM, ~5 sn açılış, vLLM continuous batching).',
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: _gap),
              AdvancedNote(
                'yerel Ollama yalnızca konuşmacı laptopunda localhost:11434 üzerinde yaşar; gerçek mobilde .litertlm veya Cloud Run L4 GPU sidecar kullanılır',
              ),
            ],
          ),
        );
      },
    );
  }
}
