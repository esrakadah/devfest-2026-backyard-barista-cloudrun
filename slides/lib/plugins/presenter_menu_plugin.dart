import 'dart:async';

import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/slides/slides.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// A jump target in the presenter menu.
@immutable
class PresenterSection {
  const PresenterSection({required this.icon, required this.label, required this.route, this.highlighted = false});

  final IconData icon;
  final String label;
  final String route;
  final bool highlighted;
}

/// Jump targets of the English workshop deck.
const List<PresenterSection> workshopPresenterSections = [
  PresenterSection(icon: Icons.title, label: isTurkishDeck ? '1. Başlık' : '1. Title & City Editions', route: '/title'),
  PresenterSection(
    icon: Icons.how_to_vote,
    label: isTurkishDeck ? '2. Açılış: hangisi şeker?' : '2. Cold Open: Hangisi şeker?',
    route: '/sweet-or-salty',
  ),
  PresenterSection(
    icon: Icons.emoji_events,
    label: isTurkishDeck ? '3. Üç seviye, tek oyun' : '3. Workshop Lanes & Prizes',
    route: '/workshop-contract',
  ),
  PresenterSection(
    icon: Icons.auto_awesome,
    label: isTurkishDeck ? '4. AI Studio ve Antigravity' : '4. AI Studio & Antigravity',
    route: '/ai-studio-pipeline',
  ),
  PresenterSection(
    icon: Icons.speed,
    label: isTurkishDeck ? '7. Gerçek rakamlar' : '7. Gerçek Rakamlar (Benchmarks)',
    route: '/real-numbers-latency',
  ),
  PresenterSection(
    icon: Icons.public,
    label: isTurkishDeck ? '10. Beş şehirli yapılandırma' : '10. Multi-City Remote Config',
    route: '/multi-city-remote-config',
  ),
  PresenterSection(
    icon: Icons.restaurant_menu,
    label: isTurkishDeck ? '11. Tatlı mı tuzlu mu ve görseller' : '11. Salt vs Sugar & Assets',
    route: '/salt-sugar-mechanic',
  ),
  PresenterSection(
    icon: Icons.timer,
    label: isTurkishDeck ? '13. Canlı sahne demosu ve QR' : '13. Live Build Dashboard',
    route: '/live-build-dashboard',
  ),
  PresenterSection(
    icon: Icons.layers,
    label: isTurkishDeck ? '14. Mimari özeti' : '14. Architecture Recap',
    route: '/architecture-recap',
  ),
  PresenterSection(
    icon: Icons.celebration,
    label: isTurkishDeck ? '15. 4 mühendislik kuralı' : '15. Winner Podium & Badge',
    route: '/winner-podium-closing',
  ),
  PresenterSection(
    icon: Icons.qr_code_2,
    label: isTurkishDeck ? '16. Bana ulaşın' : '16. Find me',
    route: '/bana-ulasin',
  ),
  PresenterSection(
    icon: Icons.wifi_tethering_error,
    label: isTurkishDeck ? 'Demo aksadı (çevrimdışı yedek)' : 'Demo Hiccup (Offline Backup)',
    route: '/demo-hiccup',
    highlighted: true,
  ),
  PresenterSection(
    icon: Icons.call_split,
    label: isTurkishDeck ? 'Konya: üret ya da karar ver' : 'Konya: Generate vs Decide',
    route: '/generate-vs-decide',
  ),
];

