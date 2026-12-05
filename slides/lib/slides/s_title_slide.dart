import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_backdrop.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

class TitleSlide extends FlutterDeckSlideWidget {
  const TitleSlide({super.key})
      : super(
          configuration: const FlutterDeckSlideConfiguration(
            route: '/title',
            title: isTurkishDeck ? "1. Cloud Run'da Backyard Barista" : '1. Backyard Barista on Cloud Run',
            speakerNotes: isTurkishDeck
                ? (isIzmirDeck
                    ? 'SAY\n'
                        "- [0:40] Merhaba İzmir! [DURAKSA 2 sn] Ben Esra Kadah, Berlin'den geliyorum.\n"
                        '- Bugün Flutter ve Gemini ile yazdığımız canlı AI kafe oyununu birlikte açacağız: prototip kolay, asıl mesele üretime çıkınca başlıyor.\n'
                        '- Birazdan telefonlarınızla sahnede oynayacağız, sonra kodu açıp gerçek trafikten çıkardığım beş mimari dersi konuşacağız.\n'
                        'NEXT  "Önce yirmi saniye: kim konuşuyor?"'
                    : 'SAY\n'
                        '- Merhaba Konya, hoş geldiniz! Ben Esra Kadah.\n'
                        '- Bugün başlıkta "yap ve canlıya al" yazıyor ama işin sırrı orada bitmiyor: AI araçlarıyla oyunu yazdım, testler yeşildi, yine de canlıda beş gerçek hata buldum.\n'
                        '- Birazdan telefonlarınızla birlikte oynayacağız, sonra kodu açıp o hatalardan çıkardığım beş kuralı konuşacağız.\n'
                        'NEXT  "Önce yirmi saniye: kim konuşuyor?"')
                : 'BEAT  [00:00 - 02:00] Enerjik Açılış ve Sözleşme. Salonu selamla, iki cümlelik GDE girişini yap ve herkesin bugün çalışan bir oyunla çıkacağını ilan et.\n'
                    'SAY   "Ben Esra Kadah, Berlin\'de Antigua Mobile\'da Tech Lead, Senior Flutter ve AI Engineer olarak çalışıyorum ve Flutter ile Dart alanında Google Developer Expert\'im. Önümüzdeki oturumda size sadece slayt göstermeyeceğim: Google AI Studio, Antigravity ve Flutter ile çok oyunculu bir AI kafe oyununu Google Cloud Run üzerinde canlıya alacağız ve gerçek rakamları konuşacağız. Söyleyeceklerim kendi görüşlerim, Google adına konuşmuyorum."\n'
                    'HOLD  İlk iki cümleyi ekrana bakmadan, doğrudan salonun gözlerinin içine bakarak söyle. "Google adına değil, sahadaki bir mühendis olarak" vurgusunu net tut.\n'
                    'NEXT  "Ama önce sizinle küçük bir oyun oynayalım."',
            footer: FlutterDeckFooterConfiguration(showFooter: false),
          ),
        );

  static const double _outerHorizontalPadding = 80;
  static const double _outerVerticalPadding = 44;
  static const double _gap = 16;
  static const double _largeGap = 24;
  static const double _badgeSpacing = 12;
  static const double _photoSize = 248;
  static const double _photoRadius = 20;
  static const double _portraitSize = 256;
  static const double _candleTitleSize = 100;
  static const double _konyaTitleSize = 104;
  static const double _konyaContentBottom = 372;
  static const double _konyaHeroSize = 300;
  static const double _konyaHeroLeft = 990;
  static const double _konyaHeroTop = 96;

