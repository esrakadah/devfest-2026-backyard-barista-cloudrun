import 'dart:async';
import 'dart:math' as math;

import 'package:backyard_barista_deck/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_deck/flutter_deck.dart';

/// Shared motion tokens and safety gates for the Backyard Barista keynote deck.
///
/// Every finite reveal settles within 1.4 seconds so `export_slides_test.dart`
/// captures fully settled frames at the 4-second mark, and all repeating ambient
/// loops are gated off during `flutter test` runs so `pumpAndSettle()` never hangs.
abstract final class DeckMotion {
  static const Duration slideTransition = Duration(milliseconds: 340);
  static const Duration fast = Duration(milliseconds: 280);
  static const Duration standard = Duration(milliseconds: 460);
  static const Duration diagram = Duration(milliseconds: 780);
  static const Duration counter = Duration(milliseconds: 1050);
  static const Duration celebration = Duration(milliseconds: 1300);
  static const Duration staggerStep = Duration(milliseconds: 75);

  static const Duration pulseCycle = Duration(milliseconds: 2200);
  static const Duration packetCycle = Duration(milliseconds: 2400);

  static const double liftSmall = 18;
  static const double liftMedium = 28;
  static const double slideNudge = 24;
  static const double scaleEnter = 0.96;

  static const Curve enter = Cubic(0.05, 0.7, 0.1, 1);
  static const Curve smooth = Curves.easeOutCubic;
  static const Curve crisp = Curves.easeOutQuart;
  static const Curve pop = Curves.easeOutBack;

  /// Matches `HallBoard._isRunningInTest` so repeating loops never stall widget tests.
  static bool get isRunningInTest => WidgetsBinding.instance.runtimeType.toString().contains('Test');

  /// True for finite entrance and step transitions unless reduced motion is requested
  /// or the slide is being snapshotted inside Presenter View.
  static bool shouldAnimate(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return false;
    final deckProvider = context.dependOnInheritedWidgetOfExactType<FlutterDeckProvider>();
    if (deckProvider?.flutterDeck.router.isPresenterView ?? false) return false;
    return true;
  }

  /// True only for continuous ambient loops outside widget tests, Presenter View, and reduced motion.
  static bool ambientEnabled(BuildContext context) => !isRunningInTest && shouldAnimate(context);
}

/// Smooth editorial forward glide paired with fade-in and quick outgoing fade.
class DeckSlideTransitionBuilder extends FlutterDeckTransitionBuilder {
  const DeckSlideTransitionBuilder();

  @override
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!DeckMotion.shouldAnimate(context)) return child;

    final enterProgress = animation.drive(CurveTween(curve: DeckMotion.smooth));
    final exitOpacity = secondaryAnimation.drive(
      Tween<double>(begin: 1, end: 0).chain(
        CurveTween(curve: const Interval(0, 0.55, curve: Curves.easeOutCubic)),
      ),
    );
    final enterOffset = enterProgress.drive(
      Tween<Offset>(begin: const Offset(0.022, 0), end: Offset.zero),
    );
    final enterScale = enterProgress.drive(
      Tween<double>(begin: 0.99, end: 1),
    );

    return FadeTransition(
      opacity: exitOpacity,
      child: FadeTransition(
        opacity: enterProgress,
        child: SlideTransition(
          position: enterOffset,
          child: ScaleTransition(scale: enterScale, child: child),
        ),
      ),
    );
  }
}

/// Staggered fade + directional translate + optional scale reveal backed by a single controller.
class DeckReveal extends StatefulWidget {
  const DeckReveal({
    required this.child,
    this.delay = Duration.zero,
    this.duration = DeckMotion.standard,
    this.offset = const Offset(0, DeckMotion.liftSmall),
    this.initialScale = 1.0,
    this.curve = DeckMotion.enter,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final double initialScale;
  final Curve curve;

  @override
  State<DeckReveal> createState() => _DeckRevealState();
}

class _DeckRevealState extends State<DeckReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    final totalMs = total.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: totalMs > 0 ? total : const Duration(milliseconds: 1),
    );
    final startFraction = totalMs > 0 ? (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.98) : 0.0;
    _progress = _controller.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: widget.curve)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context) && _controller.duration!.inMilliseconds > 1) {
      unawaited(_controller.forward());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final value = _progress.value;
        final opacity = value.clamp(0.0, 1.0);
        final dx = widget.offset.dx * (1 - value);
        final dy = widget.offset.dy * (1 - value);
        var current = child!;
        if (widget.initialScale != 1.0) {
          final scale = widget.initialScale + (1.0 - widget.initialScale) * value;
          current = Transform.scale(scale: scale, child: current);
        }
        if (dx != 0 || dy != 0) {
          current = Transform.translate(offset: Offset(dx, dy), child: current);
        }
        return Opacity(opacity: opacity, child: current);
      },
    );
  }
}