/// Jump targets of the Turkish talk: the opening, the hall game, each of the five rules, the closing
/// and the backup slide.
const List<PresenterSection> talkPresenterSections = [
  PresenterSection(icon: Icons.title, label: '1. Başlık', route: '/title'),
  PresenterSection(icon: Icons.person, label: '2. Merhaba, ben Esra', route: '/about-me'),
  PresenterSection(icon: Icons.timer, label: '3. Bugün neler yapacağız?', route: '/today-plan'),
  PresenterSection(icon: Icons.sports_esports, label: '4. Oyun: üç adımda bir tepsi', route: '/how-to-play'),
  PresenterSection(icon: Icons.how_to_vote, label: '5. Oyunun sürprizi: hangisi şeker?', route: '/sweet-or-salty'),
  PresenterSection(icon: Icons.qr_code_2, label: '6. Salon oynuyor (QR)', route: '/hall-plays', highlighted: true),
  PresenterSection(icon: Icons.leaderboard, label: '7. Skor tablosu', route: '/hall-leaderboard'),
  PresenterSection(icon: Icons.auto_awesome, label: '8. Oyun nasıl kuruldu?', route: '/how-it-was-built'),
  PresenterSection(icon: Icons.security, label: '10. Kural 1: Intent-Only BFF', route: '/guard-rule'),
  PresenterSection(icon: Icons.sync_lock, label: '13. Kural 2: kilitsiz async', route: '/order-state-rule'),
  PresenterSection(icon: Icons.shield, label: '16. Kural 3: girişsiz anti-cheat', route: '/zero-auth-anticheat'),
  PresenterSection(icon: Icons.bolt, label: '18. Kural 4: Circuit Breaker', route: '/fallback-rule'),
  PresenterSection(
    icon: Icons.laptop_mac,
    label: '19. Canlı: Gemma 4 ve 2026 hibrit',
    route: '/wifi-off-gemma',
    highlighted: true,
  ),
  PresenterSection(icon: Icons.payments, label: '21. Kural 5: 2026 token ve Wasm', route: '/cost-honest'),
  PresenterSection(icon: Icons.layers, label: '23. Özet: beş mimari sınır', route: '/lesson-recap'),
  PresenterSection(icon: Icons.emoji_events, label: '24. Podyum', route: '/winners-podium', highlighted: true),
  PresenterSection(icon: Icons.celebration, label: '25. Bana ulaşın ve sorular', route: '/bana-ulasin'),
  PresenterSection(
    icon: Icons.wifi_tethering_error,
    label: 'Demo aksadı (çevrimdışı yedek)',
    route: '/demo-hiccup',
    highlighted: true,
  ),
];

/// The sections the presenter menu offers for the deck being built. Every route here must exist in
/// [deckSlides]; `deck_manifest_test.dart` asserts it.
const List<PresenterSection> presenterSections = isTurkishDeck ? talkPresenterSections : workshopPresenterSections;

/// Quick jumps across the talk sections, the keyboard cheat sheet, an on-stage talk timer, and the
/// guarded clicker/backup shortcut wrapper across both the main deck and Presenter View.
class PresenterMenuPlugin extends FlutterDeckPlugin {
  PresenterMenuPlugin() : super();

  static int? _lastReturnSlideNumber;
  FlutterDeck? _flutterDeck;
  bool _isHelpDialogOpen = false;

  /// Whether the Stage Navigator dialog is currently open.
  bool get isHelpDialogOpen => _isHelpDialogOpen;

  /// Toggles between `/demo-hiccup` and the slide the speaker came from.
  static void toggleBackupSlide(FlutterDeck deck) {
    final backupSlide = slideNumberForRoute('/demo-hiccup');
    if (backupSlide == null) return;
    if (deck.slideNumber == backupSlide) {
      final target = _lastReturnSlideNumber;
      _lastReturnSlideNumber = null;
      deck.goToSlide(target != null && target != backupSlide ? target : 1);
      return;
    }
    _lastReturnSlideNumber = deck.slideNumber;
    deck.goToSlide(backupSlide);
  }

  /// Returns from `/demo-hiccup` to the saved slide (or Slide 1 when opened directly).
  static void returnFromBackup(FlutterDeck deck) {
    final backupSlide = slideNumberForRoute('/demo-hiccup');
    final target = _lastReturnSlideNumber;
    _lastReturnSlideNumber = null;
    deck.goToSlide(target != null && target != backupSlide ? target : 1);
  }

  @override
  void init(FlutterDeck flutterDeck) {
    _flutterDeck = flutterDeck;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    final deck = _flutterDeck;
    if (!isTurkishDeck || deck == null) {
      return child;
    }
    return _TalkControlsWrapper(plugin: this, deck: deck, child: child);
  }

  /// Opens the Stage Navigator & keyboard shortcuts modal for [deck].
  Future<void> openHelpDialog(BuildContext context, FlutterDeck deck) async {
    _isHelpDialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => PresenterHelpDialog(deck: deck),
      );
    } finally {
      _isHelpDialogOpen = false;
    }
  }

  @override
  List<Widget> buildControls(BuildContext context, FlutterDeckPluginMenuItemBuilder menuItemBuilder) {
    return [
      menuItemBuilder(
        context,
        label: isTurkishDeck ? 'Stage Navigator ve kısayollar' : 'Stage Navigator & Shortcuts',
        icon: const Icon(Icons.navigation, color: DeckColors.googleYellow),
        onPressed: () {
          final deck = context.flutterDeck;
          unawaited(openHelpDialog(context, deck));
        },
      ),
    ];
  }
}

class _TalkControlsWrapper extends StatefulWidget {
  const _TalkControlsWrapper({required this.plugin, required this.deck, required this.child});

  final PresenterMenuPlugin plugin;
  final FlutterDeck deck;
  final Widget child;

  @override
  State<_TalkControlsWrapper> createState() => _TalkControlsWrapperState();
}

