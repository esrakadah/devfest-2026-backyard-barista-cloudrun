import 'dart:math' as math;

import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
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
class TourMilestoneTrack extends StatelessWidget {
  const TourMilestoneTrack({required this.stops, super.key});

  final List<TourStopData> stops;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 196,
          child: CustomPaint(
            painter: _TourTrackPainter(stops: stops),
            child: Row(
              children: [
                for (final stop in stops)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          stop.date,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: DeckFonts.mono,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: stop.isCurrent ? DeckColors.googleYellow : stop.color,
                          ),
                        ),
                        const SizedBox(height: 64),
                        Text(
                          stop.city,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: DeckFonts.sans,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: stop.isCurrent ? DeckColors.googleYellow : DeckColors.offWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < stops.length; index++) ...[
              if (index > 0) const SizedBox(width: 14),
              Expanded(child: _StopCard(stop: stops[index])),
            ],
          ],
        ),
      ],
    );
  }
}

class _TourTrackPainter extends CustomPainter {
  const _TourTrackPainter({required this.stops});

  final List<TourStopData> stops;

  @override
  void paint(Canvas canvas, Size size) {
    if (stops.isEmpty) return;
    final segmentWidth = size.width / stops.length;
    final lineY = size.height * 0.46;
    final firstX = segmentWidth * 0.5;
    final lastX = size.width - segmentWidth * 0.5;

    final trackPaint = Paint()
      ..color = DeckColors.outlineLight
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(firstX, lineY), Offset(lastX, lineY), trackPaint);

    for (var index = 1; index < stops.length; index++) {
      final stop = stops[index];
      final center = Offset(segmentWidth * (index + 0.5), lineY);
      final previousCenter = Offset(segmentWidth * (index - 0.5), lineY);
      final activeSegmentPaint = Paint()
        ..shader = LinearGradient(
          colors: [stops[index - 1].color, stop.color],
        ).createShader(Rect.fromPoints(previousCenter, center))
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(previousCenter, center, activeSegmentPaint);
    }

    for (var index = 0; index < stops.length; index++) {
      final stop = stops[index];
      final center = Offset(segmentWidth * (index + 0.5), lineY);
      final radius = 16 * stop.nodeScale;
      if (stop.isCurrent || stop.nodeScale > 1.05) {
        canvas.drawCircle(
          center,
          radius + 11,
          Paint()..color = stop.color.withValues(alpha: stop.isCurrent ? 0.25 : 0.16),
        );
      }
      canvas.drawCircle(center, radius + 3, Paint()..color = DeckColors.navy);
      canvas.drawCircle(center, radius, Paint()..color = stop.color);
      canvas.drawCircle(center, 6, Paint()..color = DeckColors.navy);
    }
  }

  @override
  bool shouldRepaint(covariant _TourTrackPainter oldDelegate) => oldDelegate.stops != stops;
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
                      const SizedBox(
                        width: 42,
                        child: Center(
                          child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 34),
                        ),
                      ),
                    Expanded(child: _PipelineStageNode(stage: stages[index])),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: const LinearProgressIndicator(
                              value: 1,
                              minHeight: 8,
                              backgroundColor: DeckColors.surfaceInset,
                              valueColor: AlwaysStoppedAnimation<Color>(DeckColors.googleGreen),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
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
        const SizedBox(height: 12),
        Expanded(
          flex: 15,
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
                const PillTag(label: '20x KÜÇÜK İSTEK', color: DeckColors.googleYellow, icon: Icons.compress_rounded),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          flex: 38,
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
        const SizedBox(height: 10),
        Container(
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
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.arrow_forward_rounded, color: accent, size: 26),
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
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward_rounded, color: accent, size: 26),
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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: 16,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(999)),
                child: Container(
                  width: math.max(18, constraints.maxWidth * ratio),
                  height: 16,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// CustomPaint heap-pointer identity comparison for const vs non-const OrderEvaluating (Slide 15).
class HeapIdentityDiagram extends StatelessWidget {
  const HeapIdentityDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _HeapPane(isFixed: false)),
        SizedBox(width: 18),
        Expanded(child: _HeapPane(isFixed: true)),
      ],
    );
  }
}

class _HeapPane extends StatelessWidget {
  const _HeapPane({required this.isFixed});

  final bool isFixed;

