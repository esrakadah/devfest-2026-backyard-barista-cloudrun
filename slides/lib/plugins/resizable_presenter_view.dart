import 'dart:async';

import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/plugins/presenter_menu_plugin.dart';
import 'package:backyard_barista_deck/slides/slides.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Signature for rendering a slide widget into PNG bytes for presenter previews.
typedef SlidePreviewRenderer = Future<Uint8List> Function(
  BuildContext context,
  FlutterDeck deck,
  Widget slide,
  int stepNumber,
  double scale,
);

/// Replaces the stock fixed-ratio `PresenterView` with [ResizablePresenterView]
/// when the app runs on `#/presenter-view` (or `isPresenterView: true`), using
/// only public `flutter_deck` APIs.
class ResizablePresenterPlugin extends FlutterDeckPlugin {
  ResizablePresenterPlugin({this.deckTheme, this.slidePreviewRenderer});

  static const ValueKey<String> deckTransitionBackdropKey = ValueKey<String>('deck-transition-backdrop');

  final FlutterDeckThemeData? deckTheme;
  final SlidePreviewRenderer? slidePreviewRenderer;

  FlutterDeck? _flutterDeck;

  @override
  void init(FlutterDeck flutterDeck) {
    _flutterDeck = flutterDeck;
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    final deck = _flutterDeck;
    if (deck == null) {
      return child;
    }
    if (!deck.router.isPresenterView) {
      return ColoredBox(
        key: deckTransitionBackdropKey,
        color: isKonyaTheme ? DeckColors.parchment : DeckColors.navy,
        child: child,
      );
    }
    return ResizablePresenterView(
      deck: deck,
      deckTheme: deckTheme ?? PresentationTheme.darkTheme,
      slidePreviewRenderer: slidePreviewRenderer,
    );
  }
}

/// Presenter view with a draggable horizontal divider between the slide preview
/// pane and the speaker notes pane.
class ResizablePresenterView extends StatefulWidget {
  const ResizablePresenterView({
    required this.deck,
    required this.deckTheme,
    this.slidePreviewRenderer,
    super.key,
  });

  static const double defaultSlidePaneFraction = 0.45;
  static const double minSlidePaneFraction = 0.20;
  static const double maxSlidePaneFraction = 0.80;
  static const double splitHandleHeight = 20;

  static const double defaultNotesFontSize = 24;
  static const double notesFontSizeStep = 4;
  static const double minNotesFontSize = 14;
  static const double maxNotesFontSize = 48;

  static const ValueKey<String> slidePaneKey = ValueKey<String>('presenter-slide-pane');
  static const ValueKey<String> splitHandleKey = ValueKey<String>('presenter-split-handle');
  static const ValueKey<String> notesPaneKey = ValueKey<String>('presenter-notes-pane');
  static const ValueKey<String> notesScrollViewKey = ValueKey<String>('presenter-notes-scroll-view');
  static const ValueKey<String> nextSlideToggleKey = ValueKey<String>('presenter-next-slide-toggle');
  static const ValueKey<String> nextSlidePreviewKey = ValueKey<String>('presenter-next-slide-preview');
  static const ValueKey<String> stageNavigatorButtonKey = ValueKey<String>('presenter-stage-navigator-button');
  static const ValueKey<String> notesFontDecreaseKey = ValueKey<String>('presenter-notes-font-decrease');
  static const ValueKey<String> notesFontIncreaseKey = ValueKey<String>('presenter-notes-font-increase');

  final FlutterDeck deck;
  final FlutterDeckThemeData deckTheme;
  final SlidePreviewRenderer? slidePreviewRenderer;

  @override
  State<ResizablePresenterView> createState() => _ResizablePresenterViewState();
}

class _ResizablePresenterViewState extends State<ResizablePresenterView> {
  @override
  void initState() {
    super.initState();
    widget.deck.presenterController.init();
  }

