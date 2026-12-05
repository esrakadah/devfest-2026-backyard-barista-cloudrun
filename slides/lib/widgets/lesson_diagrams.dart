import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:flutter/material.dart';

/// The pictures of the five rule slides. Each rule is told as one drawing the speaker can point at:
/// which values get through, which states can exist, who has the last word, how long we wait and
/// where the key lives. Every block draws its own dark plate, like the lesson blocks.

const double _plateRadius = 18;
const double _plateBorderOpacity = 0.55;
const double _gap = 18;

/// A titled dark plate holding one part of a diagram.
class DiagramPanel extends StatelessWidget {
  const DiagramPanel({
    required this.label,
    required this.accentColor,
    required this.child,
    this.tag,
    this.leading,
    super.key,
  });

  static const double _padding = 22;
  static const double _labelSize = 20;
  static const double _tagSize = 18;
  static const double _headerGap = 14;

  final String label;
  final Color accentColor;
  final Widget child;
  final String? tag;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: DeckMotion.smooth,
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(_plateRadius),
        border: Border.all(color: accentColor.withValues(alpha: _plateBorderOpacity), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: DeckFonts.mono,
                    fontSize: _labelSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: accentColor,
                  ),
                ),
              ),
              if (tag != null)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: DeckMotion.smooth,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: DeckColors.surfaceInset,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accentColor.withValues(alpha: _plateBorderOpacity)),
                  ),
                  child: Text(
                    tag!,
                    style: TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _tagSize,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: _headerGap),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// One square picture from `assets/cafe/` with rounded corners.
class _CafePicture extends StatelessWidget {
  const _CafePicture(this.assetFileName, {required this.size});

  static const double _cornerRadius = 14;

  final String assetFileName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isCustomer = assetFileName.startsWith('customer_');
    return ClipRRect(
      borderRadius: BorderRadius.circular(_cornerRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: Transform.scale(
          scale: isCustomer ? 1.22 : 1,
          alignment: isCustomer ? const Alignment(0, -0.25) : Alignment.center,
          child: Image.asset('assets/cafe/$assetFileName', fit: BoxFit.cover),
        ),
      ),
    );
  }
}

/// A row of filled and empty stars, as the review card of the game shows them.
class _StarRow extends StatelessWidget {
  const _StarRow({required this.filled, required this.color});

  static const int _total = 5;
  static const double _starSize = 30;

  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < _total; index++)
          Icon(
            index < filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: _starSize,
            color: index < filled ? color : DeckColors.mutedText,
          ),
      ],
    );
  }
}

/// One station of a flow: a picture or an icon, a name and one short line.
class _FlowNode extends StatelessWidget {
  const _FlowNode({required this.title, required this.line, required this.accentColor, required this.visual});

  static const double _padding = 14;
  static const double _titleSize = 26;
  static const double _lineSize = 22;
  static const double _visualGap = 10;

  final String title;
  final String line;
  final Color accentColor;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_plateRadius),
        border: Border.all(color: accentColor.withValues(alpha: _plateBorderOpacity), width: 1.5),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            visual,
            const SizedBox(height: _visualGap),
            Text(
              title,
              style: TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _titleSize,
                fontWeight: FontWeight.w700,
                color: accentColor,
              ),
            ),
            Text(
              line,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _lineSize,
                height: 1.25,
                color: DeckColors.offWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The arrow between two stations, with an optional word on it.
class _FlowArrow extends StatelessWidget {
  const _FlowArrow({this.color = DeckColors.mutedText, this.label, this.isBlocked = false});

  static const double _width = 96;
  static const double _connectorWidth = 76;
  static const double _connectorHeight = 34;
  static const double _iconSize = 52;
  static const double _labelSize = 18;

  final Color color;
  final String? label;
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isBlocked)
            Icon(Icons.block_rounded, size: _iconSize, color: color)
          else
            DeckFlowConnector(color: color, width: _connectorWidth, height: _connectorHeight),
          if (label != null)
            Text(
              label!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _labelSize,
                fontWeight: FontWeight.w700,
                height: 1.15,
                color: color,
              ),
            ),
        ],
      ),
    );
  }
}

/// A round icon plate used where a station has no picture.
class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon, {required this.color});

  static const double _size = 96;
  static const double _iconSize = 54;
  static const double _fillOpacity = 0.16;

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(color: color.withValues(alpha: _fillOpacity), shape: BoxShape.circle),
      child: Icon(icon, size: _iconSize, color: color),
    );
  }
}

/// The upright word at the start of a lane ("ÖNCE", "SONRA").
class _LaneLabel extends StatelessWidget {
  const _LaneLabel(this.text, {required this.color});