/// Animates a scalar progress ratio from 0 to [ratio] cleanly using one controller and Interval.
class DeckProgressSweep extends StatefulWidget {
  const DeckProgressSweep({
    required this.ratio,
    required this.builder,
    this.delay = const Duration(milliseconds: 180),
    this.duration = DeckMotion.diagram,
    this.curve = DeckMotion.smooth,
    super.key,
  });

  final double ratio;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, double animatedRatio) builder;

  @override
  State<DeckProgressSweep> createState() => _DeckProgressSweepState();
}

class _DeckProgressSweepState extends State<DeckProgressSweep> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    final totalMs = total.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: totalMs > 0 ? total : const Duration(milliseconds: 1),
    );
    final startFraction = totalMs > 0 ? (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.98) : 0.0;
    _progress = _controller.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: widget.curve)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context) && _controller.duration!.inMilliseconds > 1) {
      unawaited(_controller.forward());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(DeckProgressSweep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ratio != widget.ratio && DeckMotion.shouldAnimate(context)) {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) => widget.builder(context, widget.ratio * _progress.value),
    );
  }
}

/// Counts an integer up smoothly from 0 to [target] with tabular figures so widths never jitter.
class AnimatedMetricCounter extends StatefulWidget {
  const AnimatedMetricCounter({
    required this.target,
    required this.format,
    required this.style,
    this.delay = const Duration(milliseconds: 140),
    this.duration = DeckMotion.counter,
    this.curve = DeckMotion.crisp,
    super.key,
  });

  final int target;
  final String Function(int value) format;
  final TextStyle style;
  final Duration delay;
  final Duration duration;
  final Curve curve;

  @override
  State<AnimatedMetricCounter> createState() => _AnimatedMetricCounterState();
}

class _AnimatedMetricCounterState extends State<AnimatedMetricCounter> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    final totalMs = total.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: totalMs > 0 ? total : const Duration(milliseconds: 1),
    );
    final startFraction = totalMs > 0 ? (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.98) : 0.0;
    _progress = _controller.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: widget.curve)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context) && _controller.duration!.inMilliseconds > 1) {
      unawaited(_controller.forward());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(AnimatedMetricCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      if (DeckMotion.shouldAnimate(context)) {
        unawaited(_controller.forward(from: 0));
      } else {
        _controller.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final features = <FontFeature>[...?widget.style.fontFeatures, const FontFeature.tabularFigures()];
    final tabularStyle = widget.style.copyWith(fontFeatures: features);
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final current = (widget.target * _progress.value).round().clamp(0, widget.target);
        return Text(widget.format(current), style: tabularStyle);
      },
    );
  }
}

/// Subtle ambient radar ring behind live markers; static in widget tests and reduced motion.
class DeckPulseHalo extends StatefulWidget {
  const DeckPulseHalo({
    required this.color,
    required this.child,
    this.maxScale = 1.35,
    this.borderRadius,
    this.shape = BoxShape.circle,
    this.active = true,
    super.key,
  });

  final Color color;
  final Widget child;
  final double maxScale;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final bool active;

  @override
  State<DeckPulseHalo> createState() => _DeckPulseHaloState();
}