  @override
  Widget build(BuildContext context) {
    final accent = isFixed ? DeckColors.googleGreen : DeckColors.googleRed;
    return DiagramPanel(
      label: isFixed ? 'NON-CONST · HER ÇAĞRI YENİ ADRES' : 'CONST · TEK STATİK ÖRNEK',
      tag: isFixed ? 'identical() == false' : 'identical() == true',
      accentColor: accent,
      child: CustomPaint(
        painter: _HeapPainter(isFixed: isFixed, accent: accent),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _HeapPainter extends CustomPainter {
  const _HeapPainter({required this.isFixed, required this.accent});

  final bool isFixed;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final leftBoxRect1 = Rect.fromLTWH(10, size.height * 0.14, 175, 48);
    final leftBoxRect2 = Rect.fromLTWH(10, size.height * 0.58, 175, 48);
    _drawBox(canvas, leftBoxRect1, 'Sipariş #1', DeckColors.offWhite);
    _drawBox(canvas, leftBoxRect2, 'Sipariş #2', DeckColors.googleYellow);

    final midX = size.width * 0.44;
    if (!isFixed) {
      final sharedRect = Rect.fromLTWH(midX, size.height * 0.34, 155, 56);
      _drawBox(canvas, sharedRect, 'Heap #0x104', accent, filled: true);
      _drawArrow(
        canvas,
        Offset(leftBoxRect1.right, leftBoxRect1.center.dy),
        Offset(sharedRect.left, sharedRect.center.dy - 10),
        accent,
      );
      _drawArrow(
        canvas,
        Offset(leftBoxRect2.right, leftBoxRect2.center.dy),
        Offset(sharedRect.left, sharedRect.center.dy + 10),
        accent,
      );

      final resultRect = Rect.fromLTWH(size.width - 210, size.height * 0.30, 200, 68);
      _drawBox(canvas, resultRect, 'ESKİ CEVAP\nYAZILIR!', accent, bold: true);
      _drawArrow(
        canvas,
        Offset(sharedRect.right, sharedRect.center.dy),
        Offset(resultRect.left, resultRect.center.dy),
        accent,
      );
    } else {
      final rect1 = Rect.fromLTWH(midX, size.height * 0.14, 155, 48);
      final rect2 = Rect.fromLTWH(midX, size.height * 0.58, 155, 48);
      _drawBox(canvas, rect1, 'Heap #0x104', DeckColors.mutedText);
      _drawBox(canvas, rect2, 'Heap #0x208', accent, filled: true);
      _drawArrow(
        canvas,
        Offset(leftBoxRect1.right, leftBoxRect1.center.dy),
        Offset(rect1.left, rect1.center.dy),
        DeckColors.mutedText,
      );
      _drawArrow(
        canvas,
        Offset(leftBoxRect2.right, leftBoxRect2.center.dy),
        Offset(rect2.left, rect2.center.dy),
        accent,
      );

      final dropRect = Rect.fromLTWH(size.width - 216, size.height * 0.10, 208, 66);
      final activeRect = Rect.fromLTWH(size.width - 216, size.height * 0.56, 208, 52);
      _drawBox(canvas, dropRect, 'ESKİ FUTURE\nDÜŞER (!= 0x208)', DeckColors.googleYellow, bold: true);
      _drawBox(canvas, activeRect, 'AKTİF _order', accent, filled: true, bold: true);
      _drawArrow(
        canvas,
        Offset(rect1.right, rect1.center.dy),
        Offset(dropRect.left, dropRect.center.dy),
        DeckColors.googleYellow,
      );
      _drawArrow(
        canvas,
        Offset(rect2.right, rect2.center.dy),
        Offset(activeRect.left, activeRect.center.dy),
        accent,
      );
    }
  }

  void _drawBox(Canvas canvas, Rect rect, String text, Color color, {bool filled = false, bool bold = false}) {
    final fillPaint = Paint()..color = filled ? color.withValues(alpha: 0.22) : DeckColors.surfaceElevated;
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, strokePaint);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: bold ? DeckFonts.sans : DeckFonts.mono,
          fontSize: bold ? 20 : 19,
          fontWeight: FontWeight.w700,
          color: filled || bold ? color : DeckColors.offWhite,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: rect.width - 12);
    painter.paint(canvas, Offset(rect.center.dx - painter.width / 2, rect.center.dy - painter.height / 2));
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint);
    final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
    const arrowLen = 9.0;
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(end.dx - arrowLen * math.cos(angle - 0.5), end.dy - arrowLen * math.sin(angle - 0.5))
      ..lineTo(end.dx - arrowLen * math.cos(angle + 0.5), end.dy - arrowLen * math.sin(angle + 0.5))
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _HeapPainter oldDelegate) => oldDelegate.isFixed != isFixed;
}