  @override
  void dispose() {
    widget.deck.presenterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlutterDeckTheme(
      data: widget.deckTheme,
      child: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => _ResizablePresenterBody(
            deck: widget.deck,
            slidePreviewRenderer: widget.slidePreviewRenderer,
          ),
        ),
      ),
    );
  }
}

class _ResizablePresenterBody extends StatefulWidget {
  const _ResizablePresenterBody({
    required this.deck,
    this.slidePreviewRenderer,
  });

  final FlutterDeck deck;
  final SlidePreviewRenderer? slidePreviewRenderer;

  @override
  State<_ResizablePresenterBody> createState() => _ResizablePresenterBodyState();
}

class _ResizablePresenterBodyState extends State<_ResizablePresenterBody> {
  static const double _topBarHeight = 52;
  static const double _minHeightForPreviewCaption = 72;
  static const double _minPreviewScale = 0.5;
  static const double _maxPreviewScale = 0.75;
  static const int _maxCachedPreviews = 24;
  static const Duration _previewLoadingDelay = Duration(milliseconds: 350);
  static const double _fallbackAspectRatio = 16 / 9;

  double _slidePaneFraction = ResizablePresenterView.defaultSlidePaneFraction;
  double _notesFontSize = ResizablePresenterView.defaultNotesFontSize;
  bool _showNextSlide = true;

  final ScrollController _notesScrollController = ScrollController();
  final Stopwatch _talkStopwatch = Stopwatch();
  Timer? _ticker;
  late int _lastSlideIndex;
  bool _isDialogOpen = false;

  final Map<(int, int), Uint8List> _previewCache = {};
  final Set<(int, int)> _inFlightRenders = {};

  @override
  void initState() {
    super.initState();
    _lastSlideIndex = widget.deck.router.currentSlideIndex;
    widget.deck.router.addListener(_onRouterChanged);
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    HardwareKeyboard.instance.removeHandler(_handleKey);
    widget.deck.router.removeListener(_onRouterChanged);
    _notesScrollController.dispose();
    super.dispose();
  }

  void _onRouterChanged() {
    final currentIndex = widget.deck.router.currentSlideIndex;
    if (currentIndex == _lastSlideIndex) {
      return;
    }
    _lastSlideIndex = currentIndex;
    if (_notesScrollController.hasClients) {
      _notesScrollController.jumpTo(0);
    }
  }