  @override
  FlutterDeckSlide build(BuildContext context) {
    return FlutterDeckSlide.blank(
      builder: (context) {
        if (isTurkishDeck && isIzmirDeck) {
          return const _IzmirCoverLayout();
        }
        final textTheme = FlutterDeckTheme.of(context).textTheme;
        final content = Padding(
          padding: const EdgeInsets.fromLTRB(
            _outerHorizontalPadding,
            _outerVerticalPadding,
            _outerHorizontalPadding,
            isKonyaTheme ? _konyaContentBottom : _outerVerticalPadding,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isCandleTheme) const SizedBox(height: 150),
                    const DeckReveal(
                      offset: Offset(0, -14),
                      child: Wrap(
                        spacing: _badgeSpacing,
                        runSpacing: _badgeSpacing,
                        children: isTurkishDeck
                            ? <Widget>[
                                DeckBadge(
                                  label: isIzmirDeck ? 'DEVFEST İZMİR 2026' : 'DEVFEST KONYA 2026',
                                  color: DeckColors.googleRed,
                                  icon: Icons.location_on,
                                ),
                                DeckBadge(
                                  label: isIzmirDeck ? '5 ARALIK · KONUŞMA' : '21 KASIM · ANA SALON · 30 DK',
                                  icon: Icons.mic,
                                ),
                              ]
                            : <Widget>[
                                DeckBadge(label: 'EN · Berlin · 14 Nov', icon: Icons.location_on),
                                DeckBadge(
                                  label: 'TR · Gaziantep · 15 Nov',
                                  color: DeckColors.googleRed,
                                  icon: Icons.location_on,
                                ),
                                DeckBadge(
                                  label: 'TR · Adana · 11 Dec',
                                  color: DeckColors.googleGreen,
                                  icon: Icons.location_on,
                                ),
                                DeckBadge(
                                  label: 'TR · Istanbul · 19 Dec',
                                  color: DeckColors.halftoneBlue,
                                  icon: Icons.location_on,
                                ),
                              ],
                      ),
                    ),
                    const SizedBox(height: _largeGap),
                    DeckReveal(
                      delay: const Duration(milliseconds: 90),
                      offset: const Offset(0, 22),
                      child: Text(
                        isTurkishDeck ? 'Backyard Barista\non Cloud Run' : 'Backyard Barista on Cloud Run',
                        style: isWizardEdition
                            ? textTheme.display.copyWith(
                                fontSize: isKonyaTheme ? _konyaTitleSize : _candleTitleSize,
                                color: DeckColors.onGround,
                              )
                            : textTheme.display,
                      ),
                    ),
                    if (isWizardEdition) ...[
                      const SizedBox(height: _gap),
                      const DeckReveal(
                        delay: Duration(milliseconds: 150),
                        child: HouseFlourish(width: 560),
                      ),
                    ],
                    const SizedBox(height: _gap),
                    DeckReveal(
                      delay: const Duration(milliseconds: 180),
                      child: Text(
                        isTurkishDeck
                            ? 'AI Studio, Antigravity ve Flutter ile çok oyunculu AI kafe oyunu yap ve canlıya al'
                            : 'Build & Ship a Multiplayer AI Cafe Game with AI Studio, Antigravity & Flutter',
                        style: textTheme.subtitle.copyWith(color: DeckColors.onGround),
                      ),
                    ),
                    const SizedBox(height: _gap),
                    DeckReveal(
                      delay: const Duration(milliseconds: 240),
                      child: Text(
                        isTurkishDeck
                            ? 'Tatlı mı, tuzlu mu? Kararı Gemini mi verecek?'
                            : 'TR: AI Studio, Antigravity ve Flutter ile Kendi AI Kafe Oyununu Canlıya Al (Tatlı mı Tuzlu mu?)',
                        style: textTheme.bodyLarge.copyWith(color: DeckColors.onGroundAccent),
                      ),
                    ),
                    if (!isTurkishDeck) const SizedBox(height: _largeGap),
                    if (!isTurkishDeck)
                      const DeckReveal(
                        delay: Duration(milliseconds: 300),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            StatChip(
                              value: isTurkishDeck ? '53,81 ms' : '53.81 ms',
                              label: isTurkishDeck ? 'STATİK SAYFA P50 · ÖLÇÜLDÜ' : 'Static Page p50 Warm',
                              accentColor: DeckColors.googleGreen,
                            ),
                            StatChip(
                              value: '~270 token',
                              label: isTurkishDeck ? 'SİPARİŞ BAŞINA 1 JSON ÇAĞRISI' : '1 JSON Call / Order',
                            ),
                            StatChip(
                              value: isTurkishDeck ? '60fps hedefi + NFC' : '60fps + NFC',
                              label: isTurkishDeck ? 'FLAME 3 ŞERİT · NDEFREADER' : 'Flame 3-Lane · NDEFReader',
                              accentColor: DeckColors.googleYellow,
                            ),
                            StatChip(
                              value: isTurkishDeck ? '5 şehir sürümü' : '4 City Editions',
                              label: isTurkishDeck ? '3 KATMANLI YAPILANDIRMA' : 'Remote Config + GDE Tour',
                              accentColor: DeckColors.halftonePink,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: _gap),
                    const DeckReveal(
                      delay: Duration(milliseconds: 360),
                      child: DeckCard(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        backgroundColor: DeckColors.surfaceInset,
                        borderColor: DeckColors.outlineLight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTurkishDeck
                                  ? 'Açık kaynak kod ve slaytlar: github.com/esrakadah/devfest-2026-backyard-barista-cloudrun'
                                  : 'Starter Repo & Prompts: github.com/esrakadah/devfest-2026-backyard-barista-cloudrun',
                              style: TextStyle(
                                fontFamily: DeckFonts.mono,
                                fontSize: DeckTypeScale.code,
                                fontWeight: FontWeight.w700,
                                color: DeckColors.offWhite,
                              ),
                            ),
                            if (!isTurkishDeck) SizedBox(height: 6),
                            if (!isTurkishDeck)
                              Text(
                                'Topics: ai/ai-dev-tools/ai-studio · cloud/serverless-containers/cloud-run · firebase/monitoring/remote-config',
                                style: TextStyle(
                                  fontFamily: DeckFonts.mono,
                                  fontSize: DeckTypeScale.bodySmall,
                                  color: DeckColors.halftoneBlue,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 36),
              Expanded(
                flex: 3,
                child: DeckReveal(
                  delay: const Duration(milliseconds: 160),
                  initialScale: 0.95,
                  child: DeckCard(
                    backgroundColor: DeckColors.surfaceElevated,
                    borderColor: DeckColors.outlineLight,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isWizardEdition)
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const ShapeDecoration(
                              color: DeckColors.gold,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(_portraitSize),
                                  bottom: Radius.circular(8),
                                ),
                              ),
                            ),
                            child: ClipPath(
                              clipper: const ArchClipper(),
                              child: ColoredBox(
                                color: DeckColors.surfaceInset,
                                child: Image.asset(
                                  'assets/images/esra.png',
                                  width: _portraitSize,
                                  height: _portraitSize,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: DeckColors.surfaceInset,
                              borderRadius: BorderRadius.circular(_photoRadius),
                              border: Border.all(color: DeckColors.outlineLight, width: 1.5),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(_photoRadius - 1),
                              child: Image.asset(
                                'assets/images/esra.png',
                                width: _photoSize,
                                height: _photoSize,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        const SizedBox(height: _gap),
                        Text('Esra Kadah', style: textTheme.title),
                        const SizedBox(height: 6),
                        Text(
                          'Tech Lead, Senior Flutter & AI Engineer · Antigua Mobile Berlin',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall.copyWith(color: DeckColors.offWhite),
                        ),
                        const SizedBox(height: 16),
                        const GdeBadgeStrip(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        if (isKonyaTheme) {
          return Stack(
            children: [
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: KonyaSkyline(height: KonyaSkyline.tallHeight, groundLine: false),
              ),
              Positioned(
                left: _konyaHeroLeft,
                top: _konyaHeroTop,
                child: DeckReveal(
                  delay: const Duration(milliseconds: 160),
                  initialScale: 0.95,
                  child: Image.asset(KonyaArt.hero, height: _konyaHeroSize, excludeFromSemantics: true),
                ),
              ),
              content,
            ],
          );
        }
        if (!isCandleTheme) return content;
        return Stack(
          children: [
            const Positioned(left: 60, right: 60, top: 34, child: CandleRow()),
            content,
          ],
        );
      },
    );
  }
}

class _IzmirCoverLayout extends StatelessWidget {
  const _IzmirCoverLayout();

  static const double _horizontalPadding = 88;
  static const double _leftMaxWidth = 740;
  static const double _columnGap = 340;
  static const double _photoSize = 440;
  static const double _photoRadius = 40;
  static const double _badgeGap = 20;
  static const double _bioNameSize = 36;
  static const double _bioLineGap = 8;
  static const double _bioTitleSize = 25;
  static const double _bioCompanySize = 24;
  static const double _bioPinSize = 22;
  static const double _bioWebsiteSize = 23;
  static const double _bioCompanyPinGap = 12;
  static const double _bioPinTextGap = 4;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _leftMaxWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DeckReveal(
                      offset: Offset(0, -14),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        children: [
                          DeckBadge(label: 'DEVFEST İZMİR 2026', color: DeckColors.googleRed, icon: Icons.location_on),
                          DeckBadge(label: '5 ARALIK', color: DeckColors.googleBlue, icon: Icons.mic),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const DeckReveal(
                      delay: Duration(milliseconds: 90),
                      offset: Offset(0, 22),
                      child: Text(
                        'Backyard Barista\non Cloud Run',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 80,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          letterSpacing: -1.4,
                          color: DeckColors.offWhite,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const DeckReveal(
                      delay: Duration(milliseconds: 180),
                      child: Text(
                        'Flutter ve Gemini ile canlı AI oyunu\nPrototipten üretime 5 mimari ders',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.googleYellow,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    DeckProgressSweep(
                      ratio: 1,
                      delay: const Duration(milliseconds: 240),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, progress) => SizedBox(
                        width: 160,
                        height: 3,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 3,
                            width: 160 * progress,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  DeckColors.googleBlue,
                                  DeckColors.googleGreen,
                                  DeckColors.googleYellow,
                                  DeckColors.googleRed,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    DeckReveal(
                      delay: const Duration(milliseconds: 320),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Esra Kadah',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: _bioNameSize,
                              fontWeight: FontWeight.w700,
                              color: DeckColors.offWhite,
                            ),
                          ),
                          const SizedBox(height: _bioLineGap),
                          Text(
                            'Tech Lead, Senior Flutter & AI Engineer',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: _bioTitleSize,
                              fontWeight: FontWeight.w500,
                              color: DeckColors.offWhite.withValues(alpha: 0.92),
                            ),
                          ),
                          const SizedBox(height: _bioLineGap),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Antigua Mobile',
                                style: TextStyle(
                                  fontFamily: DeckFonts.sans,
                                  fontSize: _bioCompanySize,
                                  fontWeight: FontWeight.w500,
                                  color: DeckColors.offWhite.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(width: _bioCompanyPinGap),
                              const Icon(Icons.location_on, size: _bioPinSize, color: DeckColors.googleRed),
                              const SizedBox(width: _bioPinTextGap),
                              Text(
                                'Berlin',
                                style: TextStyle(
                                  fontFamily: DeckFonts.sans,
                                  fontSize: _bioCompanySize,
                                  fontWeight: FontWeight.w500,
                                  color: DeckColors.offWhite.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: _bioLineGap),
                          const Text(
                            'esratech.com',
                            style: TextStyle(
                              fontFamily: DeckFonts.mono,
                              fontSize: _bioWebsiteSize,
                              fontWeight: FontWeight.w600,
                              color: DeckColors.googleBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: _columnGap),
            DeckReveal(
              delay: const Duration(milliseconds: 160),
              initialScale: 0.95,
              child: SizedBox(
                width: _photoSize,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: _photoSize,
                      height: _photoSize,
                      decoration: BoxDecoration(
                        color: DeckColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(_photoRadius),
                        border: Border.all(color: DeckColors.outlineLight, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/speaker_cover.png',
                        fit: BoxFit.cover,
                        semanticLabel: 'Esra Kadah',
                      ),
                    ),
                    const SizedBox(height: _badgeGap),
                    Image.asset(
                      'assets/images/gde_2026_badge.png',
                      width: _photoSize,
                      fit: BoxFit.fitWidth,
                      semanticLabel: 'Google Developer Experts 2026, Dart-Flutter',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
