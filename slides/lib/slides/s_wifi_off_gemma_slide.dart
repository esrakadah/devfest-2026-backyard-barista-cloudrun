import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Live B-plan demo (`OFFLINE_MODE=true` + local Gemma 4 via Ollama) + 2026 hybrid deployment fork.
class WifiOffGemmaSlide extends FlutterDeckSlideWidget {
  const WifiOffGemmaSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/wifi-off-gemma',
            title: '19. Canlı B planı: Gemma 4 ve 2026 hibrit',
            speakerNotes: 'SAY\n'
                '- [2:10] Şimdi bulut bağlantısını koddan kapatıp B planını canlı deneyelim. Podyum tablosu kopmasın diye Wi-Fi açık kalıyor.\n'
                '- [ALT-TAB] `OFFLINE_MODE=true` çalışan sekmeye geçiyoruz. Tuzlu bir İzmir Bomba yollayalım. Bu kez istek internete hiç çıkmıyor; doğrudan bu bilgisayarın kendi içinde çalışan açık model Gemma 4 yanıt veriyor.\n'
                '- Küçük bir ayar farkı: `think: false` parametresiyle modelin uzun uzun düşünme adımını kapattık, böylece 60 saniye yerine 5-8 saniyede cevap dönüyor. Bakın altta "Yerel Gemma 4" rozeti çıktı.\n'
                '- [ALT-TAB ile dön] Peki gerçek bir üründe kullanıcının laptopunda Ollama kurulu olmayacak. 2026 üretim haritası orada ikiye ayrılıyor.\n'
                '- [ALTA İŞARET ET] İstemci tarafında modeli doğrudan telefonun içinde LiteRT-LM ile veya tarayıcıda WebGPU ile ekran kartını kullanarak çalıştırabiliyoruz.\n'
                '- Sunucu tarafında ise sadece istek geldikçe ayağa kalkan Cloud Run L4 GPU var; boşta dururken para yazmıyor.\n'
                'NEXT  "B planımız hazır. Peki aynı anda 850 kişi tek bir salon Wi-Fi ağına bağlanınca bizi nasıl bir sürpriz bekliyordu?"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 / 5 · CANLI GEMMA 4',
          title: 'Canlı B planı: Gemma 4 ve 2026 hibrit',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 7,
                child: DiagramPanel(
                  label: 'B PLANI · BULUT KAPALI',
                  tag: 'CANLI SEKME',
                  accentColor: DeckColors.googleYellow,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: DeckReveal(
                          delay: Duration(milliseconds: 100),
                          offset: Offset(DeckMotion.slideNudge, 0),
                          child: _DemoNode(
                            step: '1',
                            title: 'OFFLINE_MODE=true',
                            detail: 'Bulut kapalı, podyum açık',
                            color: DeckColors.googleRed,
                          ),
                        ),
                      ),
                      _HorizontalArrow(delay: Duration(milliseconds: 180)),
                      Expanded(
                        child: DeckReveal(
                          delay: Duration(milliseconds: 240),
                          offset: Offset(DeckMotion.slideNudge, 0),
                          child: _DemoNode(
                            step: '2',
                            title: 'gemma4:12b-it-qat',
                            detail: 'localhost:11434 · think: false',
                            color: DeckColors.googleYellow,
                          ),
                        ),
                      ),
                      _HorizontalArrow(delay: Duration(milliseconds: 320)),
                      Expanded(
                        child: DeckReveal(
                          delay: Duration(milliseconds: 380),
                          offset: Offset(DeckMotion.slideNudge, 0),
                          child: _DemoNode(
                            step: '3',
                            title: 'Rozet + 1 yıldız',
                            detail: '"Yerel Gemma 4 (çevrimdışı)"',
                            color: DeckColors.googleGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              DeckReveal(
                delay: Duration(milliseconds: 520),
                child: _CompactHybridFooter(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactHybridFooter extends StatelessWidget {
  const _CompactHybridFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.55), width: 1.5),
      ),
      child: const Row(
        children: [
          PillTag(label: '2026 PROD HARİTASI', color: DeckColors.googleGreen, icon: Icons.layers_rounded),
          SizedBox(width: 20),
          Expanded(
            child: Row(
              children: [
                Icon(Icons.phone_android_rounded, color: DeckColors.googleBlue, size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'İstemci: LiteRT-LM (E2B/E4B · 0,8-1,5 GB) & WebGPU',
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 18),
          Expanded(
            child: Row(
              children: [
                Icon(Icons.memory_rounded, color: DeckColors.googleGreen, size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Sunucu: Cloud Run L4 GPU (24 GB · vLLM · ~5 sn)',
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: 23,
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
  }
}

class _DemoNode extends StatelessWidget {
  const _DemoNode({required this.step, required this.title, required this.detail, required this.color});

  final String step;
  final String title;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeckBadge(label: 'ADIM $step', color: color),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 27,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 23,
              fontWeight: FontWeight.w600,
              color: DeckColors.offWhite,
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalArrow extends StatelessWidget {
  const _HorizontalArrow({required this.delay});

  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Center(
        child: DeckReveal(
          delay: delay,
          offset: const Offset(12, 0),
          child: const DeckFlowConnector(
            color: DeckColors.googleYellow,
          ),
        ),
      ),
    );
  }
}
