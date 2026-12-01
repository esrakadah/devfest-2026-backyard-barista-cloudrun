import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

class BanaUlasinSlide extends FlutterDeckSlideWidget {
  const BanaUlasinSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/bana-ulasin',
            title: isTurkishDeck ? '26. Bana ulaşın' : '16. Find me',
            footer: FlutterDeckFooterConfiguration(showFooter: false),
            speakerNotes: isTurkishDeck
                ? 'SAY\n'
                    '- Şakayı model yazsın, kararı kodunuz versin.\n'
                    '- ${isIzmirDeck ? "Tüm yazılarım, açık kaynak repo ve iletişim kanallarım g.dev/esra ile esratech.com üzerinde. Altı dakikamız var, sorularınızı alabilirim. Çok teşekkürler İzmir!" : "Yazılarım, kodlarım ve iletişim bilgilerim ekrandaki QR kodda, esratech.com ve g.dev/esra adresinde. Hemen dışarıda, fuayede olacağım; gelin tanışalım. Çok teşekkürler Konya!"}\n'
                    'NEXT  "Son ana slayt (yedek slayt: /demo-hiccup)."'
                : 'BEAT  Closing.\n'
                    'SAY   "My articles and how to reach me are behind this QR code. Thank you!"\n'
                    'HOLD  Leave this slide on screen after the questions.\n'
                    'NEXT  Last slide.',
          ),
        );

  static const double _qrHeight = isKonyaTheme ? 360 : 440;
  static const double _konyaBottomPadding = 170;
  static const FontWeight _headingWeight = isKonyaTheme ? FontWeight.w400 : FontWeight.w800;
  static const FontWeight _quoteWeight = isKonyaTheme ? FontWeight.w400 : FontWeight.w700;
  static const double _qrPadding = 24;

  @override
  FlutterDeckSlide build(BuildContext context) {
    if (isTurkishDeck && isIzmirDeck) {
      return FlutterDeckSlide.blank(builder: (context) => const _IzmirClosingLayout());
    }
    return FlutterDeckSlide.blank(
      builder: (context) => Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          if (isCandleTheme) const Positioned(left: 60, right: 60, top: 34, child: CandleRow(clearCenter: true)),
          Padding(
            padding: isKonyaTheme ? const EdgeInsets.only(bottom: _konyaBottomPadding) : EdgeInsets.zero,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    isTurkishDeck ? 'Bana ulaşın' : 'Find me',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: DeckFonts.display,
                      fontSize: DeckTypeScale.header,
                      fontWeight: _headingWeight,
                      color: DeckColors.onGround,
                    ),
                  ),
                  const SizedBox(height: isKonyaTheme ? 14 : 40),
                  if (isKonyaTheme) ...[const KonyaOrnament(height: 54), const SizedBox(height: 14)],
                  DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(_qrPadding),
                      child: Image.asset(
                        'assets/images/esratech_qr.png',
                        height: _qrHeight,
                        filterQuality: FilterQuality.none,
                        semanticLabel: isTurkishDeck ? 'esratech.com için QR kod' : 'QR code for esratech.com',
                      ),
                    ),
                  ),
                  if (isTurkishDeck) ...[
                    const SizedBox(height: isKonyaTheme ? 22 : 32),
                    const Text(
                      'Şakayı model yazsın, kararı kodunuz versin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.display,
                        fontSize: DeckTypeScale.title,
                        fontWeight: _quoteWeight,
                        color: DeckColors.onGroundAccent,
                      ),
                    ),
                  ],
                  const SizedBox(height: isKonyaTheme ? 22 : 32),
                  const Text(
                    isTurkishDeck ? (isIzmirDeck ? 'Teşekkürler İzmir!' : 'Teşekkürler Konya!') : 'Thank you!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: DeckFonts.display,
                      fontSize: DeckTypeScale.header,
                      fontWeight: _headingWeight,
                      color: DeckColors.onGround,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    isTurkishDeck
                        ? (isIzmirDeck
                            ? 'Esra Kadah · esratech.com · g.dev/esra · @esrakadah · DevFest İzmir 2026'
                            : 'Esra Kadah · esratech.com · g.dev/esra · @esrakadah · Flutter & Dart GDE, kendi görüşlerim')
                        : 'esratech.com · g.dev/esra · @esrakadah',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: DeckTypeScale.bodyLarge,
                      color: DeckColors.onGroundMuted,
                    ),
                  ),
                  if (isTurkishDeck) ...[
                    const SizedBox(height: 6),
                    const Text(
                      'Flutteristas · Flutter Berlin · Flutter Community AI Circle · GDG Cloud Berlin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: DeckTypeScale.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.onGroundMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IzmirClosingLayout extends StatelessWidget {
  const _IzmirClosingLayout();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(80, 44, 80, 44),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Şakayı model yazsın, kararı kodunuz versin.',
                  style: TextStyle(
                    fontFamily: DeckFonts.display,
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.googleYellow,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Teşekkürler İzmir · Sorularınız?',
                  style: TextStyle(
                    fontFamily: DeckFonts.display,
                    fontSize: 64,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    color: DeckColors.offWhite,
                  ),
                ),
                const SizedBox(height: 28),
                _IzmirLinkCard(
                  url: 'g.dev/esra',
                  subtitle: 'GDE profili ve tüm linkler',
                  color: DeckColors.googleBlue,
                  trailingLogo: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F1F1F),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: DeckColors.outline),
                    ),
                    child: Image.asset(
                      'assets/images/google_builders_hub_logo.png',
                      height: 32,
                      fit: BoxFit.contain,
                      semanticLabel: 'Google Builders Hub logosu',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _IzmirLinkCard(
                  url: 'esratech.com',
                  subtitle: 'Yazılar, projeler ve iletişim',
                  color: DeckColors.googleYellow,
                  trailingLogo: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/gde_2026_card_badge.png',
                      height: 68,
                      fit: BoxFit.contain,
                      semanticLabel: 'Google Developer Experts 2026 Dart-Flutter rozeti',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Image.asset(
                        'assets/images/esratech_qr.png',
                        height: 168,
                        filterQuality: FilterQuality.none,
                        semanticLabel: 'esratech.com için QR kod',
                      ),
                    ),
                    const SizedBox(width: 24),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'esratech.com QR',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: DeckTypeScale.bodyLarge,
                              fontWeight: FontWeight.w700,
                              color: DeckColors.offWhite,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Esra Kadah · @esrakadah · Flutter & Dart GDE\nKendi görüşlerim · DevFest İzmir 2026',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: DeckTypeScale.bodyMedium,
                              color: DeckColors.mutedText,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Flutteristas · Flutter Berlin · Flutter Community AI Circle · GDG Cloud Berlin',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: DeckTypeScale.bodySmall,
                              fontWeight: FontWeight.w700,
                              color: DeckColors.googleBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
          Expanded(
            flex: 4,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.45), width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/gdev_esra_profile.png',
                  height: 760,
                  fit: BoxFit.contain,
                  semanticLabel: 'g.dev/esra profil ekran görüntüsü',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IzmirLinkCard extends StatelessWidget {
  const _IzmirLinkCard({
    required this.url,
    required this.subtitle,
    required this.color,
    required this.trailingLogo,
  });

  final String url;
  final String subtitle;
  final Color color;
  final Widget trailingLogo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.65), width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  url,
                  style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 32, fontWeight: FontWeight.w800, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: DeckTypeScale.bodyMedium,
                    color: DeckColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          trailingLogo,
        ],
      ),
    );
  }
}