  bool _handleKey(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) {
      return false;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed || keyboard.isMetaPressed || keyboard.isAltPressed) {
      return false;
    }
    final menuPlugin = widget.deck.maybeGetPlugin<PresenterMenuPlugin>();
    if (_isDialogOpen || (menuPlugin?.isHelpDialogOpen ?? false) || widget.deck.markerNotifier.enabled) {
      return false;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft || event.logicalKey == LogicalKeyboardKey.pageUp) {
      widget.deck.previous();
      return true;
    }
    if (!isTurkishDeck &&
        (event.logicalKey == LogicalKeyboardKey.arrowRight || event.logicalKey == LogicalKeyboardKey.pageDown)) {
      widget.deck.next();
      return true;
    }
    return false;
  }

  void _toggleTimer() {
    setState(() {
      if (_talkStopwatch.isRunning) {
        _talkStopwatch.stop();
        _ticker?.cancel();
        _ticker = null;
      } else {
        _talkStopwatch.start();
        _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) {
            setState(() {});
          }
        });
      }
    });
  }

  void _resetTimer() {
    setState(() {
      _talkStopwatch.reset();
      if (!_talkStopwatch.isRunning) {
        _ticker?.cancel();
        _ticker = null;
      }
    });
  }

  void _updateSplitFraction(double deltaY, double availableHeight) {
    if (availableHeight <= 0) {
      return;
    }
    setState(() {
      _slidePaneFraction = (_slidePaneFraction + deltaY / availableHeight).clamp(
        ResizablePresenterView.minSlidePaneFraction,
        ResizablePresenterView.maxSlidePaneFraction,
      );
    });
  }

  void _resetSplitFraction() {
    setState(() {
      _slidePaneFraction = ResizablePresenterView.defaultSlidePaneFraction;
    });
  }

  void _decreaseNotesFontSize() {
    setState(() {
      _notesFontSize = (_notesFontSize - ResizablePresenterView.notesFontSizeStep).clamp(
        ResizablePresenterView.minNotesFontSize,
        ResizablePresenterView.maxNotesFontSize,
      );
    });
  }

  void _increaseNotesFontSize() {
    setState(() {
      _notesFontSize = (_notesFontSize + ResizablePresenterView.notesFontSizeStep).clamp(
        ResizablePresenterView.minNotesFontSize,
        ResizablePresenterView.maxNotesFontSize,
      );
    });
  }

  Future<void> _openStageNavigator(BuildContext context) async {
    _isDialogOpen = true;
    try {
      final menuPlugin = widget.deck.maybeGetPlugin<PresenterMenuPlugin>();
      if (menuPlugin != null) {
        await menuPlugin.openHelpDialog(context, widget.deck);
      } else {
        await showDialog<void>(
          context: context,
          builder: (_) => PresenterHelpDialog(deck: widget.deck),
        );
      }
    } finally {
      _isDialogOpen = false;
    }
  }

  void _requestPreviewRender(
    BuildContext renderContext,
    int slideIndex,
    Widget slideWidget,
    int stepNumber,
    double renderScale,
  ) {
    final cacheKey = (slideIndex, stepNumber);
    if (_previewCache.containsKey(cacheKey) || _inFlightRenders.contains(cacheKey)) {
      return;
    }

    final customRenderer = widget.slidePreviewRenderer;
    final Future<Uint8List> future;
    try {
      future = customRenderer != null
          ? customRenderer(renderContext, widget.deck, slideWidget, stepNumber, renderScale)
          : FlutterDeckSlideImageRenderer(flutterDeck: widget.deck).render(
              renderContext,
              slideWidget,
              stepNumber: stepNumber,
              scale: renderScale,
              loadingDelay: _previewLoadingDelay,
            );
    } on Object {
      return;
    }

    _inFlightRenders.add(cacheKey);
    unawaited(
      future.then(
        (bytes) {
          _inFlightRenders.remove(cacheKey);
          if (!mounted) {
            return;
          }
          setState(() {
            if (_previewCache.length >= _maxCachedPreviews) {
              _previewCache.remove(_previewCache.keys.first);
            }
            _previewCache[cacheKey] = bytes;
          });
        },
        onError: (Object error, StackTrace stackTrace) {
          _inFlightRenders.remove(cacheKey);
        },
      ),
    );
  }

  String _formatElapsed() {
    final duration = _talkStopwatch.elapsed;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(Duration.minutesPerHour).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(Duration.secondsPerMinute).toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final router = widget.deck.router;
    final slideSize = widget.deck.globalConfiguration.slideSize;
    final aspectRatio = slideSize.aspectRatio ?? _fallbackAspectRatio;
    final devicePixelRatio = View.of(context).devicePixelRatio;
    final renderScale = (1.0 / devicePixelRatio).clamp(_minPreviewScale, _maxPreviewScale);

    return Scaffold(
      backgroundColor: DeckColors.navy,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: _topBarHeight,
              child: ListenableBuilder(
                listenable: router,
                builder: (context, _) {
                  final slideNumber = router.currentSlideIndex + 1;
                  final currentStep = router.currentStep;
                  final totalSteps = router.currentSlideConfiguration.steps;
                  final totalSlides = router.slides.length;
                  return _PresenterTopBar(
                    slideNumber: slideNumber,
                    mainSlideCount: mainSlides.length,
                    totalSlideCount: totalSlides,
                    currentStep: currentStep,
                    totalSteps: totalSteps,
                    elapsedText: _formatElapsed(),
                    isTimerRunning: _talkStopwatch.isRunning,
                    onToggleTimer: _toggleTimer,
                    onResetTimer: _resetTimer,
                    showNextSlide: _showNextSlide,
                    onToggleNextSlide: () => setState(() => _showNextSlide = !_showNextSlide),
                    onOpenStageNavigator: () => unawaited(_openStageNavigator(context)),
                  );
                },
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableHeight = (constraints.maxHeight - ResizablePresenterView.splitHandleHeight).clamp(
                    0.0,
                    double.infinity,
                  );
                  final slidePaneHeight = availableHeight * _slidePaneFraction;
                  final notesPaneHeight = availableHeight - slidePaneHeight;

                  return Column(
                    children: [
                      SizedBox(
                        key: ResizablePresenterView.slidePaneKey,
                        height: slidePaneHeight,
                        width: double.infinity,
                        child: ListenableBuilder(
                          listenable: router,
                          builder: (context, _) {
                            final currentIndex = router.currentSlideIndex;
                            final currentStep = router.currentStep;
                            final totalSteps = router.currentSlideConfiguration.steps;
                            final slides = router.slides;
                            final currentSlide = slides[currentIndex];
                            final nextIndex = currentIndex + 1;
                            final hasNextSlide = nextIndex < slides.length;
                            final nextSlide = hasNextSlide ? slides[nextIndex] : null;

                            return LayoutBuilder(
                              builder: (context, paneConstraints) {
                                final showCaption = paneConstraints.maxHeight >= _minHeightForPreviewCaption;
                                const horizontalPadding = 16.0;
                                const verticalPadding = 8.0;
                                const previewGap = 16.0;
                                const currentPreviewFlex = 3;
                                const nextPreviewFlex = 2;

                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: horizontalPadding,
                                    vertical: verticalPadding,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: currentPreviewFlex,
                                        child: _SlidePreviewCard(
                                          slideIndex: currentIndex,
                                          stepNumber: currentStep,
                                          totalSteps: totalSteps,
                                          aspectRatio: aspectRatio,
                                          isNext: false,
                                          showCaption: showCaption,
                                          slideTitle: _slideLabel(
                                            currentSlide.configuration,
                                            currentSlide.route,
                                          ),
                                          slideWidget: currentSlide.widget,
                                          cachedBytes: _previewCache[(currentIndex, currentStep)],
                                          onNeedRender: (cardContext) => _requestPreviewRender(
                                            cardContext,
                                            currentIndex,
                                            currentSlide.widget,
                                            currentStep,
                                            renderScale,
                                          ),
                                        ),
                                      ),
                                      if (_showNextSlide) ...[
                                        const SizedBox(width: previewGap),
                                        Expanded(
                                          key: ResizablePresenterView.nextSlidePreviewKey,
                                          flex: nextPreviewFlex,
                                          child: _SlidePreviewCard(
                                            slideIndex: nextIndex,
                                            stepNumber: 1,
                                            totalSteps: 1,
                                            aspectRatio: aspectRatio,
                                            isNext: true,
                                            showCaption: showCaption,
                                            slideTitle: nextSlide != null
                                                ? _slideLabel(nextSlide.configuration, nextSlide.route)
                                                : (isTurkishDeck ? 'Sunum sonu' : 'End of presentation'),
                                            slideWidget: nextSlide?.widget,
                                            cachedBytes: nextSlide != null ? _previewCache[(nextIndex, 1)] : null,
                                            onNeedRender: nextSlide == null
                                                ? null
                                                : (cardContext) => _requestPreviewRender(
                                                      cardContext,
                                                      nextIndex,
                                                      nextSlide.widget,
                                                      1,
                                                      renderScale,
                                                    ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      _SplitDragHandle(
                        key: ResizablePresenterView.splitHandleKey,
                        onDragUpdate: (deltaY) => _updateSplitFraction(deltaY, availableHeight),
                        onDoubleTap: _resetSplitFraction,
                      ),
                      SizedBox(
                        key: ResizablePresenterView.notesPaneKey,
                        height: notesPaneHeight,
                        width: double.infinity,
                        child: _SpeakerNotesPane(
                          router: router,
                          scrollController: _notesScrollController,
                          fontSize: _notesFontSize,
                          onDecreaseFontSize: _decreaseNotesFontSize,
                          onIncreaseFontSize: _increaseNotesFontSize,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _slideLabel(FlutterDeckSlideConfiguration configuration, String route) {
    final title = configuration.title;
    if (title != null && title.isNotEmpty) {
      return title;
    }
    if (configuration.header.showHeader && configuration.header.title.isNotEmpty) {
      return configuration.header.title;
    }
    return route;
  }
}

class _PresenterTopBar extends StatelessWidget {
  const _PresenterTopBar({
    required this.slideNumber,
    required this.mainSlideCount,
    required this.totalSlideCount,
    required this.currentStep,
    required this.totalSteps,
    required this.elapsedText,
    required this.isTimerRunning,
    required this.onToggleTimer,
    required this.onResetTimer,
    required this.showNextSlide,
    required this.onToggleNextSlide,
    required this.onOpenStageNavigator,
  });

  static const double _horizontalPadding = 16;
  static const double _controlGap = 8;
  static const double _indicatorFontSize = 15;
  static const double _buttonFontSize = 13;
  static const double _buttonRadius = 10;
  static const double _buttonHorizontalPadding = 10;
  static const double _buttonVerticalPadding = 6;
  static const double _buttonIconSize = 16;
  static const double _buttonIconGap = 6;
  static const double _timerFontSize = 14;
  static const double _timerHorizontalPadding = 10;
  static const double _timerVerticalPadding = 5;
  static const double _timerGap = 6;

  final int slideNumber;
  final int mainSlideCount;
  final int totalSlideCount;
  final int currentStep;
  final int totalSteps;
  final String elapsedText;
  final bool isTimerRunning;
  final VoidCallback onToggleTimer;
  final VoidCallback onResetTimer;
  final bool showNextSlide;
  final VoidCallback onToggleNextSlide;
  final VoidCallback onOpenStageNavigator;

  String _buildSlideIndicator() {
    final isBackup = slideNumber > mainSlideCount;
    if (isBackup) {
      return isTurkishDeck
          ? 'Yedek · Slayt $slideNumber / $totalSlideCount'
          : 'Backup · Slide $slideNumber / $totalSlideCount';
    }
    final base = isTurkishDeck ? 'Slayt $slideNumber / $mainSlideCount' : 'Slide $slideNumber / $mainSlideCount';
    if (totalSteps > 1) {
      final stepText = isTurkishDeck ? 'Adım $currentStep / $totalSteps' : 'Step $currentStep / $totalSteps';
      return '$base · $stepText';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
      decoration: const BoxDecoration(
        color: DeckColors.surface,
        border: Border(bottom: BorderSide(color: DeckColors.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _buildSlideIndicator(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _indicatorFontSize,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          const SizedBox(width: _controlGap),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: _timerHorizontalPadding,
              vertical: _timerVerticalPadding,
            ),
            decoration: BoxDecoration(
              color: DeckColors.surfaceInset,
              borderRadius: BorderRadius.circular(_buttonRadius),
              border: Border.all(color: DeckColors.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTimerRunning ? Icons.timer : Icons.timer_outlined,
                  size: _buttonIconSize,
                  color: DeckColors.googleYellow,
                ),
                const SizedBox(width: _timerGap),
                Text(
                  elapsedText,
                  style: const TextStyle(
                    fontFamily: DeckFonts.mono,
                    fontSize: _timerFontSize,
                    fontWeight: FontWeight.bold,
                    color: DeckColors.googleYellow,
                  ),
                ),
                const SizedBox(width: _timerGap),
                InkWell(
                  onTap: onToggleTimer,
                  borderRadius: BorderRadius.circular(_buttonRadius),
                  child: Tooltip(
                    message: isTimerRunning
                        ? (isTurkishDeck ? 'Zamanlayıcıyı duraklat' : 'Pause timer')
                        : (isTurkishDeck ? 'Zamanlayıcıyı başlat' : 'Start timer'),
                    child: Icon(
                      isTimerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: _buttonIconSize,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ),
                const SizedBox(width: _timerGap),
                InkWell(
                  onTap: onResetTimer,
                  borderRadius: BorderRadius.circular(_buttonRadius),
                  child: const Tooltip(
                    message: isTurkishDeck ? 'Zamanlayıcıyı sıfırla' : 'Reset timer',
                    child: Icon(Icons.refresh_rounded, size: _buttonIconSize, color: DeckColors.mutedText),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: _controlGap),
          _TopBarActionButton(
            key: ResizablePresenterView.nextSlideToggleKey,
            icon: showNextSlide ? Icons.view_column_rounded : Icons.crop_landscape_rounded,
            label: isTurkishDeck ? 'Sonraki slayt' : 'Next slide',
            active: showNextSlide,
            onPressed: onToggleNextSlide,
            iconSize: _buttonIconSize,
            iconGap: _buttonIconGap,
            fontSize: _buttonFontSize,
            radius: _buttonRadius,
            horizontalPadding: _buttonHorizontalPadding,
            verticalPadding: _buttonVerticalPadding,
          ),
          const SizedBox(width: _controlGap),
          _TopBarActionButton(
            key: ResizablePresenterView.stageNavigatorButtonKey,
            icon: Icons.navigation_rounded,
            label: 'Stage Navigator',
            active: false,
            accentColor: DeckColors.googleYellow,
            onPressed: onOpenStageNavigator,
            iconSize: _buttonIconSize,
            iconGap: _buttonIconGap,
            fontSize: _buttonFontSize,
            radius: _buttonRadius,
            horizontalPadding: _buttonHorizontalPadding,
            verticalPadding: _buttonVerticalPadding,
          ),
        ],
      ),
    );
  }
}

class _TopBarActionButton extends StatelessWidget {
  const _TopBarActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onPressed,
    required this.iconSize,
    required this.iconGap,
    required this.fontSize,
    required this.radius,
    required this.horizontalPadding,
    required this.verticalPadding,
    this.accentColor,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onPressed;
  final double iconSize;
  final double iconGap;
  final double fontSize;
  final double radius;
  final double horizontalPadding;
  final double verticalPadding;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final borderColor = active ? DeckColors.googleBlue : DeckColors.outline;
    final foregroundColor = accentColor ?? (active ? DeckColors.offWhite : DeckColors.mutedText);
    return Material(
      color: active ? DeckColors.surfaceElevated : DeckColors.surfaceInset,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: iconSize, color: foregroundColor),
              SizedBox(width: iconGap),
              Text(
                label,
                style: TextStyle(
                  fontFamily: DeckFonts.sans,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlidePreviewCard extends StatefulWidget {
  const _SlidePreviewCard({
    required this.slideIndex,
    required this.stepNumber,
    required this.totalSteps,
    required this.aspectRatio,
    required this.isNext,
    required this.showCaption,
    required this.slideTitle,
    required this.slideWidget,
    required this.cachedBytes,
    required this.onNeedRender,
  });

  final int slideIndex;
  final int stepNumber;
  final int totalSteps;
  final double aspectRatio;
  final bool isNext;
  final bool showCaption;
  final String slideTitle;
  final Widget? slideWidget;
  final Uint8List? cachedBytes;
  final void Function(BuildContext context)? onNeedRender;

  @override
  State<_SlidePreviewCard> createState() => _SlidePreviewCardState();
}

class _SlidePreviewCardState extends State<_SlidePreviewCard> {
  static const double _captionFontSize = 12;
  static const double _captionGap = 4;
  static const double _frameRadius = 10;
  static const double _placeholderPadding = 12;
  static const double _placeholderFontSize = 14;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleRenderIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _SlidePreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slideIndex != oldWidget.slideIndex ||
        widget.stepNumber != oldWidget.stepNumber ||
        widget.cachedBytes == null) {
      _scheduleRenderIfNeeded();
    }
  }

  void _scheduleRenderIfNeeded() {
    if (widget.cachedBytes != null || widget.slideWidget == null || widget.onNeedRender == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      widget.onNeedRender?.call(context);
    });
  }

  String _captionText() {
    final slideNumber = widget.slideIndex + 1;
    if (widget.slideWidget == null) {
      return isTurkishDeck ? 'Sunum sonu' : 'End of presentation';
    }
    if (widget.isNext) {
      return isTurkishDeck ? 'Sonraki · Slayt $slideNumber' : 'Next · Slide $slideNumber';
    }
    final base = isTurkishDeck ? 'Mevcut · Slayt $slideNumber' : 'Current · Slide $slideNumber';
    if (widget.totalSteps > 1) {
      final stepLabel = isTurkishDeck
          ? 'Adım ${widget.stepNumber}/${widget.totalSteps}'
          : 'Step ${widget.stepNumber}/${widget.totalSteps}';
      return '$base ($stepLabel)';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = widget.cachedBytes;
    final hasSlide = widget.slideWidget != null;

    return Column(
      children: [
        if (widget.showCaption) ...[
          Text(
            _captionText(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _captionFontSize,
              fontWeight: FontWeight.w600,
              color: widget.isNext ? DeckColors.mutedText : DeckColors.googleBlue,
            ),
          ),
          const SizedBox(height: _captionGap),
        ],
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: Container(
                decoration: BoxDecoration(
                  color: DeckColors.surface,
                  borderRadius: BorderRadius.circular(_frameRadius),
                  border: Border.all(
                    color: widget.isNext ? DeckColors.outline : DeckColors.outlineLight,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: !hasSlide
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(_placeholderPadding),
                          child: Text(
                            widget.slideTitle,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: _placeholderFontSize,
                              color: DeckColors.mutedText,
                            ),
                          ),
                        ),
                      )
                    : bytes != null
                        ? Image.memory(
                            bytes,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(_placeholderPadding),
                              child: Text(
                                widget.slideTitle,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: DeckFonts.sans,
                                  fontSize: _placeholderFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: DeckColors.offWhite,
                                ),
                              ),
                            ),
                          ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SplitDragHandle extends StatefulWidget {
  const _SplitDragHandle({
    required this.onDragUpdate,
    required this.onDoubleTap,
    super.key,
  });

  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDoubleTap;

  @override
  State<_SplitDragHandle> createState() => _SplitDragHandleState();
}

class _SplitDragHandleState extends State<_SplitDragHandle> {
  static const double _pillWidth = 56;
  static const double _pillHeight = 4;
  static const double _pillRadius = 2;
  static const Duration _highlightDuration = Duration(milliseconds: 120);

  bool _isHovered = false;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    final isActive = _isHovered || _isDragging;
    final borderColor = isActive ? DeckColors.googleYellow : DeckColors.outline;
    final pillColor = isActive ? DeckColors.googleYellow : DeckColors.outlineLight;

    return MouseRegion(
      cursor: SystemMouseCursors.resizeRow,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) => setState(() => _isDragging = true),
        onVerticalDragUpdate: (details) => widget.onDragUpdate(details.delta.dy),
        onVerticalDragEnd: (_) => setState(() => _isDragging = false),
        onVerticalDragCancel: () => setState(() => _isDragging = false),
        onDoubleTap: widget.onDoubleTap,
        child: Container(
          height: ResizablePresenterView.splitHandleHeight,
          width: double.infinity,
          decoration: BoxDecoration(
            color: DeckColors.surfaceInset,
            border: Border.symmetric(horizontal: BorderSide(color: borderColor)),
          ),
          child: Center(
            child: AnimatedContainer(
              duration: _highlightDuration,
              width: _pillWidth,
              height: _pillHeight,
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(_pillRadius),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeakerNotesPane extends StatelessWidget {
  const _SpeakerNotesPane({
    required this.router,
    required this.scrollController,
    required this.fontSize,
    required this.onDecreaseFontSize,
    required this.onIncreaseFontSize,
  });

  static const double _headerHorizontalPadding = 16;
  static const double _headerVerticalPadding = 4;
  static const double _headerTitleSize = 14;
  static const double _fontControlSize = 32;
  static const double _fontControlIconSize = 18;
  static const double _fontSizeLabelSize = 12;
  static const double _fontSizeLabelGap = 4;
  static const EdgeInsets _notesPadding = EdgeInsets.fromLTRB(20, 12, 20, 20);
  static const double _notesLineHeight = 1.45;

  final Listenable router;
  final ScrollController scrollController;
  final double fontSize;
  final VoidCallback onDecreaseFontSize;
  final VoidCallback onIncreaseFontSize;

  @override
  Widget build(BuildContext context) {
    final deck = context.flutterDeck;
    final canDecrease = fontSize > ResizablePresenterView.minNotesFontSize;
    final canIncrease = fontSize < ResizablePresenterView.maxNotesFontSize;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _headerHorizontalPadding,
            vertical: _headerVerticalPadding,
          ),
          child: Row(
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: router,
                  builder: (context, _) {
                    final slideNumber = deck.router.currentSlideIndex + 1;
                    return Text(
                      isTurkishDeck ? 'Notlar: Slayt $slideNumber' : 'Notes: Slide $slideNumber',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: _headerTitleSize,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.googleBlue,
                      ),
                    );
                  },
                ),
              ),
              IconButton(
                key: ResizablePresenterView.notesFontDecreaseKey,
                onPressed: canDecrease ? onDecreaseFontSize : null,
                icon: const Icon(Icons.remove_rounded, size: _fontControlIconSize),
                constraints: const BoxConstraints.tightFor(width: _fontControlSize, height: _fontControlSize),
                padding: EdgeInsets.zero,
                tooltip: isTurkishDeck ? 'Not yazı boyutunu küçült' : 'Decrease notes font size',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _fontSizeLabelGap),
                child: Text(
                  '${fontSize.round()}',
                  style: const TextStyle(
                    fontFamily: DeckFonts.mono,
                    fontSize: _fontSizeLabelSize,
                    color: DeckColors.mutedText,
                  ),
                ),
              ),
              IconButton(
                key: ResizablePresenterView.notesFontIncreaseKey,
                onPressed: canIncrease ? onIncreaseFontSize : null,
                icon: const Icon(Icons.add_rounded, size: _fontControlIconSize),
                constraints: const BoxConstraints.tightFor(width: _fontControlSize, height: _fontControlSize),
                padding: EdgeInsets.zero,
                tooltip: isTurkishDeck ? 'Not yazı boyutunu büyüt' : 'Increase notes font size',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: DeckColors.outline),
        Expanded(
          child: ListenableBuilder(
            listenable: router,
            builder: (context, _) {
              final speakerNotes = deck.router.currentSlideConfiguration.speakerNotes;
              return Scrollbar(
                controller: scrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  key: ResizablePresenterView.notesScrollViewKey,
                  controller: scrollController,
                  padding: _notesPadding,
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      speakerNotes,
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: fontSize,
                        height: _notesLineHeight,
                        color: DeckColors.offWhite,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
