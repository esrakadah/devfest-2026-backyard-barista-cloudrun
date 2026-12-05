import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:flutter/material.dart';

/// The five acts of the deck. Every `SlideFrame` names its act, and the strip in its header
/// shows the audience where they are in the story. The Turkish talk reads: opening, the game the
/// hall plays, the two rules about the model's answer, the three rules about the app itself, closing.
enum StoryAct {
  hook(isTurkishDeck ? (isWizardEdition ? 'DAVET' : 'GİRİŞ') : 'HOOK', DeckColors.googleYellow),
  tools(isTurkishDeck ? (isWizardEdition ? 'CANLI BÜYÜ' : 'OYUN') : 'TOOLS', DeckColors.halftoneBlue),
  realNumbers(isTurkishDeck ? 'AI VE DURUM' : 'GERÇEK RAKAMLAR', DeckColors.googleRed),
  underTheHood(isTurkishDeck ? 'KALABALIK VE ÖLÇÜM' : 'UNDER THE HOOD', DeckColors.googleGreen),
  buildAndShip(isTurkishDeck ? 'KAPANIŞ' : 'BUILD & SHIP', DeckColors.googleBlue);

  const StoryAct(this.label, this.color);

  final String label;
  final Color color;
}

/// A compact progress strip: past acts filled and dim, the current act lit, future acts outlined.
class StoryArcStrip extends StatelessWidget {
  const StoryArcStrip({required this.current, super.key});

  static const double _segmentGap = 8;
  static const double _labelSize = 13;
  static const double _horizontalPadding = 12;
  static const double _verticalPadding = 6;
  static const double _radius = 999;
  static const double _pastOpacity = 0.35;

  final StoryAct current;

  @override
  Widget build(BuildContext context) {
    if (isTurkishDeck && !isKonyaTheme) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final act in StoryAct.values) ...[
            if (act.index > 0) const SizedBox(width: 6),
            AnimatedContainer(
              duration: DeckMotion.fast,
              curve: DeckMotion.smooth,
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: act.index <= current.index ? act.color : Colors.transparent,
                border: Border.all(
                  color: act.index <= current.index ? act.color : DeckColors.outlineLight,
                  width: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(width: 10),
          AnimatedContainer(
            duration: DeckMotion.fast,
            curve: DeckMotion.smooth,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: current.color,
              borderRadius: BorderRadius.circular(_radius),
            ),
            child: Text(
              '${current.index + 1}/5 · ${current.label}',
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: DeckColors.navy,
              ),
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final act in StoryAct.values) ...[
          if (act.index > 0) const SizedBox(width: _segmentGap),
          _ArcSegment(act: act, current: current),
        ],
      ],
    );
  }
}

class _ArcSegment extends StatelessWidget {
  const _ArcSegment({required this.act, required this.current});

  final StoryAct act;
  final StoryAct current;

  @override
  Widget build(BuildContext context) {
    final isCurrent = act == current;
    final isPast = act.index < current.index;
    if (isKonyaTheme) return _KonyaArcSegment(act: act, isCurrent: isCurrent, isPast: isPast);
    return Opacity(
      opacity: isPast ? StoryArcStrip._pastOpacity : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: StoryArcStrip._horizontalPadding,
          vertical: StoryArcStrip._verticalPadding,
        ),
        decoration: BoxDecoration(
          color: isCurrent || isPast ? act.color : Colors.transparent,
          borderRadius: BorderRadius.circular(StoryArcStrip._radius),
          border: Border.all(color: isCurrent || isPast ? act.color : DeckColors.outlineLight, width: 1.5),
        ),
        child: Text(
          '${act.index + 1} · ${act.label}',
          style: TextStyle(
            fontFamily: DeckFonts.sans,
            fontSize: StoryArcStrip._labelSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            color: isCurrent || isPast ? DeckColors.navy : DeckColors.mutedText,
          ),
        ),
      ),
    );
  }
}

/// The konya edition sits on parchment: the current act is a crimson chip, past acts are tinted,
/// future acts are outlined. All three keep dark-on-light or light-on-crimson text at full opacity.
class _KonyaArcSegment extends StatelessWidget {
  const _KonyaArcSegment({required this.act, required this.isCurrent, required this.isPast});

  static const double _pastTint = 0.14;
  static const double _borderTint = 0.55;

  final StoryAct act;
  final bool isCurrent;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: StoryArcStrip._horizontalPadding,
        vertical: StoryArcStrip._verticalPadding,
      ),
      decoration: BoxDecoration(
        color: isCurrent
            ? DeckColors.crimson
            : (isPast ? DeckColors.crimson.withValues(alpha: _pastTint) : Colors.transparent),
        borderRadius: BorderRadius.circular(StoryArcStrip._radius),
        border: Border.all(
          color: isCurrent ? DeckColors.crimson : DeckColors.crimson.withValues(alpha: _borderTint),
          width: 1.5,
        ),
      ),
      child: Text(
        '${act.index + 1} · ${act.label}',
        style: TextStyle(
          fontFamily: DeckFonts.sans,
          fontSize: StoryArcStrip._labelSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: isCurrent ? DeckColors.offWhite : DeckColors.onGroundMuted,
        ),
      ),
    );
  }
}