  static const double _width = 64;
  static const double _fontSize = 22;

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(_plateRadius),
        border: Border.all(color: color, width: 2),
      ),
      alignment: Alignment.center,
      child: RotatedBox(
        quarterTurns: 3,
        child: Text(
          text,
          style: TextStyle(
            fontFamily: DeckFonts.sans,
            fontSize: _fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Rule 1: the same salted tray twice. Before, the model's answer went straight to the screen.
/// After, a guard stands between the model and the screen.
class GuardFlowDiagram extends StatelessWidget {
  const GuardFlowDiagram({super.key});

  static const double _trayPictureSize = 96;
  static const double _facePictureSize = 104;
  static const double _trayPictureGap = 8;
  static const int _wrongStars = 5;
  static const int _rightStars = 1;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _lane(isGuarded: false)),
        const SizedBox(height: _gap),
        Expanded(child: _lane(isGuarded: true)),
      ],
    );
  }

  Widget _lane({required bool isGuarded}) {
    final laneColor = isGuarded ? DeckColors.googleGreen : DeckColors.googleRed;
    final baseDelayMs = isGuarded ? 160 : 40;
    const stepMs = 55;
    Duration delayFor(int step) => Duration(milliseconds: baseDelayMs + step * stepMs);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeckReveal(
          delay: delayFor(0),
          offset: const Offset(DeckMotion.slideNudge, 0),
          child: _LaneLabel(isGuarded ? 'SONRA' : 'ÖNCE', color: laneColor),
        ),
        const SizedBox(width: _gap),
        Expanded(
          flex: 5,
          child: DeckReveal(
            delay: delayFor(1),
            offset: const Offset(DeckMotion.slideNudge, 0),
            child: const _FlowNode(
              title: 'Tepsi',
              line: 'Tatlı sipariş, içinde gizli tuz',
              accentColor: DeckColors.googleYellow,
              visual: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CafePicture('espresso.png', size: _trayPictureSize),
                  SizedBox(width: _trayPictureGap),
                  _CafePicture(isIzmirDeck ? 'izmir_bomba.png' : 'baklava.png', size: _trayPictureSize),
                  SizedBox(width: _trayPictureGap),
                  _CafePicture('salt_shaker.png', size: _trayPictureSize),
                ],
              ),
            ),
          ),
        ),
        Center(
          child: DeckReveal(
            delay: delayFor(2),
            offset: const Offset(DeckMotion.slideNudge, 0),
            child: const _FlowArrow(),
          ),
        ),
        Expanded(
          flex: 4,
          child: DeckReveal(
            delay: delayFor(3),
            offset: const Offset(DeckMotion.slideNudge, 0),
            child: const _FlowNode(
              title: 'Gemini',
              line: 'Tuzu kaçırırsa:\n"5 yıldız, tatlı!"',
              accentColor: DeckColors.googleBlue,
              visual: _IconBadge(Icons.auto_awesome, color: DeckColors.googleBlue),
            ),
          ),
        ),
        if (isGuarded) ...[
          Center(
            child: DeckReveal(
              delay: delayFor(4),
              offset: const Offset(DeckMotion.slideNudge, 0),
              child: const _FlowArrow(),
            ),
          ),
          Expanded(
            flex: 4,
            child: DeckReveal(
              delay: delayFor(5),
              offset: const Offset(DeckMotion.slideNudge, 0),
              child: const _FlowNode(
                title: 'Guard (kod)',
                line: 'Tepside tuz var.\nKarar uymuyor.',
                accentColor: DeckColors.googleGreen,
                visual: _IconBadge(Icons.shield_rounded, color: DeckColors.googleGreen),
              ),
            ),
          ),
          Center(
            child: DeckReveal(
              delay: delayFor(6),
              offset: const Offset(DeckMotion.slideNudge, 0),
              child: const _FlowArrow(color: DeckColors.googleGreen, label: 'cevap atılır', isBlocked: true),
            ),
          ),
        ] else
          Center(
            child: DeckReveal(
              delay: delayFor(4),
              offset: const Offset(DeckMotion.slideNudge, 0),
              child: const _FlowArrow(color: DeckColors.googleRed, label: 'kontrol yok'),
            ),
          ),
        Expanded(
          flex: 4,
          child: DeckReveal(
            delay: delayFor(isGuarded ? 7 : 5),
            offset: const Offset(DeckMotion.slideNudge, 0),
            child: _FlowNode(
              title: isGuarded ? 'Ekranda 1 yıldız' : 'Ekranda 5 yıldız',
              line: isGuarded ? 'Hazır yanıt devrede' : 'Tuzlu tepsi ödül aldı',
              accentColor: laneColor,
              visual: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CafePicture(
                    isGuarded ? 'customer_salty_disgusted.png' : 'customer_happy.png',
                    size: _facePictureSize,
                  ),
                  const SizedBox(width: _trayPictureGap),
                  _StarRow(filled: isGuarded ? _rightStars : _wrongStars, color: laneColor),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One value a model may send back, and what happened to it before and after the enum.
@immutable
class _VerdictCase {
  const _VerdictCase(this.value, {required this.isOnTheList, this.note});

  final String value;
  final bool isOnTheList;
  final String? note;
}

/// Rule 2: the closed list as three faces, and the same five answers checked against a String and
/// against the enum.
class ClosedListDiagram extends StatelessWidget {
  const ClosedListDiagram({super.key});

  static const double _faceSize = 168;
  static const double _faceNameSize = 28;
  static const double _faceValueSize = 20;
  static const double _captionSize = 26;
  static const double _valueSize = 25;
  static const double _noteSize = 18;
  static const double _cellSize = 23;
  static const double _columnHeadSize = 19;
  static const double _resultColumnWidth = 232;
  static const double _rowGap = 8;
  static const double _rowRadius = 10;
  static const double _rowFillOpacity = 0.12;
  static const double _rowBorderOpacity = 0.4;
  static const double _cellIconSize = 26;

  static const List<_VerdictCase> _cases = [
    _VerdictCase('"sweet_perfection"', isOnTheList: true),
    _VerdictCase('"salty_sabotage"', isOnTheList: true),
    _VerdictCase('"spicy_chaos"', isOnTheList: true),
    _VerdictCase('"sweet_perfction"', isOnTheList: false, note: 'yazım hatası'),
    _VerdictCase('"bence güzeldi"', isOnTheList: false, note: 'serbest metin'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(
          flex: 5,
          child: DiagramPanel(
            label: 'KAPALI LİSTE · enum TasteVerdict',
            tag: '3 KARAR',
            accentColor: DeckColors.googleGreen,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DeckReveal(
                          delay: Duration(milliseconds: 100),
                          initialScale: 0.92,
                          curve: DeckMotion.pop,
                          child: _VerdictFace('customer_happy.png', name: 'Tatlı', value: 'sweet_perfection'),
                        ),
                        SizedBox(width: 24),
                        DeckReveal(
                          delay: Duration(milliseconds: 190),
                          initialScale: 0.92,
                          curve: DeckMotion.pop,
                          child: _VerdictFace('customer_salty_disgusted.png', name: 'Tuzlu', value: 'salty_sabotage'),
                        ),
                        SizedBox(width: 24),
                        DeckReveal(
                          delay: Duration(milliseconds: 280),
                          initialScale: 0.92,
                          curve: DeckMotion.pop,
                          child: _VerdictFace('customer_shocked.png', name: 'Acı', value: 'spicy_chaos'),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Model bu üç yüzden birini seçer.\nDördüncü yüz yok.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: _captionSize,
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
        const SizedBox(width: _gap),
        Expanded(
          flex: 7,
          child: DiagramPanel(
            label: 'MODELDEN GELEN KARAR',
            tag: 'TEK KAYNAK · FAIL-CLOSED',
            accentColor: DeckColors.googleYellow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Spacer(),
                    _ColumnHead('ÖNCE · String', color: DeckColors.googleRed),
                    _ColumnHead('SONRA · enum', color: DeckColors.googleGreen),
                  ],
                ),
                const SizedBox(height: _rowGap),
                for (var index = 0; index < _cases.length; index++) ...[
                  Expanded(
                    child: DeckReveal(
                      delay: Duration(milliseconds: 180 + index * 65),
                      offset: const Offset(DeckMotion.slideNudge, 0),
                      child: _caseRow(_cases[index]),
                    ),
                  ),
                  if (index < _cases.length - 1) const SizedBox(height: _rowGap),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _caseRow(_VerdictCase verdictCase) {
    final rowColor = verdictCase.isOnTheList ? DeckColors.googleGreen : DeckColors.googleRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: rowColor.withValues(alpha: _rowFillOpacity),
        borderRadius: BorderRadius.circular(_rowRadius),
        border: Border.all(color: rowColor.withValues(alpha: _rowBorderOpacity)),
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    verdictCase.value,
                    style:
                        const TextStyle(fontFamily: DeckFonts.mono, fontSize: _valueSize, color: DeckColors.offWhite),
                  ),
                  if (verdictCase.note != null) ...[
                    const SizedBox(width: 12),
                    Text(
                      verdictCase.note!,
                      style: TextStyle(
                        fontFamily: DeckFonts.sans,
                        fontSize: _noteSize,
                        fontWeight: FontWeight.w700,
                        color: rowColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          _resultCell(
            icon: verdictCase.isOnTheList ? Icons.check_circle_rounded : Icons.warning_rounded,
            text: verdictCase.isOnTheList ? 'geçti' : 'yine geçti',
            color: verdictCase.isOnTheList ? DeckColors.offWhite : DeckColors.googleRed,
          ),
          _resultCell(
            icon: verdictCase.isOnTheList ? Icons.check_circle_rounded : Icons.block_rounded,
            text: verdictCase.isOnTheList ? 'geçti' : 'reddedildi',
            color: DeckColors.googleGreen,
          ),
        ],
      ),
    );
  }

  Widget _resultCell({required IconData icon, required String text, required Color color}) {
    return SizedBox(
      width: _resultColumnWidth,
      child: Row(
        children: [
          Icon(icon, size: _cellIconSize, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style:
                TextStyle(fontFamily: DeckFonts.sans, fontSize: _cellSize, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

class _ColumnHead extends StatelessWidget {
  const _ColumnHead(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ClosedListDiagram._resultColumnWidth,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: DeckFonts.mono,
          fontSize: ClosedListDiagram._columnHeadSize,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _VerdictFace extends StatelessWidget {
  const _VerdictFace(this.assetFileName, {required this.name, required this.value});

  final String assetFileName;
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CafePicture(assetFileName, size: ClosedListDiagram._faceSize),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            fontFamily: DeckFonts.sans,
            fontSize: ClosedListDiagram._faceNameSize,
            fontWeight: FontWeight.w700,
            color: DeckColors.offWhite,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: DeckFonts.mono,
            fontSize: ClosedListDiagram._faceValueSize,
            color: DeckColors.googleGreen,
          ),
        ),
      ],
    );
  }
}

/// Progressive reveal steps of [OrderStateDiagram] on `/order-state-rule`.
enum OrderStateStep {
  /// Step 1: all five variable combinations are shown neutrally so the hall can spot the invalid ones.
  allCombinations,

  /// Step 2: the three valid combinations turn green and the two impossible ones light up red.
  invalidHighlighted,

  /// Step 3: impossible combinations are crossed out as unrepresentable and the three sealed states appear.
  sealedStates;

  /// Maps the 1-based `stepNumber` from `FlutterDeckSlideStepsBuilder` to an [OrderStateStep].
  factory OrderStateStep.fromStepNumber(int stepNumber) => switch (stepNumber) {
        <= 1 => OrderStateStep.allCombinations,
        2 => OrderStateStep.invalidHighlighted,
        _ => OrderStateStep.sealedStates,
      };
}

/// One combination the three old variables could hold.
@immutable
class _OrderCombination {
  const _OrderCombination(this.variables, this.meaning, {required this.makesSense});

  final String variables;
  final String meaning;
  final bool makesSense;
}

/// Rule 3: what the three loose variables allowed, next to the three states the sealed class allows.
class OrderStateDiagram extends StatelessWidget {
  const OrderStateDiagram({this.step = OrderStateStep.sealedStates, super.key});

  final OrderStateStep step;

  static const double _variablesSize = 24;
  static const double _meaningSize = 24;
  static const double _rowGap = 8;
  static const double _rowRadius = 10;
  static const double _rowFillOpacity = 0.12;
  static const double _invalidHighlightFillOpacity = 0.2;
  static const double _rowBorderOpacity = 0.4;
  static const double _invalidHighlightBorderOpacity = 0.75;
  static const double _blockedTintOpacity = 0.85;
  static const double _rowIconSize = 28;
  static const double _stateNameSize = 28;
  static const double _stateTypeSize = 19;
  static const double _stateIconSize = 44;
  static const double _stateArrowSize = 34;
  static const double _closingSize = 24;
  static const double _waitingPromptSize = 24;

  static const List<_OrderCombination> _combinations = [
    _OrderCombination('jüride: hayır · kart: yok', 'Boşta', makesSense: true),
    _OrderCombination('jüride: evet  · kart: yok', 'Jüride', makesSense: true),
    _OrderCombination('jüride: hayır · kart: var', 'Servis edildi', makesSense: true),
    _OrderCombination('jüride: evet  · kart: var', 'Jüride ama kart ekranda?', makesSense: false),
    _OrderCombination('tepsi boş · kart: var', 'Boş tepsiye 5 yıldız!', makesSense: false),
  ];

  String get _leftTag => switch (step) {
        OrderStateStep.allCombinations => '5 KOMBİNASYON',
        OrderStateStep.invalidHighlighted => '2 SAÇMA DURUM YAZILABİLİYORDU',
        OrderStateStep.sealedStates => 'SEALED İLE 2 SAÇMA DURUM YAZILAMAZ',
      };

  Color get _leftAccent => switch (step) {
        OrderStateStep.allCombinations => DeckColors.googleYellow,
        OrderStateStep.invalidHighlighted => DeckColors.googleRed,
        OrderStateStep.sealedStates => DeckColors.googleGreen,
      };

  @override
  Widget build(BuildContext context) {
    final showsSealedPanel = step == OrderStateStep.sealedStates;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 7,
          child: DiagramPanel(
            label: 'ÖNCE · ÜÇ AYRI DEĞİŞKEN',
            tag: _leftTag,
            accentColor: _leftAccent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < _combinations.length; index++) ...[
                  Expanded(
                    child: DeckReveal(
                      delay: Duration(milliseconds: 60 + index * 50),
                      offset: const Offset(DeckMotion.slideNudge, 0),
                      child: _combinationRow(_combinations[index]),
                    ),
                  ),
                  if (index < _combinations.length - 1) const SizedBox(height: _rowGap),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          flex: 5,
          child: DiagramPanel(
            label: 'SONRA · sealed class OrderState',
            tag: showsSealedPanel ? '3 HAL' : 'BİRAZDAN',
            accentColor: showsSealedPanel ? DeckColors.googleGreen : DeckColors.mutedText,
            child: showsSealedPanel
                ? const _SealedOrderStatePanel(key: ValueKey<String>('sealed-order-state-panel'))
                : _waitingRightPanel(),
          ),
        ),
      ],
    );
  }

  Widget _waitingRightPanel() {
    final isRedStep = step == OrderStateStep.invalidHighlighted;
    final accent = isRedStep ? DeckColors.googleRed : DeckColors.googleYellow;
    final prompt = isRedStep
        ? 'Kod bu 2 kırmızı satırı engellemiyordu:\nbir unutulan sıfırlama satırı yetiyordu.'
        : '3 ayrı değişken bu 5 satıra izin veriyor.\nHangileri gerçekte olmamalı?';
    const ghostStates = [
      ('Boşta', 'OrderIdle'),
      ('Jüride', 'OrderEvaluating'),
      ('Servis edildi', 'OrderServed + kart'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < ghostStates.length; index++) ...[
          Expanded(
            child: Opacity(
              opacity: isRedStep ? 0.45 : 0.34,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: DeckColors.surfaceInset,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: DeckColors.outlineLight, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 28, color: accent),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        ghostStates[index].$1,
                        style: const TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.offWhite,
                        ),
                      ),
                    ),
                    Text(
                      ghostStates[index].$2,
                      style: TextStyle(
                        fontFamily: DeckFonts.mono,
                        fontSize: 19,
                        color: DeckColors.offWhite.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (index < ghostStates.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 2),
              child: Icon(Icons.arrow_downward_rounded, size: 24, color: DeckColors.outlineLight),
            ),
        ],
        const SizedBox(height: 12),
        AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          curve: DeckMotion.smooth,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.65), width: 1.5),
          ),
          child: Text(
            prompt,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _waitingPromptSize,
              fontWeight: FontWeight.w700,
              height: 1.32,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _combinationRow(_OrderCombination combination) {
    final isValid = combination.makesSense;
    final blockedColor = DeckColors.googleRed.withValues(alpha: _blockedTintOpacity);

    final Color fillColor;
    final Color borderColor;
    final double borderWidth;
    final IconData icon;
    final Color iconColor;
    final TextStyle variablesStyle;
    final String rightLabel;
    final TextStyle rightLabelStyle;

    switch (step) {
      case OrderStateStep.allCombinations:
        fillColor = DeckColors.surfaceElevated;
        borderColor = DeckColors.outlineLight.withValues(alpha: _rowBorderOpacity);
        borderWidth = 1;
        icon = Icons.help_outline_rounded;
        iconColor = DeckColors.googleYellow;
        variablesStyle = const TextStyle(
          fontFamily: DeckFonts.mono,
          fontSize: _variablesSize,
          color: DeckColors.offWhite,
        );
        rightLabel = combination.meaning;
        rightLabelStyle = const TextStyle(
          fontFamily: DeckFonts.sans,
          fontSize: _meaningSize,
          fontWeight: FontWeight.w600,
          color: DeckColors.offWhite,
        );

      case OrderStateStep.invalidHighlighted:
        final rowColor = isValid ? DeckColors.googleGreen : DeckColors.googleRed;
        fillColor = rowColor.withValues(alpha: isValid ? _rowFillOpacity : _invalidHighlightFillOpacity);
        borderColor = rowColor.withValues(alpha: isValid ? _rowBorderOpacity : _invalidHighlightBorderOpacity);
        borderWidth = isValid ? 1 : 1.5;
        icon = isValid ? Icons.check_circle_rounded : Icons.error_rounded;
        iconColor = rowColor;
        variablesStyle = const TextStyle(
          fontFamily: DeckFonts.mono,
          fontSize: _variablesSize,
          color: DeckColors.offWhite,
        );
        rightLabel = combination.meaning;
        rightLabelStyle = TextStyle(
          fontFamily: DeckFonts.sans,
          fontSize: _meaningSize,
          fontWeight: FontWeight.w700,
          color: rowColor,
        );

      case OrderStateStep.sealedStates:
        if (isValid) {
          fillColor = DeckColors.googleGreen.withValues(alpha: _rowFillOpacity);
          borderColor = DeckColors.googleGreen.withValues(alpha: _rowBorderOpacity);
          borderWidth = 1;
          icon = Icons.check_circle_rounded;
          iconColor = DeckColors.googleGreen;
          variablesStyle = const TextStyle(
            fontFamily: DeckFonts.mono,
            fontSize: _variablesSize,
            color: DeckColors.offWhite,
          );
          rightLabel = combination.meaning;
          rightLabelStyle = const TextStyle(
            fontFamily: DeckFonts.sans,
            fontSize: _meaningSize,
            fontWeight: FontWeight.w700,
            color: DeckColors.googleGreen,
          );
        } else {
          fillColor = DeckColors.surfaceInset;
          borderColor = DeckColors.outline;
          borderWidth = 1;
          icon = Icons.block_rounded;
          iconColor = blockedColor;
          variablesStyle = TextStyle(
            fontFamily: DeckFonts.mono,
            fontSize: _variablesSize,
            color: DeckColors.mutedText,
            decoration: TextDecoration.lineThrough,
            decorationColor: blockedColor,
            decorationThickness: 2.2,
          );
          rightLabel = 'YAZILAMAZ';
          rightLabelStyle = TextStyle(
            fontFamily: DeckFonts.mono,
            fontSize: _meaningSize - 2,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: blockedColor,
          );
        }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: DeckMotion.smooth,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(_rowRadius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Row(
        children: [
          Icon(icon, size: _rowIconSize, color: iconColor),
          const SizedBox(width: 12),
          Expanded(child: Text(combination.variables, style: variablesStyle)),
          const SizedBox(width: 12),
          Text(rightLabel, style: rightLabelStyle),
        ],
      ),
    );
  }
}

class _SealedOrderStatePanel extends StatelessWidget {
  const _SealedOrderStatePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: DeckReveal(
            key: ValueKey<String>('sealed-state-idle'),
            delay: Duration(milliseconds: 60),
            child: _OrderStateChip(Icons.storefront_rounded, name: 'Boşta', type: 'OrderIdle'),
          ),
        ),
        DeckReveal(
          key: ValueKey<String>('sealed-arrow-1'),
          delay: Duration(milliseconds: 140),
          offset: Offset(0, 10),
          child: Icon(
            Icons.arrow_downward_rounded,
            size: OrderStateDiagram._stateArrowSize,
            color: DeckColors.googleGreen,
          ),
        ),
        Expanded(
          child: DeckReveal(
            key: ValueKey<String>('sealed-state-evaluating'),
            delay: Duration(milliseconds: 180),
            child: _OrderStateChip(Icons.hourglass_top_rounded, name: 'Jüride', type: 'OrderEvaluating'),
          ),
        ),
        DeckReveal(
          key: ValueKey<String>('sealed-arrow-2'),
          delay: Duration(milliseconds: 260),
          offset: Offset(0, 10),
          child: Icon(
            Icons.arrow_downward_rounded,
            size: OrderStateDiagram._stateArrowSize,
            color: DeckColors.googleGreen,
          ),
        ),
        Expanded(
          child: DeckReveal(
            key: ValueKey<String>('sealed-state-served'),
            delay: Duration(milliseconds: 300),
            child: _OrderStateChip(Icons.reviews_rounded, name: 'Servis edildi', type: 'OrderServed + kart'),
          ),
        ),
        SizedBox(height: 10),
        DeckReveal(
          key: ValueKey<String>('sealed-state-closing'),
          delay: Duration(milliseconds: 400),
          offset: Offset(0, 12),
          child: Text(
            'Dördüncü hal yok: yazmaya kalkarsan derlenmez.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: OrderStateDiagram._closingSize,
              fontWeight: FontWeight.w600,
              color: DeckColors.offWhite,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderStateChip extends StatelessWidget {
  const _OrderStateChip(this.icon, {required this.name, required this.type});

  final IconData icon;
  final String name;
  final String type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_plateRadius),
        border: Border.all(color: DeckColors.googleGreen.withValues(alpha: _plateBorderOpacity), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: OrderStateDiagram._stateIconSize, color: DeckColors.googleGreen),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: OrderStateDiagram._stateNameSize,
                fontWeight: FontWeight.w700,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          Text(
            type,
            style: const TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: OrderStateDiagram._stateTypeSize,
              color: DeckColors.googleGreen,
            ),
          ),
        ],
      ),
    );
  }
}

/// One plan of the fallback chain, drawn to scale on a shared time axis.
@immutable
class _FallbackPlan {
  const _FallbackPlan({
    required this.letter,
    required this.name,
    required this.where,
    required this.color,
    required this.limitSeconds,
    required this.limitLabel,
    this.measuredFromSeconds,
    this.measuredToSeconds,
    this.measuredLabel,
  });

  final String letter;
  final String name;
  final String where;
  final Color color;
  final double limitSeconds;
  final String limitLabel;
  final double? measuredFromSeconds;
  final double? measuredToSeconds;
  final String? measuredLabel;
}

/// Rule 4: three plans on one time axis. The outline is the limit we set, the filled part is what
/// was measured.
class FallbackTimelineDiagram extends StatelessWidget {
  const FallbackTimelineDiagram({super.key});

  static const double _axisSeconds = 22;
  static const double _labelColumnWidth = 400;
  static const double _letterSize = 46;
  static const double _nameSize = 28;
  static const double _whereSize = 20;
  static const double _barHeight = 58;
  static const double _barLabelSize = 22;
  static const double _handOverSize = 20;
  static const double _tickSize = 19;
  static const double _limitFillOpacity = 0.1;
  static const double _minimumBarWidth = 14;
  static const List<int> _tickSeconds = [0, 5, 8, 10, 15, 20];

  static const List<_FallbackPlan> _plans = [
    _FallbackPlan(
      letter: 'A',
      name: 'Canlı Gemini',
      where: 'telefonunuzda ve sahnede',
      color: DeckColors.googleBlue,
      limitSeconds: 8,
      limitLabel: 'sınır 8 sn',
      measuredFromSeconds: 1,
      measuredToSeconds: 1.8,
      measuredLabel: 'ölçüm 1,0 ile 1,8 sn',
    ),
    _FallbackPlan(
      letter: 'B',
      name: 'Yerel Gemma',
      where: 'yalnızca sahnedeki laptopta',
      color: DeckColors.googleYellow,
      limitSeconds: 15,
      limitLabel: 'sınır 15 sn',
      measuredFromSeconds: 5,
      measuredToSeconds: 8.4,
      measuredLabel: 'ölçüm 5,0 ile 8,4 sn',
    ),
    _FallbackPlan(
      letter: 'C',
      name: 'Hazır yanıtlar',
      where: 'pakette, model gerekmez',
      color: DeckColors.googleGreen,
      limitSeconds: 0.25,
      limitLabel: 'en geç 250 ms',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DiagramPanel(
      label: 'ÜÇ PLAN · AYNI ZAMAN EKSENİ',
      tag: 'ÇERÇEVE: SINIR · DOLU: ÖLÇÜM (12 TEPSİ)',
      accentColor: DeckColors.googleYellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < _plans.length; index++) ...[
            Expanded(child: _planRow(_plans[index], index)),
            if (index < _plans.length - 1) _handOver(),
          ],
          _axis(),
        ],
      ),
    );
  }

  Widget _planRow(_FallbackPlan plan, int index) {
    return Row(
      children: [
        SizedBox(
          width: _labelColumnWidth,
          child: DeckReveal(
            delay: Duration(milliseconds: 60 + index * 90),
            offset: const Offset(DeckMotion.slideNudge, 0),
            child: Row(
              children: [
                Text(
                  plan.letter,
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _letterSize,
                    fontWeight: FontWeight.w700,
                    color: plan.color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: const TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: _nameSize,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.offWhite,
                        ),
                      ),
                      Text(
                        plan.where,
                        style: const TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: _whereSize,
                          color: DeckColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pixelsPerSecond = constraints.maxWidth / _axisSeconds;
              final limitWidth = (plan.limitSeconds * pixelsPerSecond).clamp(_minimumBarWidth, constraints.maxWidth);
              final measuredFrom = plan.measuredFromSeconds;
              final measuredTo = plan.measuredToSeconds;
              return DeckProgressSweep(
                ratio: 1,
                delay: Duration(milliseconds: 140 + index * 110),
                builder: (context, sweep) {
                  final animatedLimitWidth = _minimumBarWidth + (limitWidth - _minimumBarWidth) * sweep;
                  final measuredWidth = (measuredFrom != null && measuredTo != null)
                      ? (measuredTo - measuredFrom) * pixelsPerSecond * sweep
                      : 0.0;
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        width: animatedLimitWidth,
                        height: _barHeight,
                        decoration: BoxDecoration(
                          color: plan.color.withValues(alpha: measuredFrom == null ? 1 : _limitFillOpacity),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: plan.color, width: 2),
                        ),
                      ),
                      if (measuredFrom != null && measuredTo != null)
                        Positioned(
                          left: measuredFrom * pixelsPerSecond,
                          child: Container(
                            width: measuredWidth,
                            height: _barHeight,
                            decoration: BoxDecoration(color: plan.color, borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      Positioned(
                        left: limitWidth + 14,
                        child: Opacity(
                          opacity: sweep.clamp(0.0, 1.0),
                          child: Text(
                            plan.measuredLabel == null ? plan.limitLabel : '${plan.limitLabel} · ${plan.measuredLabel}',
                            style: TextStyle(
                              fontFamily: DeckFonts.sans,
                              fontSize: _barLabelSize,
                              fontWeight: FontWeight.w700,
                              color: plan.color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _handOver() {
    return const Row(
      children: [
        SizedBox(width: 8),
        Icon(Icons.subdirectory_arrow_right_rounded, size: 30, color: DeckColors.mutedText),
        SizedBox(width: 10),
        Text(
          'süre dolarsa ya da hata gelirse sıradaki plan',
          style: TextStyle(fontFamily: DeckFonts.sans, fontSize: _handOverSize, color: DeckColors.mutedText),
        ),
      ],
    );
  }

  Widget _axis() {
    return Padding(
      padding: const EdgeInsets.only(left: _labelColumnWidth, top: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pixelsPerSecond = constraints.maxWidth / _axisSeconds;
          return SizedBox(
            height: 34,
            child: Stack(
              children: [
                Positioned(left: 0, right: 0, top: 0, child: Container(height: 2, color: DeckColors.outlineLight)),
                for (final second in _tickSeconds)
                  Positioned(
                    left: second * pixelsPerSecond,
                    top: 4,
                    child: Text(
                      '$second sn',
                      style:
                          const TextStyle(fontFamily: DeckFonts.mono, fontSize: _tickSize, color: DeckColors.mutedText),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Rule 5: where the key lives. The wrong way puts it into the page everyone downloads; the game
/// keeps it on the server between the phone and Gemini.
class KeyProxyDiagram extends StatelessWidget {
  const KeyProxyDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeckReveal(
                delay: Duration(milliseconds: 40),
                offset: Offset(DeckMotion.slideNudge, 0),
                child: _LaneLabel('YANLIŞ', color: DeckColors.googleRed),
              ),
              SizedBox(width: _gap),
              Expanded(
                flex: 5,
                child: DeckReveal(
                  delay: Duration(milliseconds: 110),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowNode(
                    title: 'Tarayıcı',
                    line: 'Anahtar sayfanın içinde:\nherkes okur',
                    accentColor: DeckColors.googleRed,
                    visual: _KeyedBadge(Icons.phone_iphone_rounded, color: DeckColors.googleRed, hasKey: true),
                  ),
                ),
              ),
              Center(
                child: DeckReveal(
                  delay: Duration(milliseconds: 180),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowArrow(color: DeckColors.googleRed),
                ),
              ),
              Expanded(
                flex: 4,
                child: DeckReveal(
                  delay: Duration(milliseconds: 240),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowNode(
                    title: 'Gemini',
                    line: 'Fatura sizin',
                    accentColor: DeckColors.googleBlue,
                    visual: _IconBadge(Icons.auto_awesome, color: DeckColors.googleBlue),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: _gap),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeckReveal(
                delay: Duration(milliseconds: 180),
                offset: Offset(DeckMotion.slideNudge, 0),
                child: _LaneLabel('OYUNDA', color: DeckColors.googleGreen),
              ),
              SizedBox(width: _gap),
              Expanded(
                flex: 4,
                child: DeckReveal(
                  delay: Duration(milliseconds: 250),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowNode(
                    title: 'Telefonunuz',
                    line: 'Anahtar yok',
                    accentColor: DeckColors.googleYellow,
                    visual: _KeyedBadge(Icons.phone_iphone_rounded, color: DeckColors.googleYellow, hasKey: false),
                  ),
                ),
              ),
              Center(
                child: DeckReveal(
                  delay: Duration(milliseconds: 320),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowArrow(),
                ),
              ),
              Expanded(
                flex: 4,
                child: DeckReveal(
                  delay: Duration(milliseconds: 380),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowNode(
                    title: 'Proxy',
                    line: 'Cloud Run:\nanahtarı o ekler',
                    accentColor: DeckColors.googleGreen,
                    visual: _KeyedBadge(Icons.dns_rounded, color: DeckColors.googleGreen, hasKey: true),
                  ),
                ),
              ),
              Center(
                child: DeckReveal(
                  delay: Duration(milliseconds: 450),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowArrow(color: DeckColors.googleGreen),
                ),
              ),
              Expanded(
                flex: 3,
                child: DeckReveal(
                  delay: Duration(milliseconds: 510),
                  offset: Offset(DeckMotion.slideNudge, 0),
                  child: _FlowNode(
                    title: 'Gemini',
                    line: 'Cevap',
                    accentColor: DeckColors.googleBlue,
                    visual: _IconBadge(Icons.auto_awesome, color: DeckColors.googleBlue),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// An icon plate with a small key on its corner when the key lives there.
class _KeyedBadge extends StatelessWidget {
  const _KeyedBadge(this.icon, {required this.color, required this.hasKey});

  static const double _keySize = 40;

  final IconData icon;
  final Color color;
  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _IconBadge(icon, color: color),
        if (hasKey)
          const Positioned(
            right: -14,
            bottom: -6,
            child: Icon(Icons.vpn_key_rounded, size: _keySize, color: DeckColors.googleYellow),
          ),
      ],
    );
  }
}

/// One proof under a diagram: what checks the rule, in a few words.
class ProofChip extends StatelessWidget {
  const ProofChip({required this.label, required this.text, super.key});

  static const double _labelSize = 17;
  static const double _textSize = 22;

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: DeckColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DeckColors.googleGreen.withValues(alpha: _plateBorderOpacity), width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified, size: 28, color: DeckColors.googleGreen),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _labelSize,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: DeckColors.googleGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: DeckFonts.sans, fontSize: _textSize, color: DeckColors.offWhite),
            ),
          ),
        ],
      ),
    );
  }
}