class _DeckPulseHaloState extends State<DeckPulseHalo> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _animateAmbient = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  @override
  void didUpdateWidget(DeckPulseHalo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _syncController();
    }
  }

  void _syncController() {
    final shouldRun = widget.active && DeckMotion.ambientEnabled(context);
    if (shouldRun == _animateAmbient) return;
    _animateAmbient = shouldRun;
    if (shouldRun) {
      _controller ??= AnimationController(vsync: this, duration: DeckMotion.pulseCycle);
      unawaited(_controller!.repeat());
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animateAmbient || _controller == null) {
      return widget.child;
    }
    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _PulseHaloPainter(
                  animation: _controller!,
                  color: widget.color,
                  maxScale: widget.maxScale,
                  shape: widget.shape,
                  borderRadius: widget.borderRadius,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _PulseHaloPainter extends CustomPainter {
  _PulseHaloPainter({
    required this.animation,
    required this.color,
    required this.maxScale,
    required this.shape,
    required this.borderRadius,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;
  final double maxScale;
  final BoxShape shape;
  final BorderRadius? borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOut.transform(animation.value);
    final alpha = 0.42 * (1 - t);
    if (alpha <= 0.01) return;

    final scale = 1.0 + (maxScale - 1.0) * t;
    final expandedWidth = size.width * scale;
    final expandedHeight = size.height * scale;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: expandedWidth,
      height: expandedHeight,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = color.withValues(alpha: alpha);

    if (shape == BoxShape.circle && borderRadius == null) {
      canvas.drawCircle(rect.center, math.min(rect.width, rect.height) / 2, paint);
      return;
    }
    final radius = borderRadius ?? BorderRadius.circular(18);
    canvas.drawRRect(radius.toRRect(rect), paint);
  }

  @override
  bool shouldRepaint(_PulseHaloPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.maxScale != maxScale ||
      oldDelegate.shape != shape ||
      oldDelegate.borderRadius != borderRadius;
}

/// Vector arrow connector with animated travelling data packets outside widget tests.
class DeckFlowConnector extends StatefulWidget {
  const DeckFlowConnector({
    required this.color,
    this.width = 48,
    this.height = 32,
    this.label,
    this.isBlocked = false,
    this.packetCount = 2,
    this.duration = DeckMotion.packetCycle,
    super.key,
  });

  final Color color;
  final double width;
  final double height;
  final String? label;
  final bool isBlocked;
  final int packetCount;
  final Duration duration;

  @override
  State<DeckFlowConnector> createState() => _DeckFlowConnectorState();
}

class _DeckFlowConnectorState extends State<DeckFlowConnector> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _animateAmbient = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  @override
  void didUpdateWidget(DeckFlowConnector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isBlocked != widget.isBlocked || oldWidget.duration != widget.duration) {
      _syncController();
    }
  }

  void _syncController() {
    final shouldRun = !widget.isBlocked && DeckMotion.ambientEnabled(context);
    if (shouldRun == _animateAmbient) return;
    _animateAmbient = shouldRun;
    if (shouldRun) {
      _controller ??= AnimationController(vsync: this, duration: widget.duration);
      unawaited(_controller!.repeat());
    } else {
      _controller?.stop();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arrow = RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: _FlowConnectorPainter(
            animation: _animateAmbient ? _controller : null,
            color: widget.color,
            isBlocked: widget.isBlocked,
            packetCount: widget.packetCount,
          ),
        ),
      ),
    );
    if (widget.label == null) return arrow;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label!,
          style: TextStyle(
            fontFamily: DeckFonts.mono,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: widget.color,
          ),
        ),
        arrow,
      ],
    );
  }
}

class _FlowConnectorPainter extends CustomPainter {
  _FlowConnectorPainter({
    required this.animation,
    required this.color,
    required this.isBlocked,
    required this.packetCount,
  }) : super(repaint: animation);

  final Animation<double>? animation;
  final Color color;
  final bool isBlocked;
  final int packetCount;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    const endInset = 8.0;
    final start = Offset(4, midY);
    final end = Offset(math.max(10, size.width - endInset), midY);

    final shaftPaint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, shaftPaint);

    final headPath = Path()
      ..moveTo(end.dx + 4, midY)
      ..lineTo(end.dx - 5, midY - 5.5)
      ..lineTo(end.dx - 5, midY + 5.5)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);

    if (isBlocked) {
      final centerX = size.width * 0.5;
      final crossPaint = Paint()
        ..color = DeckColors.googleRed
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(centerX - 5, midY - 6), Offset(centerX + 5, midY + 6), crossPaint);
      canvas.drawLine(Offset(centerX + 5, midY - 6), Offset(centerX - 5, midY + 6), crossPaint);
      return;
    }

    if (animation == null || packetCount <= 0) return;

    final span = end.dx - start.dx - 4;
    if (span <= 8) return;

    for (var index = 0; index < packetCount; index++) {
      final phase = (animation!.value + index / packetCount) % 1.0;
      final packetX = start.dx + span * phase;
      final edgeFade = phase < 0.15 ? phase / 0.15 : (phase > 0.85 ? (1.0 - phase) / 0.15 : 1.0);
      canvas.drawCircle(
        Offset(packetX, midY),
        5.5,
        Paint()..color = color.withValues(alpha: 0.28 * edgeFade),
      );
      canvas.drawCircle(
        Offset(packetX, midY),
        3.2,
        Paint()..color = DeckColors.offWhite.withValues(alpha: 0.95 * edgeFade),
      );
    }
  }

  @override
  bool shouldRepaint(_FlowConnectorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isBlocked != isBlocked ||
      oldDelegate.packetCount != packetCount ||
      oldDelegate.animation != animation;
}