/// Three-track async coalescing swimlane timeline (t=0s..6s) for Slide 16.
class CoalescingSwimlaneDiagram extends StatelessWidget {
  const CoalescingSwimlaneDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return const DiagramPanel(
      label: 'WRITE COALESCING ZAMAN ÇİZELGESİ',
      tag: 't = 0 sn .. 6 sn',
      accentColor: DeckColors.googleBlue,
      child: CustomPaint(
        painter: _SwimlanePainter(),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _SwimlanePainter extends CustomPainter {
  const _SwimlanePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const labelWidth = 148.0;
    final trackWidth = size.width - labelWidth - 20;
    final rowHeight = size.height / 3.4;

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

    // Row 1: Servisler (+100 events)
    final row1Y = rowHeight * 0.65;
    _drawEventPill(canvas, Offset(xAt(0.08), row1Y), '+100 (0s)', DeckColors.googleBlue);
    _drawEventPill(canvas, Offset(xAt(0.28), row1Y), '+100 (0.6s)', DeckColors.googleBlue);
    _drawEventPill(canvas, Offset(xAt(0.48), row1Y), '+100 (1.4s)', DeckColors.googleBlue);

    // Row 2: Bayraklar (_isSending bar 0..3s + _hasUnsentTotals markers)
    final row2Y = rowHeight * 1.65;
    final flightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(xAt(0.06), row2Y - 18, trackWidth * 0.56, 36),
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
    _paintText(
      canvas,
      '_isSending = true (uçuşta)',
      Offset(flightRect.left + 14, row2Y - 11),
      color: DeckColors.googleYellow,
      size: 20,
      bold: true,
      mono: true,
    );
    _drawDot(canvas, Offset(xAt(0.28), row2Y - 26), DeckColors.googleRed);
    _drawDot(canvas, Offset(xAt(0.48), row2Y - 26), DeckColors.googleRed);
    _paintText(
      canvas,
      'dirty flag = true (ara istek elendi)',
      Offset(xAt(0.20), row2Y - 56),
      color: DeckColors.offWhite,
      size: 18,
      maxWidth: size.width - xAt(0.20) - 12,
    );

    // Row 3: Firestore (PATCH #1 100 -> PATCH #2 300)
    final row3Y = rowHeight * 2.65;
    _drawEventPill(canvas, Offset(xAt(0.10), row3Y), 'PATCH #1 (100)', DeckColors.googleGreen);
    _drawCross(canvas, Offset(xAt(0.28), row3Y), DeckColors.googleRed);
    _drawCross(canvas, Offset(xAt(0.48), row3Y), DeckColors.googleRed);
    _drawEventPill(canvas, Offset(xAt(0.76), row3Y), 'PATCH #2 (300 toplam)', DeckColors.googleGreen);
  }

  void _drawEventPill(Canvas canvas, Offset center, String text, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 19, fontWeight: FontWeight.w700, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: painter.width + 22, height: 42),
      const Radius.circular(10),
    );
    canvas.drawRRect(rect, Paint()..color = DeckColors.surfaceElevated);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy - painter.height / 2));
  }

  void _drawDot(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 7, Paint()..color = color);
  }

  void _drawCross(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center + const Offset(-9, -9), center + const Offset(9, 9), paint);
    canvas.drawLine(center + const Offset(9, -9), center + const Offset(-9, 9), paint);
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
  bool shouldRepaint(covariant _SwimlanePainter oldDelegate) => false;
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
          for (final vector in vectors) ...[
            Expanded(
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
                                vector.$1,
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
                          vector.$2,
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
                  PillTag(label: vector.$3, color: DeckColors.googleRed),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: DeckColors.googleGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DeckColors.googleGreen, width: 1.6),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_rounded, color: DeckColors.googleGreen, size: 28),
                SizedBox(width: 12),
                Expanded(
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
                PillTag(label: '200 OK', color: DeckColors.googleGreen),
              ],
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
          const Row(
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
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 4,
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
                const SizedBox(width: 14),
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PillTag(label: '127.0.0.1:8081', color: DeckColors.googleYellow),
                    SizedBox(height: 8),
                    Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 32),
                    SizedBox(height: 8),
                    Text(
                      'soket bekler\n25-leaderboard-admin.sh',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 16, color: DeckColors.offWhite),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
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
                const SizedBox(width: 16),
                const Center(child: Icon(Icons.double_arrow_rounded, color: DeckColors.googleBlue, size: 32)),
                const SizedBox(width: 16),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _gcpTarget(
                          title: 'Metadata Server',
                          detail: 'Metadata-Flavor: Google',
                          color: DeckColors.googleBlue,
                          icon: Icons.badge_rounded,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _gcpTarget(
                          title: 'Secret Manager',
                          detail: 'Admin key RAM içinde',
                          color: DeckColors.googleYellow,
                          icon: Icons.vpn_key_rounded,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _gcpTarget(
                          title: 'Firestore DB',
                          detail: 'batch 300 + is_paused',
                          color: DeckColors.googleGreen,
                          icon: Icons.storage_rounded,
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
class CircuitBreakerStateDiagram extends StatelessWidget {
  const CircuitBreakerStateDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return DiagramPanel(
      label: '30 SN CLIENT CIRCUIT BREAKER',
      tag: 'SESSİZ YENİDEN DENEME YOK',
      accentColor: DeckColors.googleYellow,
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _stateNode(
                    title: 'CLOSED',
                    subtitle: 'Canlı bulut',
                    color: DeckColors.googleGreen,
                    detail: 'Normal BFF akışı',
                  ),
                ),
                const _TransitionArrow(label: '2x 429\nveya 8 sn', color: DeckColors.googleRed),
                Expanded(
                  child: _stateNode(
                    title: 'OPEN',
                    subtitle: '0 ms Fallback',
                    color: DeckColors.googleRed,
                    detail: '3. istek: 0 HTTP',
                  ),
                ),
                const _TransitionArrow(label: '30 sn\nsonra', color: DeckColors.googleBlue),
                Expanded(
                  child: _stateNode(
                    title: 'HALF-OPEN',
                    subtitle: '1 Probe',
                    color: DeckColors.googleBlue,
                    detail: '200 -> CLOSED',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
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
        ],
      ),
    );
  }

  Widget _stateNode({required String title, required String subtitle, required Color color, required String detail}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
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
            child: _FunnelBox(
              title: '850 Telefon',
              subtitle: 'Salon Wi-Fi',
              icon: Icons.devices_rounded,
              color: DeckColors.halftoneBlue,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleYellow, size: 28),
          ),
          Expanded(
            child: _FunnelBox(
              title: '1 Dış NAT IP',
              subtitle: 'Aynı dış IP',
              icon: Icons.router_rounded,
              color: DeckColors.googleRed,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward_rounded, color: DeckColors.googleGreen, size: 28),
          ),
          Expanded(
            child: _FunnelBox(
              title: 'Sabit Kova',
              subtitle: '10r/s + burst 20',
              icon: Icons.speed_rounded,
              color: DeckColors.googleGreen,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              color: DeckColors.googleGreen.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.65), width: 1.8),
            ),
            child: const Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3.581',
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
                Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '341 / dk',
                      style: TextStyle(
                        fontFamily: DeckFonts.mono,
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        color: DeckColors.googleYellow,
                      ),
                    ),
                    Text(
                      '21 Kas 11:54Z zirve',
                      style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 20, color: DeckColors.offWhite),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _TelemetryBreakdownCard(
                    label: 'ZİRVE DAKİKA',
                    value: '341 / dk',
                    detail: '21 Kas 11:54Z · Cloud Logging',
                    color: DeckColors.googleYellow,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: _TelemetryBreakdownCard(
                    label: 'SABİT KOVA LİMİTİ',
                    value: '10 r/s',
                    detail: 'burst 20 · nodelay',
                    color: DeckColors.googleBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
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
class TokenCacheScaleChart extends StatelessWidget {
  const TokenCacheScaleChart({super.key});

  @override
  Widget build(BuildContext context) {
    return const DiagramPanel(
      label: 'TOKEN ÖLÇEĞİ · TEK TEPSİ VS CACHE EŞİĞİ',
      tag: '0 -> 5.000 TOKEN',
      accentColor: DeckColors.googleBlue,
      child: CustomPaint(
        painter: _TokenRulerPainter(),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _TokenRulerPainter extends CustomPainter {
  const _TokenRulerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const marginLeft = 30.0;
    const marginRight = 30.0;
    final barWidth = size.width - marginLeft - marginRight;
    final barTop = size.height * 0.42;
    const barHeight = 42.0;

    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(marginLeft, barTop, barWidth, barHeight),
      const Radius.circular(12),
    );
    canvas.drawRRect(trackRect, Paint()..color = DeckColors.surfaceInset);

    final cacheStartX = marginLeft + barWidth * (4096 / 5000);
    final cacheZoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cacheStartX, barTop, marginLeft + barWidth - cacheStartX, barHeight),
      const Radius.circular(10),
    );
    canvas.drawRRect(cacheZoneRect, Paint()..color = DeckColors.googleBlue.withValues(alpha: 0.25));

    final trayWidth = math.max<double>(24, barWidth * (322 / 5000));
    final trayRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(marginLeft, barTop, trayWidth, barHeight),
      const Radius.circular(10),
    );
    canvas.drawRRect(trayRect, Paint()..color = DeckColors.googleYellow);

    // 4.096 threshold vertical wall (stops cleanly above the bottom callouts)
    canvas.drawLine(
      Offset(cacheStartX, barTop - 36),
      Offset(cacheStartX, barTop + barHeight + 14),
      Paint()
        ..color = DeckColors.googleBlue
        ..strokeWidth = 3.5,
    );

    _drawCallout(
      canvas,
      title: '0 tok',
      subtitle: 'Dart ön filtre',
      x: marginLeft,
      y: barTop + barHeight + 22,
      color: DeckColors.googleGreen,
    );
    _drawCallout(
      canvas,
      title: '322 token',
      subtitle: 'Tek tepsi · cache tetiklemez',
      x: marginLeft,
      y: barTop - 62,
      color: DeckColors.googleYellow,
    );
    _drawCallout(
      canvas,
      title: '4.096 tok eşiği',
      subtitle: '2026 Implicit Cache (%75-95 indirim)',
      x: cacheStartX - 18,
      y: barTop + barHeight + 22,
      color: DeckColors.googleBlue,
      alignRight: true,
    );
    _drawCallout(
      canvas,
      title: '5.000+',
      subtitle: 'Büyük katalog / RAG',
      x: marginLeft + barWidth - 210,
      y: barTop - 62,
      color: DeckColors.offWhite,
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
  }) {
    final painter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$title\n',
            style: TextStyle(fontFamily: DeckFonts.mono, fontSize: 22, fontWeight: FontWeight.w700, color: color),
          ),
          TextSpan(
            text: subtitle,
            style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: 20, color: DeckColors.offWhite),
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
  bool shouldRepaint(covariant _TokenRulerPainter oldDelegate) => false;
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
          const Row(
            children: [
              _LegendDot(label: 'JS / CanvasKit (Prod)', color: DeckColors.googleGreen),
              SizedBox(width: 28),
              _LegendDot(label: '--wasm / Skwasm', color: DeckColors.googleYellow),
            ],
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < rows.length; index++) ...[
            Expanded(child: _BenchmarkRowWidget(row: rows[index])),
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
  const _BenchmarkRowWidget({required this.row});

  final WasmMetricRowData row;

  @override
  Widget build(BuildContext context) {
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
                _bar(ratio: row.jsRatio, text: row.jsLabel, color: DeckColors.googleGreen),
                const SizedBox(height: 6),
                _bar(ratio: row.wasmRatio, text: row.wasmLabel, color: DeckColors.googleYellow),
              ],
            ),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 270,
            child: Align(
              alignment: Alignment.centerRight,
              child: PillTag(label: row.deltaTag, color: row.deltaColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar({required double ratio, required String text, required Color color}) {
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Container(
                height: 20,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(999)),
                child: Container(
                  width: math.max(10, constraints.maxWidth * ratio),
                  height: 20,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
                ),
              );
            },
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
