import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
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
            title: '20. Canlı B planı: Gemma 4 ve 2026 hibrit',
            speakerNotes: 'SAY\n'
                '- B planı canlı: `OFFLINE_MODE=true` sekmesine geçiyoruz; bulut çağrısı koddan kapalı ama Wi-Fi açık kalıyor, böylece podyum bağlantısı kopmuyor.\n'
                '- [ALT-TAB: OFFLINE_MODE=true sekmesinde Tuzlu İzmir Bomba gönder -> think: false ile 60 sn yerine ~5-8 sn sonucu göster -> ALT-TAB ile dön]\n'
                '- Gerçek 2026 ürün haritası: laptoptaki Ollama yalnızca sahne demosu; kullanıcı cihazında LiteRT-LM (E2B/E4B, 0,8-1,5 GB) ya da `@litert-lm/core` WebGPU, sunucuda ise scale-to-zero Cloud Run L4 GPU çalışır.\n'
                'NEXT  "İşte Konya\'da 850 kişiyi aynı Wi-Fi\'da görünce yakaladığımız sürpriz ve bugünkü oyunun arkasındaki Nginx kuralı:"',
          ),
        );

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return const SlideFrame(
          eyebrow: 'KURAL 4 · CANLI GEMMA 4 + 2026 HİBRİT',
          title: 'Canlı B planı: Gemma 4 ve 2026 hibrit',
          act: StoryAct.underTheHood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: DiagramPanel(
                  label: 'SAHNE DEMOSU · Wİ-Fİ AÇIK',
                  tag: 'CANLI SEKME',
                  accentColor: DeckColors.googleYellow,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _DemoNode(
                          step: '1',
                          title: 'OFFLINE_MODE=true',
                          detail: 'Bulut kapalı, podyum açık',
                          color: DeckColors.googleRed,
                        ),
                      ),
                      _HorizontalArrow(),
                      Expanded(
                        child: _DemoNode(
                          step: '2',
                          title: 'gemma4:12b-it-qat',
                          detail: 'localhost:11434 · think: false',
                          color: DeckColors.googleYellow,
                        ),
                      ),
                      _HorizontalArrow(),
                      Expanded(
                        child: _DemoNode(
                          step: '3',
                          title: 'Rozet + 1 yıldız',
                          detail: '"Yerel Gemma 4 (çevrimdışı)"',
                          color: DeckColors.googleGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 18),
              Expanded(
                flex: 5,
                child: DiagramPanel(
                  label: '2026 PROD HARİTASI',
                  tag: 'HİBRİT ÇIKARIM',
                  accentColor: DeckColors.googleGreen,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _DeploymentBranchCard(
                          badge: 'İSTEMCİ · CİHAZ ÜZERİNDE',
                          title: 'LiteRT-LM & WebGPU',
                          lines: [
                            'Mobil: E2B / E4B (0,8-1,5 GB)',
                            'Web: @litert-lm/core WebGPU',
                          ],
                          icon: Icons.phone_android_rounded,
                          color: DeckColors.googleBlue,
                        ),
                      ),
                      SizedBox(width: 18),
                      Expanded(
                        child: _DeploymentBranchCard(
                          badge: 'SUNUCU · SCALE-TO-ZERO GPU',
                          title: 'Cloud Run L4 GPU',
                          lines: [
                            '24 GB VRAM · vLLM batching',
                            '~5 sn soğuk açılış süresi',
                          ],
                          icon: Icons.memory_rounded,
                          color: DeckColors.googleGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
  const _HorizontalArrow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: Center(child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 32)),
    );
  }
}

class _DeploymentBranchCard extends StatelessWidget {
  const _DeploymentBranchCard({
    required this.badge,
    required this.title,
    required this.lines,
    required this.icon,
    required this.color,
  });

  final String badge;
  final String title;
  final List<String> lines;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              DeckBadge(label: badge, color: color),
              const Spacer(),
              Icon(icon, color: color, size: 34),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          const SizedBox(height: 10),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: const TextStyle(
                  fontFamily: DeckFonts.mono,
                  fontSize: 24,
                  color: DeckColors.offWhite,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