/// Finite one-shot celebratory confetti burst (settles to transparent cleanly for pumpAndSettle).
class DeckCelebrationBurst extends StatefulWidget {
  const DeckCelebrationBurst({
    required this.trigger,
    this.colors = const <Color>[
      DeckColors.coreBlue,
      DeckColors.coreRed,
      DeckColors.coreYellow,
      DeckColors.coreGreen,
      DeckColors.googleYellow,
    ],
    this.duration = DeckMotion.celebration,
    super.key,
  });

  final bool trigger;
  final List<Color> colors;
  final Duration duration;

  @override
  State<DeckCelebrationBurst> createState() => _DeckCelebrationBurstState();
}

class _DeckCelebrationBurstState extends State<DeckCelebrationBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_BurstParticle> _particles;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final random = math.Random(2026);
    _particles = List<_BurstParticle>.generate(28, (index) {
      final angle = -math.pi * (0.15 + random.nextDouble() * 0.7);
      final speed = 130 + random.nextDouble() * 210;
      return _BurstParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 60,
        size: 6 + random.nextDouble() * 6,
        spin: (random.nextDouble() - 0.5) * 8,
        color: widget.colors[index % widget.colors.length],
        isDiamond: index.isEven,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (widget.trigger && DeckMotion.shouldAnimate(context)) {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void didUpdateWidget(DeckCelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.trigger && widget.trigger && DeckMotion.shouldAnimate(context)) {
      unawaited(_controller.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.trigger) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CelebrationBurstPainter(animation: _controller, particles: _particles),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _BurstParticle {
  const _BurstParticle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.color,
    required this.isDiamond,
  });

  final double vx;
  final double vy;
  final double size;
  final double spin;
  final Color color;
  final bool isDiamond;
}

class _CelebrationBurstPainter extends CustomPainter {
  _CelebrationBurstPainter({required this.animation, required this.particles}) : super(repaint: animation);

  final Animation<double> animation;
  final List<_BurstParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1) return;

    final opacity = t < 0.6 ? 1.0 : (1.0 - (t - 0.6) / 0.4).clamp(0.0, 1.0);
    final origin = Offset(size.width * 0.5, size.height * 0.38);
    const gravity = 280.0;

    for (final particle in particles) {
      final dx = origin.dx + particle.vx * t;
      final dy = origin.dy + particle.vy * t + 0.5 * gravity * t * t;
      final paint = Paint()..color = particle.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(particle.spin * t);
      if (particle.isDiamond) {
        canvas.rotate(math.pi / 4);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: particle.size, height: particle.size),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, particle.size * 0.5, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationBurstPainter oldDelegate) => false;
}

/// Subtle one-shot tilt wiggle cue that settles back to exact 0 radians.
class DeckPlayfulWiggle extends StatefulWidget {
  const DeckPlayfulWiggle({
    required this.child,
    this.delay = const Duration(milliseconds: 450),
    this.duration = const Duration(milliseconds: 520),
    this.maxRadians = 0.024,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double maxRadians;

  @override
  State<DeckPlayfulWiggle> createState() => _DeckPlayfulWiggleState();
}

class _DeckPlayfulWiggleState extends State<DeckPlayfulWiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _angle;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    final totalMs = total.inMilliseconds;
    _controller = AnimationController(
      vsync: this,
      duration: totalMs > 0 ? total : const Duration(milliseconds: 1),
    );
    final startFraction = totalMs > 0 ? (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.98) : 0.0;
    final r = widget.maxRadians;
    _angle = _controller.drive(
      TweenSequence<double>(<TweenSequenceItem<double>>[
        TweenSequenceItem<double>(tween: Tween<double>(begin: 0, end: -r), weight: 22),
        TweenSequenceItem<double>(tween: Tween<double>(begin: -r, end: r), weight: 32),
        TweenSequenceItem<double>(tween: Tween<double>(begin: r, end: -r * 0.45), weight: 26),
        TweenSequenceItem<double>(tween: Tween<double>(begin: -r * 0.45, end: 0), weight: 20),
      ]).chain(CurveTween(curve: Interval(startFraction, 1, curve: Curves.easeInOut))),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context) && _controller.duration!.inMilliseconds > 1) {
      unawaited(_controller.forward());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _angle,
      child: widget.child,
      builder: (context, child) => Transform.rotate(angle: _angle.value, child: child),
    );
  }
}
