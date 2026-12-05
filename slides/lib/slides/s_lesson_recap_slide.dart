import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/story_arc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Slide 23: photo-ready cheat sheet combining all 5 architectural rules with English search/agent keywords.
class LessonRecapSlide extends FlutterDeckSlideWidget {
  const LessonRecapSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/lesson-recap',
            title: '23. Beş kural, tek cevap',
            speakerNotes: 'SAY\n'
                '- [1:15] Bugün konuştuğumuz beş dersi tek ekranda topladım. Telefonları çıkarıp bu slaydın fotoğrafını çekebilirsiniz.\n'
                '- [SOLA İŞARET ET] Her dersin altında okuyabileceğiniz kaynaklar ve AI agentınıza doğrudan verebileceğiniz anahtar kelimeler yazıyor: OWASP Top 10 for LLM, BFF Pattern, Firebase AI Logic + App Check, Circuit Breaker, --wasm vs Gzip.\n'
                '- Bugün yapacağınız en pratik şey: bu fotoğrafı kendi yapay zeka agentınıza atıp "Bu beş kuralı benim projemde kontrol et ve eksikleri çıkar" demek.\n'
                '- [SAĞA İŞARET ET] Sağdaki QR kodda da oyunun açık kaynaklı tüm kodu duruyor.\n'
                "- [DURAKSA 2 sn] Oyundan önce tek bir soru sormuştuk: İzmir Bomba'daki tuzu kim yakalar?\n"
                '- Cevabımız net: şakayı model yazsın, kararı her zaman kodunuz versin.\n'
                'NEXT  "Şimdi söz verdiğimiz ödül zamanı, bakalım podyumda kimler var!"',
          ),
        );

  static const double _qrSize = 310;

  static const List<(int, String, String, Color)> _rules = [
    (
      1,
      'AI Sınırı: Ham prompt değil niyet yolla, şemayı kilitle',
      'BFF Pattern · OWASP LLM01 / LLM05 · responseSchema · Firebase AI Logic + App Check',
      DeckColors.googleRed,
    ),
    (
      2,
      'Async Durum: Geçersiz hali derletme, yazmaları birleştir',
      'Dart sealed class · const canonicalization · identical() · Write Coalescing · Idempotency',
      DeckColors.googleBlue,
    ),
    (
      3,
      'Girişsiz Güvenlik: Sunucu saatine güven, admini dışarı kapat',
      'Firestore Rules (request.time) · Loopback Sidecar (127.0.0.1) · Workload Identity',
      DeckColors.googleGreen,
    ),
    (
      4,
      'Kalabalık Dayanıklılığı: Sigorta koy, yerel yedek ve kova kur',
      'Circuit Breaker · Gemma 4 / LiteRT-LM · Nginx Shared Rate Limit (NAT)',
      DeckColors.googleYellow,
    ),
    (
      5,
      'Ekonomi ve Ağ: Düşünme tokenini kıs, ölçmeden bayrak açma',
      'thinkingLevel: MINIMAL · Context Cache Threshold · Flutter Web --wasm vs Gzip + COOP/COEP',
      DeckColors.halftoneBlue,
    ),
  ];

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        return SlideFrame(
          eyebrow: 'FOTOĞRAF ANI · 5 KURAL + AGENT ANAHTAR KELİMELERİ',
          title: 'Beş kural, tek cevap',
          act: StoryAct.buildAndShip,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < _rules.length; index++) ...[
                      Expanded(
                        child: DeckReveal(
                          delay: Duration(milliseconds: 60 + index * 65),
                          offset: const Offset(18, 0),
                          child: _RecapRow(rule: _rules[index]),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 4),
                    DeckReveal(
                      delay: const Duration(milliseconds: 480),
                      initialScale: 0.97,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        decoration: BoxDecoration(
                          color: DeckColors.googleYellow.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: DeckColors.googleYellow, width: 2.2),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.auto_awesome_rounded, color: DeckColors.googleYellow, size: 32),
                            SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Şakayı model yazar, kararı kodunuz verir.',
                                style: TextStyle(
                                  fontFamily: DeckFonts.sans,
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: DeckColors.googleYellow,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DeckReveal(
                      delay: Duration(milliseconds: 200),
                      initialScale: 0.95,
                      child: QrCodeCard(
                        assetPath: 'assets/images/starter_repo_qr.png',
                        caption: 'Açık kaynak repo',
                        url: 'github.com/esrakadah/devfest-2026-backyard-barista-cloudrun',
                        size: _qrSize,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DeckReveal(
                      delay: const Duration(milliseconds: 340),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: DeckColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.7), width: 1.8),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.camera_alt_rounded, color: DeckColors.googleBlue, size: 24),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    "FOTOĞRAF ÇEK · AGENT'A VER",
                                    style: TextStyle(
                                      fontFamily: DeckFonts.mono,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: DeckColors.googleBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '"Bu 5 mimari kuralı kendi projemde kontrol et, eksikleri ve dokümanları çıkar."',
                              style: TextStyle(
                                fontFamily: DeckFonts.sans,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                                color: DeckColors.offWhite,
                              ),
                            ),
                          ],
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

class _RecapRow extends StatelessWidget {
  const _RecapRow({required this.rule});

  final (int, String, String, Color) rule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rule.$4.withValues(alpha: 0.48), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: rule.$4, shape: BoxShape.circle),
            child: Text(
              '${rule.$1}',
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: DeckColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rule.$2,
                    style: const TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rule.$3,
                    style: TextStyle(
                      fontFamily: DeckFonts.mono,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: rule.$4,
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
