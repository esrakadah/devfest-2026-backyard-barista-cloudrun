import 'dart:async';
import 'dart:math' as math;

import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:flutter/material.dart';

/// A stop along the DevFest 2026 five-city tour track rendered on Slide 03.
@immutable
class TourStopData {
  const TourStopData({
    required this.city,
    required this.date,
    required this.roleLine,
    required this.metricLine,
    required this.color,
    this.isCurrent = false,
    this.nodeScale = 1.0,
  });

  final String city;
  final String date;
  final String roleLine;
  final String metricLine;
  final Color color;
  final bool isCurrent;
  final double nodeScale;
}

/// Connected horizontal five-city milestone track with compact top-aligned cards.
class TourMilestoneTrack extends StatefulWidget {
  const TourMilestoneTrack({required this.stops, super.key});

  final List<TourStopData> stops;

  @override
  State<TourMilestoneTrack> createState() => _TourMilestoneTrackState();
}

class _TourMilestoneTrackState extends State<TourMilestoneTrack> with TickerProviderStateMixin {
  static const Duration _routeDelay = Duration(milliseconds: 60);
  static const Duration _routeDuration = Duration(milliseconds: 950);

  late final AnimationController _routeController;
  late final Animation<double> _routeProgress;
  AnimationController? _beaconController;
  bool _entranceInitialized = false;
  bool _animateAmbient = false;

