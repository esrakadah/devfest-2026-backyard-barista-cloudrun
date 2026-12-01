import 'package:backyard_barista_deck/widgets/lesson_blocks.dart';
import 'package:flutter/material.dart';

/// The two slide bodies every lesson of the Turkish talk is built from: the rule slide (new word and
/// one picture to point at) and the code slide (two code cards and the proving test).

/// Opens a lesson with a full-canvas diagram (with optional legacy concept/note banners).
class LessonPictureBody extends StatelessWidget {
  const LessonPictureBody({
    required this.picture,
    this.word,
    this.definition,
    this.advanced,
    super.key,
  });

  static const double _gap = 18;

  final String? word;
  final String? definition;
  final Widget picture;
  final String? advanced;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (word != null && definition != null) ...[
          NewWordCard(word: word!, definition: definition!),
          const SizedBox(height: _gap),
        ],
        Expanded(child: picture),
        if (advanced != null) ...[
          const SizedBox(height: _gap),
          AdvancedNote(advanced!),
        ],
      ],
    );
  }
}

/// Two panels side by side (usually code before and after), an optional footer strip, and the proving strip.
class LessonCodeBody extends StatelessWidget {
  const LessonCodeBody({
    required this.left,
    required this.right,
    this.middleStrip,
    this.proof,
    this.advanced,
    this.expandPanels = true,
    super.key,
  });

  static const double _gap = 18;

  final Widget left;
  final Widget right;
  final Widget? middleStrip;
  final ProofStrip? proof;
  final String? advanced;
  final bool expandPanels;

  @override
  Widget build(BuildContext context) {
    final pairRow = Row(
      crossAxisAlignment: expandPanels ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: _gap),
        Expanded(child: right),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expandPanels) Expanded(child: pairRow) else pairRow,
        if (middleStrip != null) ...[const SizedBox(height: _gap), middleStrip!],
        if (proof != null) ...[
          if (!expandPanels && middleStrip == null) const Spacer() else const SizedBox(height: _gap),
          proof!,
        ],
        if (advanced != null) ...[const SizedBox(height: _gap), AdvancedNote(advanced!)],
      ],
    );
  }
}
