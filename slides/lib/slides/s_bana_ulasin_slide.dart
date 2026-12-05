import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_backdrop.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

class BanaUlasinSlide extends FlutterDeckSlideWidget {
  const BanaUlasinSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/bana-ulasin',
            title: isTurkishDeck ? '25. Bana ulaşın' : '16. Find me',
            footer: FlutterDeckFooterConfiguration(showFooter: false),
            speakerNotes: isTurkishDeck
                ? 'SAY\n'
                    '- [7:00] (0:30 kapanış + 6:30 Q&A) Kapanış cümlemizi tekrar bırakıyorum: şakayı model yazsın, kararı kodunuz versin.\n'
                    '- Bu arada küçük bir itiraf: az önce oynadığınız 60fps oyun Flame ve Lottie animasyonlarıyla yazıldı. Ama sadece oyun değil, 40 dakikadır izlediğiniz bu sunumun kendisi, canlı skor tablosu ve konfetili podyum dahil hepsi flutter_deck ile baştan sona Flutter; PowerPoint ya da Keynote yok!\n'
                    '- [SAĞA İŞARET ET] Bugünkü slaytlar, açık kaynak kod ve yazılarım `esratech.com` QR kodunda.\n'
                    '- [SOLA İŞARET ET] Diğer tüm sosyal bağlantılarım için de `g.dev/esra` adresine bakabilirsiniz.\n'
                    '- ${isIzmirDeck ? "Dinlediğiniz için çok teşekkürler İzmir! Şimdi sorularınızı alabilirim." : "Çok teşekkürler Konya! Fuayede görüşürüz, sorularınızı alabilirim."}\n'
                    'NEXT  "Q&A boyunca bu slaytta kal (demo yedeği gerekirse B tuşu)."'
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
                  const DeckReveal(
                    delay: Duration(milliseconds: 60),
                    child: Text(
                      isTurkishDeck ? 'Bana ulaşın' : 'Find me',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.display,
                        fontSize: DeckTypeScale.header,
                        fontWeight: _headingWeight,
                        color: DeckColors.onGround,
                      ),
                    ),
                  ),
                  const SizedBox(height: isKonyaTheme ? 14 : 40),
                  if (isKonyaTheme) ...[
                    const DeckReveal(
                      delay: Duration(milliseconds: 110),
                      child: KonyaOrnament(height: 54),
                    ),
                    const SizedBox(height: 14),
                  ],
                  DeckReveal(
                    delay: const Duration(milliseconds: 160),
                    initialScale: 0.95,
                    child: DecoratedBox(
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
                  ),
                  if (isTurkishDeck) ...[
                    const SizedBox(height: isKonyaTheme ? 22 : 32),
                    const DeckReveal(
                      delay: Duration(milliseconds: 260),
                      child: Text(
                        'Şakayı model yazsın, kararı kodunuz versin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: DeckFonts.display,
                          fontSize: DeckTypeScale.title,
                          fontWeight: _quoteWeight,
                          color: DeckColors.onGroundAccent,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: isKonyaTheme ? 22 : 32),
                  const DeckReveal(
                    delay: Duration(milliseconds: 340),
                    child: Text(
                      isTurkishDeck ? (isIzmirDeck ? 'Teşekkürler İzmir!' : 'Teşekkürler Konya!') : 'Thank you!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.display,
                        fontSize: DeckTypeScale.header,
                        fontWeight: _headingWeight,
                        color: DeckColors.onGround,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const DeckReveal(
                    delay: Duration(milliseconds: 410),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isTurkishDeck
                              ? (isIzmirDeck
                                  ? 'g.dev/esra · esratech.com · GitHub · LinkedIn · @esrakadah'
                                  : 'esratech.com · GitHub · LinkedIn · @esrakadah')
                              : 'esratech.com · GitHub · LinkedIn · @esrakadah',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: DeckFonts.mono,
                            fontSize: DeckTypeScale.bodyMedium,
                            color: DeckColors.subtitleAccent,
                          ),
                        ),
                        if (!isTurkishDeck) ...[
                          SizedBox(height: 12),
                          Text(
                            'Slides & Repo: github.com/esrakadah/devfest-2026-backyard-barista-cloudrun',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: DeckFonts.mono,
                              fontSize: DeckTypeScale.bodySmall,
                              color: DeckColors.offWhite,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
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
                const DeckReveal(
                  delay: Duration(milliseconds: 60),
                  child: Text(
                    'Şakayı model yazsın, kararı kodunuz versin.',
                    style: TextStyle(
                      fontFamily: DeckFonts.display,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.googleYellow,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const DeckReveal(
                  delay: Duration(milliseconds: 140),
                  child: Text(
                    'Teşekkürler İzmir · Sorularınız?',
                    style: TextStyle(
                      fontFamily: DeckFonts.display,
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                DeckReveal(
                  delay: const Duration(milliseconds: 240),
                  child: _IzmirLinkCard(
                    url: 'g.dev/esra',
                    subtitle: 'GDE profili ve tüm linkler',
                    color: DeckColors.googleBlue,
                    trailingLogo: Container(
                      width: 296,
                      height: 76,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1F1F),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DeckColors.outline),
                      ),
                      child: Image.asset(
                        'assets/images/google_builders_hub_logo.png',
                        width: 260,
                        fit: BoxFit.contain,
                        semanticLabel: 'Google Builders Hub logosu',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DeckReveal(
                  delay: const Duration(milliseconds: 330),
                  child: _IzmirLinkCard(
                    url: 'esratech.com',
                    subtitle: 'Yazılar, projeler ve iletişim',
                    color: DeckColors.googleYellow,
                    trailingLogo: Container(
                      width: 296,
                      height: 76,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1F1F),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DeckColors.outline),
                      ),
                      child: Image.asset(
                        'assets/images/gde_lockup_dark.png',
                        width: 260,
                        fit: BoxFit.contain,
                        semanticLabel: 'Google Developer Experts logosu',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const DeckReveal(
                  delay: Duration(milliseconds: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Esra Kadah · @esrakadah · Flutter & Dart GDE\nDevFest İzmir 2026',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: DeckTypeScale.bodyMedium,
                          color: DeckColors.mutedText,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Flutteristas · Flutter Berlin · Flutter Community AI Circle · GDG Cloud Berlin',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: DeckTypeScale.bodySmall,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.googleBlue,
                        ),
                      ),
                      SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          PillTag(
                            label: 'Oyun: Flame + Lottie',
                            color: DeckColors.googleGreen,
                            icon: Icons.sports_esports_rounded,
                          ),
                          PillTag(
                            label: 'Sunum + Podyum: flutter_deck',
                            icon: Icons.slideshow_rounded,
                          ),
                          PillTag(
                            label: '100% Flutter Web',
                            color: DeckColors.googleYellow,
                            icon: Icons.flutter_dash_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
          Expanded(
            flex: 4,
            child: Center(
              child: DeckReveal(
                delay: const Duration(milliseconds: 200),
                initialScale: 0.95,
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: DeckColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.65), width: 2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                        child: Image.asset(
                          'assets/images/esratech_qr.png',
                          height: 390,
                          filterQuality: FilterQuality.none,
                          semanticLabel: 'esratech.com için QR kod',
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'esratech.com',
                        style: TextStyle(
                          fontFamily: DeckFonts.mono,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.googleYellow,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Slaytlar, makaleler ve tüm bağlantılar',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: DeckColors.offWhite,
                        ),
                      ),
                    ],
                  ),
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
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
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
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    url,
                    style:
                        TextStyle(fontFamily: DeckFonts.mono, fontSize: 44, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: 28,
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