  @override
  void initState() {
    super.initState();
    final total = _routeDelay + _routeDuration;
    _routeController = AnimationController(vsync: this, duration: total);
    final startFraction = _routeDelay.inMilliseconds / total.inMilliseconds;
    _routeProgress = _routeController.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: DeckMotion.smooth)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_entranceInitialized) {
      _entranceInitialized = true;
      if (DeckMotion.shouldAnimate(context)) {
        unawaited(_routeController.forward());
      } else {
        _routeController.value = 1;
      }
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    final shouldRun = DeckMotion.ambientEnabled(context);
    if (shouldRun == _animateAmbient) return;
    _animateAmbient = shouldRun;
    if (shouldRun) {
      _beaconController ??= AnimationController(vsync: this, duration: DeckMotion.pulseCycle);
      unawaited(_beaconController!.repeat());
    } else {
      _beaconController?.stop();
    }
  }

  @override
  void dispose() {
    _routeController.dispose();
    _beaconController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stops = widget.stops;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 196,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _TourTrackPainter(
                stops: stops,
                progress: _routeProgress,
                beacon: _animateAmbient ? _beaconController : null,
              ),
              child: Row(
                children: [
                  for (var index = 0; index < stops.length; index++)
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 60 + index * 95),
                        duration: DeckMotion.fast,
                        offset: const Offset(0, 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              stops[index].date,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: DeckFonts.mono,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: stops[index].isCurrent ? DeckColors.googleYellow : stops[index].color,
                              ),
                            ),
                            const SizedBox(height: 64),
                            Text(
                              stops[index].city,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: DeckFonts.sans,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: stops[index].isCurrent ? DeckColors.googleYellow : DeckColors.offWhite,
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
        ),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < stops.length; index++) ...[
              if (index > 0) const SizedBox(width: 14),
              Expanded(
                child: DeckReveal(
                  delay: Duration(milliseconds: 120 + index * 110),
                  child: _StopCard(stop: stops[index]),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _TourTrackPainter extends CustomPainter {
  _TourTrackPainter({
    required this.stops,
    required this.progress,
    required this.beacon,
  }) : super(repaint: Listenable.merge(<Listenable?>[progress, beacon]));

  final List<TourStopData> stops;
  final Animation<double> progress;
  final Animation<double>? beacon;

  @override
  void paint(Canvas canvas, Size size) {
    if (stops.isEmpty) return;
    final segmentWidth = size.width / stops.length;
    final lineY = size.height * 0.46;
    final firstX = segmentWidth * 0.5;
    final lastX = size.width - segmentWidth * 0.5;
    final routeFraction = progress.value.clamp(0.0, 1.0);
    final currentLineX = firstX + (lastX - firstX) * routeFraction;

    final trackPaint = Paint()
      ..color = DeckColors.outlineLight
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(firstX, lineY), Offset(lastX, lineY), trackPaint);

    for (var index = 1; index < stops.length; index++) {
      final stop = stops[index];
      final center = Offset(segmentWidth * (index + 0.5), lineY);
      final previousCenter = Offset(segmentWidth * (index - 0.5), lineY);
      if (currentLineX <= previousCenter.dx) continue;

      final segmentEnd = Offset(math.min(center.dx, currentLineX), lineY);
      final activeSegmentPaint = Paint()
        ..shader = LinearGradient(
          colors: [stops[index - 1].color, stop.color],
        ).createShader(Rect.fromPoints(previousCenter, center))
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(previousCenter, segmentEnd, activeSegmentPaint);
    }

    for (var index = 0; index < stops.length; index++) {
      final stop = stops[index];
      final center = Offset(segmentWidth * (index + 0.5), lineY);
      final nodeRatio = stops.length > 1 ? index / (stops.length - 1) : 0.0;
      final nodeRaw = ((routeFraction - nodeRatio * 0.82) / 0.18).clamp(0.0, 1.0);
      if (nodeRaw <= 0.01) continue;

      final popScale = DeckMotion.pop.transform(nodeRaw);
      final radius = 16 * stop.nodeScale * popScale;

      if (stop.isCurrent && beacon != null && nodeRaw >= 0.99) {
        final beaconPhase = Curves.easeOut.transform(beacon!.value);
        final beaconAlpha = 0.50 * (1.0 - beaconPhase);
        if (beaconAlpha > 0.01) {
          canvas.drawCircle(
            center,
            radius + 6 + 24 * beaconPhase,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = stop.color.withValues(alpha: beaconAlpha),
          );
        }
      }

      if (stop.isCurrent || stop.nodeScale > 1.05) {
        canvas.drawCircle(
          center,
          radius + 11 * popScale,
          Paint()..color = stop.color.withValues(alpha: (stop.isCurrent ? 0.25 : 0.16) * nodeRaw),
        );
      }
      canvas.drawCircle(center, radius + 3, Paint()..color = DeckColors.navy);
      canvas.drawCircle(center, radius, Paint()..color = stop.color);
      canvas.drawCircle(center, 6 * popScale, Paint()..color = DeckColors.navy);
    }
  }

  @override
  bool shouldRepaint(covariant _TourTrackPainter oldDelegate) =>
      oldDelegate.stops != stops || oldDelegate.progress != progress || oldDelegate.beacon != beacon;
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop});

  final TourStopData stop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: stop.isCurrent ? DeckColors.surfaceElevated : DeckColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: stop.isCurrent ? DeckColors.googleYellow : stop.color.withValues(alpha: 0.42),
          width: stop.isCurrent ? 2.2 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: stop.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              stop.roleLine,
              style: TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: stop.color,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            stop.metricLine,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: stop.isCurrent ? DeckColors.googleYellow : DeckColors.offWhite,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// One stage in the build-to-hall pipeline rendered on Slide 09.
@immutable
class PipelineStageData {
  const PipelineStageData({
    required this.step,
    required this.tool,
    required this.artifact,
    required this.metric,
    required this.icon,
    required this.color,
  });

  final int step;
  final String tool;
  final String artifact;
  final String metric;
  final IconData icon;
  final Color color;
}

/// Horizontal 4-stage pipeline flow plus test bar and pivot banner for Slide 09.
class BuildPipelineFlow extends StatelessWidget {
  const BuildPipelineFlow({
    required this.stages,
    required this.testLabel,
    required this.pivotLine,
    super.key,
  });

  final List<PipelineStageData> stages;
  final String testLabel;
  final String pivotLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 7,
          child: Center(
            child: SizedBox(
              height: 360,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < stages.length; index++) ...[
                    if (index > 0)
                      SizedBox(
                        width: 42,
                        child: Center(
                          child: DeckReveal(
                            delay: Duration(milliseconds: 105 + (index - 1) * 90),
                            duration: DeckMotion.fast,
                            offset: Offset.zero,
                            child: const DeckFlowConnector(
                              color: DeckColors.googleYellow,
                              width: 40,
                              height: 28,
                              packetCount: 1,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: DeckReveal(
                        delay: Duration(milliseconds: 60 + index * 90),
                        offset: const Offset(DeckMotion.slideNudge, 0),
                        child: _PipelineStageNode(stage: stages[index]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: DeckReveal(
                delay: const Duration(milliseconds: 420),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  decoration: BoxDecoration(
                    color: DeckColors.googleGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.7), width: 1.8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: DeckColors.googleGreen, size: 34),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              testLabel,
                              style: const TextStyle(
                                fontFamily: DeckFonts.sans,
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: DeckColors.googleGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DeckProgressSweep(
                              ratio: 1,
                              delay: const Duration(milliseconds: 480),
                              duration: const Duration(milliseconds: 620),
                              builder: (context, animatedRatio) => ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: animatedRatio,
                                  minHeight: 8,
                                  backgroundColor: DeckColors.surfaceInset,
                                  valueColor: const AlwaysStoppedAnimation<Color>(DeckColors.googleGreen),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: DeckReveal(
                delay: const Duration(milliseconds: 640),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  decoration: BoxDecoration(
                    color: DeckColors.googleYellow.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.75), width: 1.8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.groups_rounded, color: DeckColors.googleYellow, size: 34),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          pivotLine,
                          style: const TextStyle(
                            fontFamily: DeckFonts.sans,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: DeckColors.googleYellow,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PipelineStageNode extends StatelessWidget {
  const _PipelineStageNode({required this.stage});

  final PipelineStageData stage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: stage.color.withValues(alpha: 0.55), width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: stage.color, borderRadius: BorderRadius.circular(12)),
                child: Icon(stage.icon, color: DeckColors.navy, size: 26),
              ),
              const SizedBox(width: 12),
              Text(
                '${stage.step}/4',
                style: TextStyle(
                  fontFamily: DeckFonts.mono,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: stage.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            stage.tool,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: stage.color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            stage.artifact,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
              height: 1.2,
            ),
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: DeckColors.surfaceInset,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DeckColors.outline),
            ),
            child: Text(
              stage.metric,
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 21,
                fontWeight: FontWeight.w600,
                color: DeckColors.offWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One row in the five-boundary roadmap on Slide 10 without solution spoilers.
@immutable
class BoundaryItemData {
  const BoundaryItemData({
    required this.number,
    required this.area,
    required this.question,
    required this.color,
  });

  final int number;
  final String area;
  final String question;
  final Color color;
}

/// Full-width 5-row problem roadmap connecting Slide 07 gameplay to Rules 1-5.
class BoundaryMapList extends StatelessWidget {
  const BoundaryMapList({required this.items, super.key});

  final List<BoundaryItemData> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < items.length; index++) ...[
          Expanded(
            child: DeckReveal(
              delay: Duration(milliseconds: 80 + index * 60),
              offset: const Offset(20, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: DeckColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: items[index].color.withValues(alpha: 0.45), width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: items[index].color, shape: BoxShape.circle),
                      child: Text(
                        '${items[index].number}',
                        style: const TextStyle(
                          fontFamily: DeckFonts.mono,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.navy,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    SizedBox(
                      width: 260,
                      child: PillTag(label: items[index].area, color: items[index].color),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        items[index].question,
                        style: const TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.offWhite,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: items[index].color.withValues(alpha: 0.7), size: 24),
                  ],
                ),
              ),
            ),
          ),
          if (index < items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Dual-lane Open Relay vs Intent-Only BFF diagram with 20x wire comparison for Slide 11.
class OpenRelayVsBffDiagram extends StatelessWidget {
  const OpenRelayVsBffDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 35,
          child: DeckReveal(
            delay: const Duration(milliseconds: 60),
            child: DiagramPanel(
              label: 'ESKİ · OPEN RELAY PROXY',
              tag: 'İSTEMCİ KURALI YAZAR',
              accentColor: DeckColors.googleRed,
              child: _laneRow(
                accent: DeckColors.googleRed,
                nodes: const [
                  ('Tarayıcı / curl', Icons.public_rounded),
                  ('1.583 B ham prompt', Icons.warning_amber_rounded),
                  ('nginx + key', Icons.dns_rounded),
                  ('Gemini', Icons.auto_awesome_rounded),
                ],
                verdict: '5 yıldız!',
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          flex: 15,
          child: DeckReveal(
            delay: const Duration(milliseconds: 200),
            duration: DeckMotion.fast,
            offset: const Offset(0, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: DeckColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: DeckColors.outlineLight),
              ),
              child: Row(
                children: [
                  const Text(
                    'HAT BOYUTU',
                    style: TextStyle(
                      fontFamily: DeckFonts.mono,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _sizeBarRow(label: '1.583 B', ratio: 1, color: DeckColors.googleRed),
                        const SizedBox(height: 8),
                        _sizeBarRow(label: '78 B', ratio: 78 / 1583, color: DeckColors.googleGreen),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  const DeckReveal(
                    delay: Duration(milliseconds: 760),
                    duration: DeckMotion.fast,
                    offset: Offset.zero,
                    initialScale: 0.72,
                    curve: DeckMotion.pop,
                    child: PillTag(
                      label: '20x KÜÇÜK İSTEK',
                      color: DeckColors.googleYellow,
                      icon: Icons.compress_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          flex: 38,
          child: DeckReveal(
            delay: const Duration(milliseconds: 380),
            child: DiagramPanel(
              label: 'YENİ · INTENT-ONLY BFF',
              tag: 'SUNUCU KURALI VERİR',
              accentColor: DeckColors.googleGreen,
              child: _laneRow(
                accent: DeckColors.googleGreen,
                nodes: const [
                  ('Tarayıcı', Icons.phone_android_rounded),
                  ('78 B ID', Icons.tag_rounded),
                  ('400 Allowlist', Icons.shield_rounded),
                  ('BFF + Key', Icons.lock_rounded),
                  ('422 Tuz Guard', Icons.gpp_good_rounded),
                ],
                verdict: '1 yıldız',
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        DeckReveal(
          delay: const Duration(milliseconds: 620),
          offset: const Offset(0, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: DeckColors.surfaceElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.45)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_user_rounded, color: DeckColors.googleBlue, size: 24),
                SizedBox(width: 12),
                Text(
                  'Girişli mobil uygulama olsaydı: Firebase AI Logic + App Check',
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _laneRow({
    required Color accent,
    required List<(String, IconData)> nodes,
    required String verdict,
  }) {
    return Row(
      children: [
        for (var index = 0; index < nodes.length; index++) ...[
          if (index > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: DeckFlowConnector(color: accent, width: 32, height: 24, packetCount: 1),
            ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: DeckColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withValues(alpha: 0.5)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(nodes[index].$2, color: accent, size: 28),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      nodes[index].$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.offWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: DeckFlowConnector(color: accent, width: 34, height: 24, packetCount: 1),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent, width: 1.8),
          ),
          child: Text(
            verdict,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sizeBarRow({required String label, required double ratio, required Color color}) {
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 20, fontWeight: FontWeight.w700, color: color),
          ),
        ),
        Expanded(
          child: DeckProgressSweep(
            ratio: ratio,
            delay: const Duration(milliseconds: 260),
            duration: const Duration(milliseconds: 700),
            builder: (context, animatedRatio) => LayoutBuilder(
              builder: (context, constraints) {
                final fillFraction = ratio > 0 ? (animatedRatio / ratio).clamp(0.0, 1.0) : 0.0;
                final barWidth =
                    fillFraction <= 0 ? 0.0 : math.max<double>(18 * fillFraction, constraints.maxWidth * animatedRatio);
                return Container(
                  height: 16,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(999)),
                  child: Container(
                    width: barWidth,
                    height: 16,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// CustomPaint heap-pointer identity comparison for const vs non-const OrderEvaluating (Slide 15).
class HeapIdentityDiagram extends StatefulWidget {
  const HeapIdentityDiagram({super.key});

  @override
  State<HeapIdentityDiagram> createState() => _HeapIdentityDiagramState();
}

class _HeapIdentityDiagramState extends State<HeapIdentityDiagram> with TickerProviderStateMixin {
  static const Duration _entranceDelay = Duration(milliseconds: 220);
  static const Duration _entranceDuration = Duration(milliseconds: 950);

  late final AnimationController _entranceController;
  late final Animation<double> _progress;
  AnimationController? _pulseController;
  bool _entranceInitialized = false;
  bool _animateAmbient = false;

  @override
  void initState() {
    super.initState();
    final total = _entranceDelay + _entranceDuration;
    _entranceController = AnimationController(vsync: this, duration: total);
    final startFraction = _entranceDelay.inMilliseconds / total.inMilliseconds;
    _progress = _entranceController.drive(
      CurveTween(curve: Interval(startFraction, 1)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_entranceInitialized) {
      _entranceInitialized = true;
      if (DeckMotion.shouldAnimate(context)) {
        unawaited(_entranceController.forward());
      } else {
        _entranceController.value = 1;
      }
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    final shouldRun = DeckMotion.ambientEnabled(context);
    if (shouldRun == _animateAmbient) return;
    _animateAmbient = shouldRun;
    if (shouldRun) {
      _pulseController ??= AnimationController(vsync: this, duration: DeckMotion.pulseCycle);
      unawaited(_pulseController!.repeat());
    } else {
      _pulseController?.stop();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulse = _animateAmbient ? _pulseController : null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _HeapPane(isFixed: false, progress: _progress, pulse: pulse)),
        const SizedBox(width: 18),
        Expanded(child: _HeapPane(isFixed: true, progress: _progress, pulse: pulse)),
      ],
    );
  }
}

class _HeapPane extends StatelessWidget {
  const _HeapPane({required this.isFixed, required this.progress, required this.pulse});

  final bool isFixed;
  final Animation<double> progress;
  final Animation<double>? pulse;

  @override
  Widget build(BuildContext context) {
    final accent = isFixed ? DeckColors.googleGreen : DeckColors.googleRed;
    return DiagramPanel(
      label: isFixed ? 'NON-CONST · HER ÇAĞRI YENİ ADRES' : 'CONST · TEK STATİK ÖRNEK',
      tag: isFixed ? 'identical() == false' : 'identical() == true',
      accentColor: accent,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _HeapPainter(
            isFixed: isFixed,
            accent: accent,
            progress: progress,
            pulse: pulse,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _HeapPainter extends CustomPainter {
  _HeapPainter({
    required this.isFixed,
    required this.accent,
    required this.progress,
    required this.pulse,
  }) : super(repaint: Listenable.merge(<Listenable?>[progress, pulse]));

  final bool isFixed;
  final Color accent;
  final Animation<double> progress;
  final Animation<double>? pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final totalT = progress.value.clamp(0.0, 1.0);
    final stageA = DeckMotion.smooth.transform((totalT / 0.35).clamp(0.0, 1.0));
    final stageB = DeckMotion.smooth.transform(((totalT - 0.35) / 0.35).clamp(0.0, 1.0));
    final stageC = DeckMotion.smooth.transform(((totalT - 0.70) / 0.30).clamp(0.0, 1.0));

    final leftBoxRect1 = Rect.fromLTWH(10, size.height * 0.14, 175, 48);
    final leftBoxRect2 = Rect.fromLTWH(10, size.height * 0.58, 175, 48);
    if (stageA > 0.01) {
      _drawBox(canvas, leftBoxRect1, 'Sipariş #1', DeckColors.offWhite, opacity: stageA);
      _drawBox(canvas, leftBoxRect2, 'Sipariş #2', DeckColors.googleYellow, opacity: stageA);
    }

    final midX = size.width * 0.44;
    if (!isFixed) {
      final sharedRect = Rect.fromLTWH(midX, size.height * 0.34, 155, 56);
      if (stageB > 0.01) {
        _drawAnimatedArrow(
          canvas,
          Offset(leftBoxRect1.right, leftBoxRect1.center.dy),
          Offset(sharedRect.left, sharedRect.center.dy - 10),
          accent,
          stageB,
        );
        _drawAnimatedArrow(
          canvas,
          Offset(leftBoxRect2.right, leftBoxRect2.center.dy),
          Offset(sharedRect.left, sharedRect.center.dy + 10),
          accent,
          stageB,
        );
        final midOpacity = ((stageB - 0.30) / 0.70).clamp(0.0, 1.0);
        if (midOpacity > 0.01) {
          _drawBox(canvas, sharedRect, 'Heap #0x104', accent, filled: true, opacity: midOpacity);
        }
      }

      if (pulse != null && totalT >= 0.99) {
        final ringPhase = Curves.easeOut.transform(pulse!.value);
        final ringAlpha = 0.46 * (1.0 - ringPhase);
        if (ringAlpha > 0.01) {
          final ringRect = RRect.fromRectAndRadius(
            sharedRect.inflate(10.0 * ringPhase),
            Radius.circular(10 + 6 * ringPhase),
          );
          canvas.drawRRect(
            ringRect,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4
              ..color = accent.withValues(alpha: ringAlpha),
          );
        }
      }

      if (stageC > 0.01) {
        final resultRect = Rect.fromLTWH(size.width - 210, size.height * 0.30, 200, 68);
        _drawAnimatedArrow(
          canvas,
          Offset(sharedRect.right, sharedRect.center.dy),
          Offset(resultRect.left, resultRect.center.dy),
          accent,
          stageC,
        );
        final outOpacity = ((stageC - 0.25) / 0.75).clamp(0.0, 1.0);
        if (outOpacity > 0.01) {
          _drawBox(canvas, resultRect, 'ESKİ CEVAP\nYAZILIR!', accent, bold: true, opacity: outOpacity);
        }
      }
    } else {
      final rect1 = Rect.fromLTWH(midX, size.height * 0.14, 155, 48);
      final rect2 = Rect.fromLTWH(midX, size.height * 0.58, 155, 48);
      if (stageB > 0.01) {
        _drawAnimatedArrow(
          canvas,
          Offset(leftBoxRect1.right, leftBoxRect1.center.dy),
          Offset(rect1.left, rect1.center.dy),
          DeckColors.mutedText,
          stageB,
        );
        _drawAnimatedArrow(
          canvas,
          Offset(leftBoxRect2.right, leftBoxRect2.center.dy),
          Offset(rect2.left, rect2.center.dy),
          accent,
          stageB,
        );
        final midOpacity = ((stageB - 0.30) / 0.70).clamp(0.0, 1.0);
        if (midOpacity > 0.01) {
          _drawBox(canvas, rect1, 'Heap #0x104', DeckColors.mutedText, opacity: midOpacity);
          _drawBox(canvas, rect2, 'Heap #0x208', accent, filled: true, opacity: midOpacity);
        }
      }

      final dropRect = Rect.fromLTWH(size.width - 216, size.height * 0.10, 208, 66);
      final activeRect = Rect.fromLTWH(size.width - 216, size.height * 0.56, 208, 52);
      if (stageC > 0.01) {
        _drawAnimatedArrow(
          canvas,
          Offset(rect1.right, rect1.center.dy),
          Offset(dropRect.left, dropRect.center.dy),
          DeckColors.googleYellow,
          stageC,
        );
        _drawAnimatedArrow(
          canvas,
          Offset(rect2.right, rect2.center.dy),
          Offset(activeRect.left, activeRect.center.dy),
          accent,
          stageC,
        );
        final outOpacity = ((stageC - 0.25) / 0.75).clamp(0.0, 1.0);
        if (outOpacity > 0.01) {
          _drawBox(
            canvas,
            dropRect,
            'ESKİ FUTURE\nDÜŞER (!= 0x208)',
            DeckColors.googleYellow,
            bold: true,
            opacity: outOpacity,
          );
          _drawBox(canvas, activeRect, 'AKTİF _order', accent, filled: true, bold: true, opacity: outOpacity);
        }
      }

      if (pulse != null && totalT >= 0.99) {
        final calmBreath = 0.5 - 0.5 * math.cos(pulse!.value * 2 * math.pi);
        final ringRect = RRect.fromRectAndRadius(
          activeRect.inflate(6.0 + 4.0 * calmBreath),
          const Radius.circular(14),
        );
        canvas.drawRRect(
          ringRect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = accent.withValues(alpha: 0.22 + 0.22 * calmBreath),
        );
      }
    }
  }

  void _drawBox(
    Canvas canvas,
    Rect rect,
    String text,
    Color color, {
    bool filled = false,
    bool bold = false,
    double opacity = 1.0,
  }) {
    final baseFill =
        filled ? color.withValues(alpha: 0.22 * opacity) : DeckColors.surfaceElevated.withValues(alpha: opacity);
    final fillPaint = Paint()..color = baseFill;
    final strokePaint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, strokePaint);
    final textColor = (filled || bold ? color : DeckColors.offWhite).withValues(alpha: opacity);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: bold ? DeckFonts.sans : DeckFonts.mono,
          fontSize: bold ? 20 : 19,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 12);
    painter.paint(canvas, Offset(rect.center.dx - painter.width / 2, rect.center.dy - painter.height / 2));
  }

  void _drawAnimatedArrow(Canvas canvas, Offset start, Offset end, Color color, double progressFraction) {
    final currentEnd = Offset.lerp(start, end, progressFraction)!;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, currentEnd, paint);
    final headScale = (progressFraction * 3.0).clamp(0.0, 1.0);
    if (headScale <= 0.05) return;
    final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
    final arrowLen = 9.0 * headScale;
    final path = Path()
      ..moveTo(currentEnd.dx, currentEnd.dy)
      ..lineTo(currentEnd.dx - arrowLen * math.cos(angle - 0.5), currentEnd.dy - arrowLen * math.sin(angle - 0.5))
      ..lineTo(currentEnd.dx - arrowLen * math.cos(angle + 0.5), currentEnd.dy - arrowLen * math.sin(angle + 0.5))
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: headScale));
  }

  @override
  bool shouldRepaint(covariant _HeapPainter oldDelegate) =>
      oldDelegate.isFixed != isFixed ||
      oldDelegate.accent != accent ||
      oldDelegate.progress != progress ||
      oldDelegate.pulse != pulse;
}

/// Three-track async coalescing swimlane timeline (t=0s..6s) for Slide 16.
class CoalescingSwimlaneDiagram extends StatefulWidget {
  const CoalescingSwimlaneDiagram({super.key});

  @override
  State<CoalescingSwimlaneDiagram> createState() => _CoalescingSwimlaneDiagramState();
}

class _CoalescingSwimlaneDiagramState extends State<CoalescingSwimlaneDiagram> with SingleTickerProviderStateMixin {
  static const Duration _delay = Duration(milliseconds: 200);
  static const Duration _duration = Duration(milliseconds: 1100);

  late final AnimationController _controller;
  late final Animation<double> _timeProgress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = _delay + _duration;
    _controller = AnimationController(vsync: this, duration: total);
    final startFraction = _delay.inMilliseconds / total.inMilliseconds;
    _timeProgress = _controller.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: DeckMotion.smooth)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context)) {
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
    return DiagramPanel(
      label: 'WRITE COALESCING ZAMAN ÇİZELGESİ',
      tag: 't = 0 sn .. 6 sn',
      accentColor: DeckColors.googleBlue,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SwimlanePainter(timeProgress: _timeProgress),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SwimlanePainter extends CustomPainter {
  _SwimlanePainter({required this.timeProgress}) : super(repaint: timeProgress);

  final Animation<double> timeProgress;

  @override
  void paint(Canvas canvas, Size size) {
    const labelWidth = 148.0;
    final trackWidth = size.width - labelWidth - 20;
    final rowHeight = size.height / 3.4;
    final playheadProgress = timeProgress.value.clamp(0.0, 1.0);

    final tracks = [
      ('SERVİSLER', DeckColors.offWhite),
      ('BAYRAKLAR', DeckColors.googleYellow),
      ('FIRESTORE', DeckColors.googleGreen),
    ];

    for (var index = 0; index < tracks.length; index++) {
      final centerY = rowHeight * (index + 0.65);
      _paintText(
        canvas,
        tracks[index].$1,
        Offset(4, centerY - 12),
        color: tracks[index].$2,
        size: 20,
        bold: true,
        mono: true,
      );
      canvas.drawLine(
        Offset(labelWidth, centerY),
        Offset(labelWidth + trackWidth, centerY),
        Paint()
          ..color = DeckColors.outlineLight.withValues(alpha: 0.45)
          ..strokeWidth = 2,
      );
    }

    double xAt(double ratio) => labelWidth + trackWidth * ratio;

    // Subtle vertical cyan playhead sweeping t=0..6s and fading cleanly at 1.0.
    final playheadAlpha = playheadProgress < 0.06
        ? playheadProgress / 0.06
        : (playheadProgress > 0.88 ? (1.0 - playheadProgress) / 0.12 : 1.0);
    if (playheadAlpha > 0.01) {
      final playheadX = xAt(playheadProgress);
      canvas.drawLine(
        Offset(playheadX, 12),
        Offset(playheadX, size.height - 12),
        Paint()
          ..color = DeckColors.halftoneBlue.withValues(alpha: 0.55 * playheadAlpha)
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(
        Offset(playheadX, 12),
        4.5,
        Paint()..color = DeckColors.halftoneBlue.withValues(alpha: 0.85 * playheadAlpha),
      );
    }

    double unlock(double triggerRatio, {double span = 0.09}) {
      return ((playheadProgress - triggerRatio) / span).clamp(0.0, 1.0);
    }

    // Row 1: Servisler (+100 events)
    final row1Y = rowHeight * 0.65;
    _drawEventPill(canvas, Offset(xAt(0.08), row1Y), '+100 (0s)', DeckColors.googleBlue, unlock(0.04));
    _drawEventPill(canvas, Offset(xAt(0.28), row1Y), '+100 (0.6s)', DeckColors.googleBlue, unlock(0.25));
    _drawEventPill(canvas, Offset(xAt(0.48), row1Y), '+100 (1.4s)', DeckColors.googleBlue, unlock(0.45));

    // Row 2: Bayraklar (_isSending bar 0..3s + _hasUnsentTotals markers)
    final row2Y = rowHeight * 1.65;
    final barSpan = ((playheadProgress - 0.06) / 0.56).clamp(0.0, 1.0);
    if (barSpan > 0.01) {
      final flightRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(xAt(0.06), row2Y - 18, trackWidth * 0.56 * barSpan, 36),
        const Radius.circular(10),
      );
      canvas.drawRRect(flightRect, Paint()..color = DeckColors.googleYellow.withValues(alpha: 0.22));
      canvas.drawRRect(
        flightRect,
        Paint()
          ..color = DeckColors.googleYellow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.save();
      canvas.clipRRect(flightRect);
      _paintText(
        canvas,
        '_isSending = true (uçuşta)',
        Offset(flightRect.left + 14, row2Y - 11),
        color: DeckColors.googleYellow,
        size: 20,
        bold: true,
        mono: true,
      );
      canvas.restore();
    }

    final drop1 = unlock(0.27);
    final drop2 = unlock(0.47);
    _drawDot(canvas, Offset(xAt(0.28), row2Y - 26), DeckColors.googleRed, drop1);
    _drawDot(canvas, Offset(xAt(0.48), row2Y - 26), DeckColors.googleRed, drop2);
    if (drop1 > 0.01) {
      _paintText(
        canvas,
        'dirty flag = true (ara istek elendi)',
        Offset(xAt(0.20), row2Y - 56),
        color: DeckColors.offWhite.withValues(alpha: drop1),
        size: 18,
        maxWidth: size.width - xAt(0.20) - 12,
      );
    }

    // Row 3: Firestore (commit #1 100 -> commit #2 300)
    final row3Y = rowHeight * 2.65;
    _drawEventPill(canvas, Offset(xAt(0.10), row3Y), 'commit #1 (100)', DeckColors.googleGreen, unlock(0.08));
    _drawCross(canvas, Offset(xAt(0.28), row3Y), DeckColors.googleRed, drop1);
    _drawCross(canvas, Offset(xAt(0.48), row3Y), DeckColors.googleRed, drop2);
    _drawEventPill(canvas, Offset(xAt(0.76), row3Y), 'commit #2 (300 toplam)', DeckColors.googleGreen, unlock(0.72));
  }

  void _drawEventPill(Canvas canvas, Offset center, String text, Color color, double rawProgress) {
    if (rawProgress <= 0.01) return;
    final popScale = DeckMotion.pop.transform(rawProgress);
    final opacity = (rawProgress * 1.4).clamp(0.0, 1.0);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: DeckFonts.mono,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: painter.width + 22, height: 42),
      const Radius.circular(10),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(popScale);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawRRect(rect, Paint()..color = DeckColors.surfaceElevated.withValues(alpha: opacity));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy - painter.height / 2));
    canvas.restore();
  }

  void _drawDot(Canvas canvas, Offset center, Color color, double rawProgress) {
    if (rawProgress <= 0.01) return;
    final popScale = DeckMotion.pop.transform(rawProgress);
    canvas.drawCircle(center, 7 * popScale, Paint()..color = color.withValues(alpha: rawProgress));
  }

  void _drawCross(Canvas canvas, Offset center, Color color, double rawProgress) {
    if (rawProgress <= 0.01) return;
    final popScale = DeckMotion.pop.transform(rawProgress);
    final span = 9.0 * popScale;
    final paint = Paint()
      ..color = color.withValues(alpha: rawProgress)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center + Offset(-span, -span), center + Offset(span, span), paint);
    canvas.drawLine(center + Offset(span, -span), center + Offset(-span, span), paint);
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required Color color,
    required double size,
    bool bold = false,
    bool mono = false,
    double? maxWidth,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: mono ? DeckFonts.mono : DeckFonts.sans,
          fontSize: size,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth ?? double.infinity);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _SwimlanePainter oldDelegate) => oldDelegate.timeProgress != timeProgress;
}

/// Attack vectors colliding with the 59-line Firestore Rules wall on Slide 17.
class ZeroAuthFirewallDiagram extends StatelessWidget {
  const ZeroAuthFirewallDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    const vectors = [
      ('score: 99999', 'Skor <= tur x 100', 'HTTP 403'),
      ('50 tur / 10 sn', 'Hız: 1 tur / 3 sn', 'HTTP 403'),
      ('sahte startedAt', 'Sabit başlangıç zamanı', 'HTTP 403'),
      ('DELETE /scores', 'Tarayıcı silemez', 'HTTP 403'),
    ];
    return DiagramPanel(
      label: 'HİLE VEKTÖRLERİ VS FIRESTORE RULES',
      tag: 'GİRİŞSİZ DUVAR',
      accentColor: DeckColors.googleRed,
      child: Column(
        children: [
          for (var index = 0; index < vectors.length; index++) ...[
            Expanded(
              child: DeckReveal(
                delay: Duration(milliseconds: 60 + index * 100),
                offset: const Offset(-DeckMotion.slideNudge, 0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: DeckColors.googleRed.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: DeckColors.googleRed.withValues(alpha: 0.65)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.bug_report_rounded, color: DeckColors.googleRed, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  vectors[index].$1,
                                  style: const TextStyle(
                                    fontFamily: DeckFonts.mono,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: DeckColors.offWhite,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleRed, size: 24),
                    ),
                    Expanded(
                      flex: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: DeckColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.55)),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            vectors[index].$2,
                            style: const TextStyle(
                              fontFamily: DeckFonts.mono,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: DeckColors.googleBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(Icons.block_rounded, color: DeckColors.googleRed, size: 22),
                    ),
                    DeckReveal(
                      delay: Duration(milliseconds: 220 + index * 100),
                      duration: DeckMotion.fast,
                      offset: Offset.zero,
                      initialScale: 0.85,
                      curve: DeckMotion.pop,
                      child: PillTag(label: vectors[index].$3, color: DeckColors.googleRed),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          DeckReveal(
            delay: const Duration(milliseconds: 560),
            offset: const Offset(-DeckMotion.slideNudge, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: DeckColors.googleGreen.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DeckColors.googleGreen, width: 1.6),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: DeckColors.googleGreen, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Geçerli >= 3 sn tur  ->  request.time == updatedAt',
                      style: TextStyle(
                        fontFamily: DeckFonts.mono,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.offWhite,
                      ),
                    ),
                  ),
                  DeckPulseHalo(
                    color: DeckColors.googleGreen,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(999),
                    maxScale: 1.18,
                    child: const PillTag(label: '200 OK', color: DeckColors.googleGreen),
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

/// Full-width Cloud Run loopback sidecar topology diagram for Slide 18.
class CloudRunSidecarTopology extends StatelessWidget {
  const CloudRunSidecarTopology({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.55), width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DeckReveal(
            delay: Duration(milliseconds: 40),
            duration: DeckMotion.fast,
            offset: Offset(0, -8),
            child: Row(
              children: [
                DeckBadge(
                  label: 'CLOUD RUN CONTAINER · europe-west3',
                  color: DeckColors.googleGreen,
                  icon: Icons.cloud_done,
                ),
                Spacer(),
                PillTag(label: '0 STATİK JSON · KEY İMAJA GİRMEZ', color: DeckColors.googleYellow),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 4,
                  child: DeckReveal(
                    delay: const Duration(milliseconds: 140),
                    offset: const Offset(-DeckMotion.slideNudge, 0),
                    child: _topologyNode(
                      title: 'nginx :8080',
                      subtitle: 'Tek dış kapı',
                      color: DeckColors.halftoneBlue,
                      lines: const [
                        '/ -> Flutter Web',
                        '/api/leaderboard/admin/',
                        '-> 127.0.0.1:8081',
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const DeckReveal(
                  delay: Duration(milliseconds: 260),
                  duration: DeckMotion.fast,
                  offset: Offset.zero,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PillTag(label: '127.0.0.1:8081', color: DeckColors.googleYellow),
                      SizedBox(height: 8),
                      DeckFlowConnector(color: DeckColors.googleYellow, width: 84, height: 28),
                      SizedBox(height: 8),
                      Text(
                        'soket bekler\n25-leaderboard-admin.sh',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 16, color: DeckColors.offWhite),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: DeckReveal(
                    delay: const Duration(milliseconds: 360),
                    offset: const Offset(DeckMotion.slideNudge, 0),
                    child: _topologyNode(
                      title: 'admin_api.py',
                      subtitle: 'Python loopback sidecar',
                      color: DeckColors.googleGreen,
                      lines: const [
                        'hmac.compare_digest',
                        '2.0s cache + HTTP 200',
                        'Authorization: Bearer',
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const DeckReveal(
                  delay: Duration(milliseconds: 420),
                  duration: DeckMotion.fast,
                  offset: Offset.zero,
                  child: Center(
                    child: DeckFlowConnector(color: DeckColors.googleBlue, width: 40),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: DeckReveal(
                          delay: const Duration(milliseconds: 480),
                          offset: const Offset(DeckMotion.slideNudge, 0),
                          child: _gcpTarget(
                            title: 'Metadata Server',
                            detail: 'Metadata-Flavor: Google',
                            color: DeckColors.googleBlue,
                            icon: Icons.badge_rounded,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: DeckReveal(
                          delay: const Duration(milliseconds: 560),
                          offset: const Offset(DeckMotion.slideNudge, 0),
                          child: _gcpTarget(
                            title: 'Secret Manager',
                            detail: 'Admin key RAM içinde',
                            color: DeckColors.googleYellow,
                            icon: Icons.vpn_key_rounded,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: DeckReveal(
                          delay: const Duration(milliseconds: 640),
                          offset: const Offset(DeckMotion.slideNudge, 0),
                          child: _gcpTarget(
                            title: 'Firestore DB',
                            detail: 'batch 300 + isPaused',
                            color: DeckColors.googleGreen,
                            icon: Icons.storage_rounded,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topologyNode({
    required String title,
    required String subtitle,
    required Color color,
    required List<String> lines,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.65), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.dns_rounded, color: color, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 28, fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: 22, color: DeckColors.offWhite),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: DeckColors.surfaceInset,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DeckColors.outline),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        line,
                        style: const TextStyle(fontFamily: DeckFonts.mono, fontSize: 23, color: DeckColors.offWhite),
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

  Widget _gcpTarget({required String title, required String detail, required Color color, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: DeckFonts.sans, fontSize: 22, fontWeight: FontWeight.w700, color: color),
                ),
                Text(
                  detail,
                  style: const TextStyle(fontFamily: DeckFonts.mono, fontSize: 19, color: DeckColors.offWhite),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-state client circuit breaker diagram (CLOSED / OPEN / HALF-OPEN) for Slide 19.
class CircuitBreakerStateDiagram extends StatefulWidget {
  const CircuitBreakerStateDiagram({super.key});

  @override
  State<CircuitBreakerStateDiagram> createState() => _CircuitBreakerStateDiagramState();
}

class _CircuitBreakerStateDiagramState extends State<CircuitBreakerStateDiagram> with SingleTickerProviderStateMixin {
  static const Duration _cycleDuration = Duration(milliseconds: 7800);

  AnimationController? _cycleController;
  final ValueNotifier<int> _activeState = ValueNotifier<int>(-1);
  bool _animateAmbient = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbient();
  }

  void _syncAmbient() {
    final shouldRun = DeckMotion.ambientEnabled(context);
    if (shouldRun == _animateAmbient) return;
    _animateAmbient = shouldRun;
    if (shouldRun) {
      _cycleController ??= AnimationController(vsync: this, duration: _cycleDuration)..addListener(_onCycleTick);
      _activeState.value = 0;
      unawaited(_cycleController!.repeat());
    } else {
      _cycleController?.stop();
      _activeState.value = -1;
    }
  }

  void _onCycleTick() {
    final controller = _cycleController;
    if (controller == null) return;
    final next = (controller.value * 3).floor() % 3;
    if (_activeState.value != next) {
      _activeState.value = next;
    }
  }

  @override
  void dispose() {
    _cycleController?.removeListener(_onCycleTick);
    _cycleController?.dispose();
    _activeState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DiagramPanel(
      label: '30 SN CLIENT CIRCUIT BREAKER',
      tag: 'SESSİZ YENİDEN DENEME YOK',
      accentColor: DeckColors.googleYellow,
      child: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: _activeState,
              builder: (context, activeIndex, _) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DeckReveal(
                        delay: const Duration(milliseconds: 120),
                        child: _stateNode(
                          title: 'CLOSED',
                          subtitle: 'Canlı bulut',
                          color: DeckColors.googleGreen,
                          detail: 'Normal BFF akışı',
                          isActive: activeIndex == 0,
                          isAmbientCycling: activeIndex >= 0,
                        ),
                      ),
                    ),
                    const DeckReveal(
                      delay: Duration(milliseconds: 260),
                      duration: DeckMotion.fast,
                      offset: Offset(-12, 0),
                      child: _TransitionArrow(label: '2x 429\nveya 8 sn', color: DeckColors.googleRed),
                    ),
                    Expanded(
                      child: DeckReveal(
                        delay: const Duration(milliseconds: 360),
                        child: _stateNode(
                          title: 'OPEN',
                          subtitle: '0 ms Fallback',
                          color: DeckColors.googleRed,
                          detail: '3. istek: 0 HTTP',
                          isActive: activeIndex == 1,
                          isAmbientCycling: activeIndex >= 0,
                        ),
                      ),
                    ),
                    const DeckReveal(
                      delay: Duration(milliseconds: 500),
                      duration: DeckMotion.fast,
                      offset: Offset(-12, 0),
                      child: _TransitionArrow(label: '30 sn\nsonra', color: DeckColors.googleBlue),
                    ),
                    Expanded(
                      child: DeckReveal(
                        delay: const Duration(milliseconds: 600),
                        child: _stateNode(
                          title: 'HALF-OPEN',
                          subtitle: '1 Probe',
                          color: DeckColors.googleBlue,
                          detail: '200 -> CLOSED',
                          isActive: activeIndex == 2,
                          isAmbientCycling: activeIndex >= 0,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          DeckReveal(
            delay: const Duration(milliseconds: 720),
            offset: const Offset(0, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: DeckColors.googleBlue.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DeckColors.googleBlue.withValues(alpha: 0.6), width: 1.5),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_rounded, color: DeckColors.googleBlue, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '422 Tuz Guard ve Şema Hatası -> DEVREYİ AÇMAZ (CLOSED kalır)',
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.offWhite,
                      ),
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

  Widget _stateNode({
    required String title,
    required String subtitle,
    required Color color,
    required String detail,
    required bool isActive,
    required bool isAmbientCycling,
  }) {
    final borderColor = isAmbientCycling ? (isActive ? color : color.withValues(alpha: 0.42)) : color;
    final fillColor = isAmbientCycling && isActive ? color.withValues(alpha: 0.14) : DeckColors.surfaceElevated;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: DeckMotion.smooth,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 24, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(8)),
            child: Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 19, color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransitionArrow extends StatelessWidget {
  const _TransitionArrow({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 19, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 4),
          Icon(Icons.arrow_forward_rounded, color: color, size: 30),
        ],
      ),
    );
  }
}

/// 850 Phones -> 1 NAT IP -> Shared Nginx Bucket funnel for Slide 21.
class NatFunnelDiagram extends StatelessWidget {
  const NatFunnelDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return const DiagramPanel(
      label: 'SALON NAT DARBOĞAZI',
      tag: 'TEK DIŞ IP',
      accentColor: DeckColors.googleYellow,
      child: Row(
        children: [
          Expanded(
            child: DeckReveal(
              delay: Duration(milliseconds: 80),
              offset: Offset(-DeckMotion.slideNudge, 0),
              child: _FunnelBox(
                title: '850 Telefon',
                subtitle: 'Salon Wi-Fi',
                icon: Icons.devices_rounded,
                color: DeckColors.halftoneBlue,
              ),
            ),
          ),
          DeckReveal(
            delay: Duration(milliseconds: 180),
            duration: DeckMotion.fast,
            offset: Offset.zero,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: DeckFlowConnector(color: DeckColors.googleYellow, width: 34, height: 28),
            ),
          ),
          Expanded(
            child: DeckReveal(
              delay: Duration(milliseconds: 240),
              offset: Offset(-DeckMotion.slideNudge, 0),
              child: _FunnelBox(
                title: '1 Dış NAT IP',
                subtitle: 'Aynı dış IP',
                icon: Icons.router_rounded,
                color: DeckColors.googleRed,
              ),
            ),
          ),
          DeckReveal(
            delay: Duration(milliseconds: 340),
            duration: DeckMotion.fast,
            offset: Offset.zero,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: DeckFlowConnector(color: DeckColors.googleGreen, width: 34, height: 28),
            ),
          ),
          Expanded(
            child: DeckReveal(
              delay: Duration(milliseconds: 400),
              offset: Offset(-DeckMotion.slideNudge, 0),
              child: _FunnelBox(
                title: 'Sabit Kova',
                subtitle: '10r/s + burst 20',
                icon: Icons.speed_rounded,
                color: DeckColors.googleGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FunnelBox extends StatelessWidget {
  const _FunnelBox({required this.title, required this.subtitle, required this.icon, required this.color});

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subtitle,
              style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 19, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatTurkishDotInt(int value) {
  final raw = value.toString();
  if (raw.length <= 3) return raw;
  final buffer = StringBuffer();
  final firstGroup = raw.length % 3;
  if (firstGroup > 0) {
    buffer.write(raw.substring(0, firstGroup));
    if (raw.length > firstGroup) buffer.write('.');
  }
  for (var index = firstGroup; index < raw.length; index += 3) {
    if (index > firstGroup) buffer.write('.');
    buffer.write(raw.substring(index, index + 3));
  }
  return buffer.toString();
}

/// Konya live load telemetry hero card with sparkline and zero-error proof (Slide 21).
class KonyaTelemetryCard extends StatelessWidget {
  const KonyaTelemetryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return DiagramPanel(
      label: 'KONYA · 21 KASIM · 850 KİŞİ',
      tag: 'CANLI ÖLÇÜM',
      accentColor: DeckColors.googleGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeckReveal(
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              decoration: BoxDecoration(
                color: DeckColors.googleGreen.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.65), width: 1.8),
              ),
              child: Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedMetricCounter(
                        target: 3581,
                        format: _formatTurkishDotInt,
                        style: TextStyle(
                          fontFamily: DeckFonts.mono,
                          fontSize: 78,
                          fontWeight: FontWeight.w700,
                          height: 1,
                          color: DeckColors.googleGreen,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'HTTP 200 · 0 HATA',
                        style: TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.offWhite,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedMetricCounter(
                        target: 341,
                        format: (value) => '$value / dk',
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 880),
                        style: const TextStyle(
                          fontFamily: DeckFonts.mono,
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.googleYellow,
                        ),
                      ),
                      const Text(
                        '21 Kas 11:54Z zirve',
                        style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 20, color: DeckColors.offWhite),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: DeckReveal(
                    delay: Duration(milliseconds: 360),
                    child: _TelemetryBreakdownCard(
                      label: 'ZİRVE DAKİKA',
                      value: '341 / dk',
                      detail: '21 Kas 11:54Z · Cloud Logging',
                      color: DeckColors.googleYellow,
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: DeckReveal(
                    delay: Duration(milliseconds: 440),
                    child: _TelemetryBreakdownCard(
                      label: 'SABİT KOVA LİMİTİ',
                      value: '10 r/s',
                      detail: 'burst 20 · nodelay',
                      color: DeckColors.googleBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          DeckReveal(
            delay: const Duration(milliseconds: 540),
            offset: const Offset(0, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: DeckColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.55)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified_rounded, color: DeckColors.googleYellow, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Limit aşılırsa 429 -> "Yerel JSON Şeması"',
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.offWhite,
                      ),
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

class _TelemetryBreakdownCard extends StatelessWidget {
  const _TelemetryBreakdownCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceInset,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 38,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: DeckColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Proportional horizontal token vs 4,096 implicit cache threshold chart (Slide 22).
class TokenCacheScaleChart extends StatefulWidget {
  const TokenCacheScaleChart({super.key});

  @override
  State<TokenCacheScaleChart> createState() => _TokenCacheScaleChartState();
}

class _TokenCacheScaleChartState extends State<TokenCacheScaleChart> with SingleTickerProviderStateMixin {
  static const Duration _delay = Duration(milliseconds: 180);
  static const Duration _duration = Duration(milliseconds: 950);

  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final total = _delay + _duration;
    _controller = AnimationController(vsync: this, duration: total);
    final startFraction = _delay.inMilliseconds / total.inMilliseconds;
    _progress = _controller.drive(
      CurveTween(curve: Interval(startFraction, 1, curve: DeckMotion.smooth)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (DeckMotion.shouldAnimate(context)) {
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
    return DiagramPanel(
      label: 'TOKEN ÖLÇEĞİ · TEK TEPSİ VS CACHE EŞİĞİ',
      tag: '0 -> 5.000 TOKEN',
      accentColor: DeckColors.googleBlue,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _TokenRulerPainter(progress: _progress),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _TokenRulerPainter extends CustomPainter {
  _TokenRulerPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 30.0;
    const marginRight = 30.0;
    final barWidth = size.width - marginLeft - marginRight;
    final barTop = size.height * 0.42;
    const barHeight = 42.0;
    final currentProgress = progress.value.clamp(0.0, 1.0);

    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(marginLeft, barTop, barWidth, barHeight),
      const Radius.circular(12),
    );
    canvas.drawRRect(trackRect, Paint()..color = DeckColors.surfaceInset);

    final cacheStartX = marginLeft + barWidth * (4096 / 5000);
    final cacheZoneSweep = ((currentProgress - 0.55) / 0.40).clamp(0.0, 1.0);
    if (cacheZoneSweep > 0.01) {
      final fullCacheWidth = marginLeft + barWidth - cacheStartX;
      final cacheZoneRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cacheStartX, barTop, fullCacheWidth * cacheZoneSweep, barHeight),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        cacheZoneRect,
        Paint()..color = DeckColors.googleBlue.withValues(alpha: 0.25 * cacheZoneSweep),
      );
    }

    final traySweep = (currentProgress / 0.45).clamp(0.0, 1.0);
    if (traySweep > 0.01) {
      final fullTrayWidth = math.max<double>(24, barWidth * (322 / 5000));
      final trayRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(marginLeft, barTop, fullTrayWidth * traySweep, barHeight),
        const Radius.circular(10),
      );
      canvas.drawRRect(trayRect, Paint()..color = DeckColors.googleYellow);
    }

    // 4.096 threshold vertical wall drops top-to-bottom (stops cleanly above the bottom callouts)
    final lineSweep = ((currentProgress - 0.35) / 0.35).clamp(0.0, 1.0);
    if (lineSweep > 0.01) {
      final lineTopY = barTop - 36;
      final lineBottomY = barTop + barHeight + 14;
      final currentBottomY = lineTopY + (lineBottomY - lineTopY) * lineSweep;
      canvas.drawLine(
        Offset(cacheStartX, lineTopY),
        Offset(cacheStartX, currentBottomY),
        Paint()
          ..color = DeckColors.googleBlue
          ..strokeWidth = 3.5,
      );
    }

    final labelAlpha = ((currentProgress - 0.55) / 0.45).clamp(0.0, 1.0);
    if (labelAlpha <= 0.01) return;

    _drawCallout(
      canvas,
      title: '0 tok',
      subtitle: 'Dart ön filtre',
      x: marginLeft,
      y: barTop + barHeight + 22,
      color: DeckColors.googleGreen,
      alpha: labelAlpha,
    );
    _drawCallout(
      canvas,
      title: '322 token',
      subtitle: 'Tek tepsi · cache tetiklemez',
      x: marginLeft,
      y: barTop - 62,
      color: DeckColors.googleYellow,
      alpha: labelAlpha,
    );
    _drawCallout(
      canvas,
      title: '4.096 tok eşiği',
      subtitle: '2026 Implicit Cache (%75-95 indirim)',
      x: cacheStartX - 18,
      y: barTop + barHeight + 22,
      color: DeckColors.googleBlue,
      alignRight: true,
      alpha: labelAlpha,
    );
    _drawCallout(
      canvas,
      title: '5.000+',
      subtitle: 'Büyük katalog / RAG',
      x: marginLeft + barWidth - 210,
      y: barTop - 62,
      color: DeckColors.offWhite,
      alpha: labelAlpha,
    );
  }

  void _drawCallout(
    Canvas canvas, {
    required String title,
    required String subtitle,
    required double x,
    required double y,
    required Color color,
    bool alignRight = false,
    double alpha = 1.0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$title\n',
            style: TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: alpha),
            ),
          ),
          TextSpan(
            text: subtitle,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 20,
              color: DeckColors.offWhite.withValues(alpha: alpha),
            ),
          ),
        ],
      ),
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      textDirection: TextDirection.ltr,
    )..layout();
    final drawX = alignRight ? math.max<double>(16, x - painter.width) : x;
    painter.paint(canvas, Offset(drawX, y));
  }

  @override
  bool shouldRepaint(covariant _TokenRulerPainter oldDelegate) => oldDelegate.progress != progress;
}

/// One paired JS vs Wasm metric row on Slide 23.
@immutable
class WasmMetricRowData {
  const WasmMetricRowData({
    required this.label,
    required this.jsLabel,
    required this.wasmLabel,
    required this.jsRatio,
    required this.wasmRatio,
    required this.deltaTag,
    required this.deltaColor,
  });

  final String label;
  final String jsLabel;
  final String wasmLabel;
  final double jsRatio;
  final double wasmRatio;
  final String deltaTag;
  final Color deltaColor;
}

/// Grouped horizontal JS/CanvasKit vs --wasm benchmark bar chart for Slide 23.
class WasmBenchmarkBarChart extends StatelessWidget {
  const WasmBenchmarkBarChart({required this.rows, super.key});

  final List<WasmMetricRowData> rows;

  @override
  Widget build(BuildContext context) {
    return DiagramPanel(
      label: 'CANVASKIT (PROD) VS --WASM / SKWASM',
      tag: 'AYNI MAKİNEDE ÖLÇÜLDÜ',
      accentColor: DeckColors.googleBlue,
      child: Column(
        children: [
          const DeckReveal(
            delay: Duration(milliseconds: 60),
            duration: DeckMotion.fast,
            offset: Offset(0, 10),
            child: Row(
              children: [
                _LegendDot(label: 'JS / CanvasKit (Prod)', color: DeckColors.googleGreen),
                SizedBox(width: 28),
                _LegendDot(label: '--wasm / Skwasm', color: DeckColors.googleYellow),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < rows.length; index++) ...[
            Expanded(
              child: DeckReveal(
                delay: Duration(milliseconds: 80 + index * 80),
                offset: const Offset(DeckMotion.slideNudge, 0),
                child: _BenchmarkRowWidget(row: rows[index], rowIndex: index),
              ),
            ),
            if (index < rows.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(fontFamily: DeckFonts.sans, fontSize: 21, fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}

class _BenchmarkRowWidget extends StatelessWidget {
  const _BenchmarkRowWidget({required this.row, required this.rowIndex});

  final WasmMetricRowData row;
  final int rowIndex;

  @override
  Widget build(BuildContext context) {
    final sweepDelay = Duration(milliseconds: 180 + rowIndex * 80);
    final pillDelay = Duration(milliseconds: 380 + rowIndex * 80);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DeckColors.outline),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 210,
            child: Text(
              row.label,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _bar(ratio: row.jsRatio, text: row.jsLabel, color: DeckColors.googleGreen, delay: sweepDelay),
                const SizedBox(height: 6),
                _bar(ratio: row.wasmRatio, text: row.wasmLabel, color: DeckColors.googleYellow, delay: sweepDelay),
              ],
            ),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 270,
            child: Align(
              alignment: Alignment.centerRight,
              child: DeckReveal(
                delay: pillDelay,
                duration: DeckMotion.fast,
                offset: Offset.zero,
                initialScale: 0.78,
                curve: DeckMotion.pop,
                child: PillTag(label: row.deltaTag, color: row.deltaColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar({
    required double ratio,
    required String text,
    required Color color,
    required Duration delay,
  }) {
    return Row(
      children: [
        Expanded(
          child: DeckProgressSweep(
            ratio: ratio,
            delay: delay,
            duration: const Duration(milliseconds: 720),
            builder: (context, animatedRatio) => LayoutBuilder(
              builder: (context, constraints) {
                final fillFraction = ratio > 0 ? (animatedRatio / ratio).clamp(0.0, 1.0) : 0.0;
                final barWidth =
                    fillFraction <= 0 ? 0.0 : math.max<double>(10 * fillFraction, constraints.maxWidth * animatedRatio);
                return Container(
                  height: 20,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(999)),
                  child: Container(
                    width: barWidth,
                    height: 20,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 140,
          child: Text(
            text,
            style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 21, fontWeight: FontWeight.w700, color: color),
          ),
        ),
      ],
    );
  }
}
