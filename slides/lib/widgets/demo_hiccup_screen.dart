import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_cards.dart';
import 'package:flutter/material.dart';

/// The screen the audience sees when something throws on stage or when conference Wi-Fi drops.
class DemoHiccupScreen extends StatelessWidget {
  const DemoHiccupScreen({required this.message, required this.ground, this.onReturnPressed, super.key});

  static const double _iconSize = 68;
  static const double _titleSize = 52;
  static const double _messageSize = isTurkishDeck ? 32 : 28;
  static const double _padding = 36;
  static const double _gap = 20;

  final String message;

  /// Paints its own dark ground. Off when the slide backdrop is already behind it.
  final bool ground;

  /// Optional callback to return to the slide that triggered the backup screen.
  final VoidCallback? onReturnPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ground ? DeckColors.navy : Colors.transparent,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1460),
              child: DeckCard(
                padding: const EdgeInsets.all(40),
                backgroundColor: DeckColors.surfaceElevated,
                borderColor: DeckColors.googleRed.withValues(alpha: 0.55),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_tethering_error, color: DeckColors.googleRed, size: _iconSize),
                        SizedBox(width: 16),
                        PillTag(
                          label: isTurkishDeck ? 'ÇEVRİMDIŞI YEDEK HAZIR' : 'DETERMINISTIC OFFLINE FALLBACK READY',
                          color: DeckColors.googleYellow,
                          icon: Icons.bolt,
                        ),
                      ],
                    ),
                    const SizedBox(height: _gap),
                    const Text(
                      isTurkishDeck ? 'Demo aksadı · B planı aktif' : 'Demo Hiccup · Offline Fallback Ready',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        color: DeckColors.offWhite,
                        fontSize: _titleSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isTurkishDeck) ...[
                      const SizedBox(height: _gap),
                      const _FailoverChainStrip(),
                    ],
                    const SizedBox(height: _gap),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: DeckColors.surfaceInset,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: DeckColors.outlineLight),
                      ),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: DeckFonts.mono,
                          color: DeckColors.googleYellow,
                          fontSize: _messageSize,
                          height: 1.45,
                        ),
                      ),
                    ),
                    if (isTurkishDeck) ...[
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Geri dön: B tuşu / Stage Navigator',
                            style: TextStyle(
                              fontFamily: DeckFonts.mono,
                              fontSize: 20,
                              color: DeckColors.offWhite.withValues(alpha: 0.72),
                            ),
                          ),
                          if (onReturnPressed != null) ...[
                            const SizedBox(width: 18),
                            OutlinedButton.icon(
                              onPressed: onReturnPressed,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: DeckColors.googleYellow,
                                side: const BorderSide(color: DeckColors.googleYellow),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              ),
                              icon: const Icon(Icons.arrow_back_rounded, size: 22),
                              label: const Text(
                                'Slayta dön (B)',
                                style: TextStyle(fontFamily: DeckFonts.sans, fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FailoverChainStrip extends StatelessWidget {
  const _FailoverChainStrip();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FailoverNode(tier: 'A', label: 'Canlı Gemini', state: 'MOLA', color: DeckColors.googleRed),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.arrow_forward_rounded, color: DeckColors.mutedText, size: 28),
        ),
        _FailoverNode(tier: 'B', label: 'Yerel Gemma 4', state: 'AKTİF', color: DeckColors.googleGreen),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.arrow_forward_rounded, color: DeckColors.mutedText, size: 28),
        ),
        _FailoverNode(tier: 'C', label: '250 ms Paket', state: 'HAZIR', color: DeckColors.googleYellow),
      ],
    );
  }
}

class _FailoverNode extends StatelessWidget {
  const _FailoverNode({
    required this.tier,
    required this.label,
    required this.state,
    required this.color,
  });

  final String tier;
  final String label;
  final String state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.65), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Text(
              tier,
              style: const TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: DeckColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: DeckColors.offWhite,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: DeckColors.surfaceInset, borderRadius: BorderRadius.circular(999)),
            child: Text(
              state,
              style: TextStyle(
                fontFamily: DeckFonts.mono,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