class _TalkControlsWrapperState extends State<_TalkControlsWrapper> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) {
      return false;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed || keyboard.isMetaPressed || keyboard.isAltPressed) {
      return false;
    }
    if (widget.plugin._isHelpDialogOpen || widget.deck.markerNotifier.enabled) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.pageDown || event.logicalKey == LogicalKeyboardKey.arrowRight) {
      final totalSteps = widget.deck.configuration.steps;
      if (widget.deck.slideNumber < mainSlides.length || widget.deck.stepNumber < totalSteps) {
        widget.deck.next();
      }
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.keyB) {
      PresenterMenuPlugin.toggleBackupSlide(widget.deck);
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The on-stage cheat sheet and rapid navigation modal.
class PresenterHelpDialog extends StatefulWidget {
  const PresenterHelpDialog({required this.deck, super.key});

  final FlutterDeck deck;

  @override
  State<PresenterHelpDialog> createState() => _PresenterHelpDialogState();
}

class _PresenterHelpDialogState extends State<PresenterHelpDialog> {
  static const double _dialogWidth = 780;
  static const double _dialogPadding = 28;
  static const double _cornerRadius = 20;
  static const double _borderWidth = 1.5;
  static const double _sectionGap = 20;
  static const double _columnGap = 24;
  static const double _labelGap = 12;
  static const double _iconSize = 28;
  static const double _timerIconSize = 16;
  static const double _titleSize = 24;
  static const double _labelSize = 12;
  static const double _labelLetterSpacing = 1.5;
  static const int _secondsPerMinute = 60;
  static const int _clockDigits = 2;

  static final Stopwatch _talkStopwatch = Stopwatch();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatElapsed() {
    final totalSeconds = _talkStopwatch.elapsed.inSeconds;
    final minutes = (totalSeconds ~/ _secondsPerMinute).toString().padLeft(_clockDigits, '0');
    final seconds = (totalSeconds % _secondsPerMinute).toString().padLeft(_clockDigits, '0');
    return '$minutes:$seconds';
  }

  void _toggleTimer() {
    setState(() {
      if (_talkStopwatch.isRunning) {
        _talkStopwatch.stop();
      } else {
        _talkStopwatch.start();
      }
    });
  }

  void _jumpTo(String route) {
    final slideNumber = slideNumberForRoute(route);
    if (slideNumber == null) return;
    Navigator.of(context).pop();
    widget.deck.goToSlide(slideNumber);
  }

  TextStyle _labelStyle(Color color) => TextStyle(
        fontFamily: DeckFonts.sans,
        fontSize: _labelSize,
        fontWeight: FontWeight.bold,
        letterSpacing: _labelLetterSpacing,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    final maxDialogHeight = MediaQuery.sizeOf(context).height * 0.85;
    return Dialog(
      backgroundColor: DeckColors.navy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cornerRadius),
        side: const BorderSide(color: DeckColors.googleBlue, width: _borderWidth),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _dialogWidth, maxHeight: maxDialogHeight),
        child: Padding(
          padding: const EdgeInsets.all(_dialogPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.headset_mic, color: DeckColors.googleYellow, size: _iconSize),
                  const SizedBox(width: _labelGap),
                  const Text(
                    'Stage Navigator · Backyard Barista',
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _titleSize,
                      fontWeight: FontWeight.bold,
                      color: DeckColors.offWhite,
                    ),
                  ),
                  const Spacer(),
                  _TimerBadge(
                    elapsed: _formatElapsed(),
                    running: _talkStopwatch.isRunning,
                    onToggle: _toggleTimer,
                    onReset: () => setState(_talkStopwatch.reset),
                    iconSize: _timerIconSize,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: DeckColors.mutedText),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: _sectionGap),
              const Divider(color: DeckColors.outline, height: 1),
              const SizedBox(height: _sectionGap),
              Flexible(
                child: SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTurkishDeck ? 'KONUŞMA BÖLÜMLERİ' : 'WORKSHOP & VIBE LOUNGE SECTIONS',
                              style: _labelStyle(DeckColors.halftoneBlue),
                            ),
                            const SizedBox(height: _labelGap),
                            for (final section in presenterSections)
                              _SectionButton(section: section, onPressed: () => _jumpTo(section.route)),
                          ],
                        ),
                      ),
                      const SizedBox(width: _columnGap),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTurkishDeck ? 'KLAVYE KISAYOLLARI' : 'KEYBOARD CHEAT SHEET',
                              style: _labelStyle(DeckColors.halftonePink),
                            ),
                            const SizedBox(height: _labelGap),
                            const _ShortcutPanel(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({
    required this.elapsed,
    required this.running,
    required this.onToggle,
    required this.onReset,
    required this.iconSize,
  });

  static const double _horizontalPadding = 12;
  static const double _verticalPadding = 6;
  static const double _cornerRadius = 12;
  static const double _gap = 6;
  static const double _fontSize = 16;

  final String elapsed;
  final bool running;
  final VoidCallback onToggle;
  final VoidCallback onReset;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding, vertical: _verticalPadding),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(_cornerRadius),
        border: Border.all(color: DeckColors.outline),
      ),
      child: Row(
        children: [
          Icon(running ? Icons.timer : Icons.timer_outlined, size: iconSize, color: DeckColors.googleYellow),
          const SizedBox(width: _gap),
          Text(
            elapsed,
            style: const TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: _fontSize,
              fontWeight: FontWeight.bold,
              color: DeckColors.googleYellow,
            ),
          ),
          const SizedBox(width: _gap),
          GestureDetector(
            onTap: onToggle,
            child: Icon(running ? Icons.pause : Icons.play_arrow, size: iconSize, color: DeckColors.offWhite),
          ),
          const SizedBox(width: _gap),
          GestureDetector(
            onTap: onReset,
            child: Icon(Icons.refresh, size: iconSize, color: DeckColors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _SectionButton extends StatelessWidget {
  const _SectionButton({required this.section, required this.onPressed});

  static const double _verticalGap = 4;
  static const double _cornerRadius = 10;
  static const double _horizontalPadding = 12;
  static const double _verticalPadding = 8;
  static const double _iconSize = 18;
  static const double _iconGap = 10;
  static const double _labelSize = 13;
  static const double _badgeSize = 12;
  static const double _badgeHorizontalPadding = 6;
  static const double _badgeVerticalPadding = 2;
  static const double _badgeRadius = 6;

  final PresenterSection section;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = section.highlighted ? DeckColors.googleRed : DeckColors.halftoneBlue;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _verticalGap),
      child: Material(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(_cornerRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(_cornerRadius),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding, vertical: _verticalPadding),
            child: Row(
              children: [
                Icon(section.icon, size: _iconSize, color: accent),
                const SizedBox(width: _iconGap),
                Expanded(
                  child: Text(
                    section.label,
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _labelSize,
                      color: DeckColors.offWhite,
                      fontWeight: section.highlighted ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _badgeHorizontalPadding,
                    vertical: _badgeVerticalPadding,
                  ),
                  decoration: BoxDecoration(color: DeckColors.navy, borderRadius: BorderRadius.circular(_badgeRadius)),
                  child: Text(
                    isTurkishDeck
                        ? 'Slayt ${slideNumberForRoute(section.route) ?? "?"}'
                        : 'Slide ${slideNumberForRoute(section.route) ?? "?"}',
                    style: const TextStyle(
                      fontFamily: DeckFonts.mono,
                      fontSize: _badgeSize,
                      color: DeckColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutPanel extends StatelessWidget {
  const _ShortcutPanel();

  static const double _padding = 14;
  static const double _cornerRadius = 12;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(_cornerRadius),
        border: Border.all(color: DeckColors.outline),
      ),
      child: const Column(
        children: [
          _ShortcutRow(
            keyLabel: '← / → · PgUp / PgDn',
            action: isTurkishDeck ? 'Önceki / sonraki slayt ya da adım' : 'Previous / next slide or step',
          ),
          _ShortcutRow(keyLabel: '.', action: isTurkishDeck ? 'Slayt listesi' : 'Slide navigation drawer'),
          _ShortcutRow(keyLabel: 'M', action: isTurkishDeck ? 'İşaretleyiciyi aç / kapat' : 'Toggle marker tool'),
          if (isTurkishDeck)
            _ShortcutRow(keyLabel: 'B', action: 'Herhangi slayttan Demo aksadı yedeğine geç / geri dön'),
        ],
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.keyLabel, required this.action});

  static const double _verticalGap = 4;
  static const double _keyHorizontalPadding = 6;
  static const double _keyVerticalPadding = 2;
  static const double _keyRadius = 6;
  static const double _keySize = 12;
  static const double _actionSize = 13;
  static const double _gap = 10;

  final String keyLabel;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _verticalGap),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: _keyHorizontalPadding, vertical: _keyVerticalPadding),
            decoration: BoxDecoration(
              color: DeckColors.navy,
              borderRadius: BorderRadius.circular(_keyRadius),
              border: Border.all(color: DeckColors.outline),
            ),
            child: Text(
              keyLabel,
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: _keySize,
                fontWeight: FontWeight.bold,
                color: DeckColors.halftonePink,
              ),
            ),
          ),
          const SizedBox(width: _gap),
          Expanded(
            child: Text(
              action,
              style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: _actionSize, color: DeckColors.offWhite),
            ),
          ),
        ],
      ),
    );
  }
}
