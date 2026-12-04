import 'dart:async';

import 'package:backyard_barista_deck/deck_language.dart';
import 'package:backyard_barista_deck/leaderboard/hall_board.dart';
import 'package:backyard_barista_deck/theme.dart';
import 'package:backyard_barista_deck/widgets/deck_motion.dart';
import 'package:backyard_barista_deck/widgets/lesson_diagrams.dart';
import 'package:flutter/material.dart';

/// What the hall plays for, best place first.
@immutable
class HallPrize {
  const HallPrize({required this.place, required this.name, required this.icon, required this.color});

  final int place;
  final String name;
  final IconData icon;
  final Color color;
}

const Color _silver = Color(0xFFD5DBE3);
const Color _bronze = Color(0xFFE0A46E);

const List<HallPrize> hallPrizes = <HallPrize>[
  HallPrize(place: 1, name: 'Dash', icon: Icons.emoji_events_rounded, color: DeckColors.googleYellow),
  HallPrize(place: 2, name: 'Google Cloud gözlük', icon: Icons.wb_sunny_rounded, color: _silver),
  HallPrize(place: 3, name: 'Sticker seti', icon: Icons.auto_awesome_mosaic_rounded, color: _bronze),
];

Color _placeColor(int place) {
  for (final prize in hallPrizes) {
    if (prize.place == place) {
      return prize.color;
    }
  }
  return DeckColors.mutedText;
}

/// The live board of the hall: the first ten players on the left, the prizes on the right. While
/// [isFrozen] is false it follows Firestore; once frozen it keeps the standing it had.
class HallBoardView extends StatefulWidget {
  const HallBoardView({required this.isFrozen, this.board, super.key});

  final bool isFrozen;

  /// Injected in tests; the slides share [HallBoard.instance].
  final HallBoard? board;

  @override
  State<HallBoardView> createState() => _HallBoardViewState();
}

class _HallBoardViewState extends State<HallBoardView> {
  static const double _gap = 18;

  late final HallBoard _board = widget.board ?? HallBoard.instance;

  @override
  void initState() {
    super.initState();
    _board.watch();
    _applyFrozenAfterFrame();
  }

  @override
  void didUpdateWidget(HallBoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFrozen != widget.isFrozen) {
      _applyFrozenAfterFrame();
    }
  }

  /// The board notifies its listeners, which must not happen while this widget is building.
  void _applyFrozenAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.isFrozen) {
        _board.freeze();
      } else {
        _board.unfreeze();
      }
    });
  }

  @override
  void dispose() {
    _board.unwatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _board,
      builder: (context, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 7,
              child: DeckReveal(
                delay: const Duration(milliseconds: 60),
                child: DiagramPanel(
                  label: widget.isFrozen ? 'SÜRE DOLDU · SON DURUM' : 'CANLI · İLK $_visibleRows',
                  tag: _statusTag(),
                  accentColor: widget.isFrozen ? DeckColors.googleYellow : DeckColors.googleGreen,
                  leading: widget.isFrozen
                      ? null
                      : DeckPulseHalo(
                          color: DeckColors.googleGreen,
                          maxScale: 2,
                          active: !widget.isFrozen && DeckMotion.ambientEnabled(context),
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: DeckColors.googleGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                  child: HallBoardTable(entries: _board.entries, hasAnswer: _board.hasAnswer),
                ),
              ),
            ),
            const SizedBox(width: _gap),
            const Expanded(
              flex: 4,
              child: DeckReveal(
                delay: Duration(milliseconds: 150),
                child: DiagramPanel(
                  label: 'ÖDÜLLER',
                  tag: 'KAPANIŞTA SAHNEDE',
                  accentColor: DeckColors.googleYellow,
                  child: HallPrizeList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _statusTag() {
    if (widget.isFrozen) {
      return 'TABLO DONDU';
    }
    if (_board.isLastFetchFailed) {
      return 'BAĞLANTI BEKLENİYOR';
    }
    return '3 DAKİKA · PUANI KOD VERİR';
  }
}

const int _visibleRows = 10;

/// The first ten players as rows: place, name, rounds and score.
class HallBoardTable extends StatelessWidget {
  const HallBoardTable({required this.entries, required this.hasAnswer, super.key});

  static const double _rowGap = 6;
  static const double _rowRadius = 10;
  static const double _placeWidth = 64;
  static const double _placeSize = 28;
  static const double _nameSize = 28;
  static const double _roundsSize = 19;
  static const double _scoreSize = 30;
  static const double _emptySize = 32;
  static const double _podiumFillOpacity = 0.14;
  static const int _podiumPlaces = 3;

  final List<HallBoardEntry> entries;
  final bool hasAnswer;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: 0.28,
            child: Column(
              children: [
                for (var index = 0; index < _visibleRows; index++) ...[
                  Expanded(child: _skeletonRow(index + 1)),
                  if (index < _visibleRows - 1) const SizedBox(height: _rowGap),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 22),
            decoration: BoxDecoration(
              color: DeckColors.navy.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DeckColors.googleGreen.withValues(alpha: 0.55), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  hasAnswer ? 'İlk puanı bekliyoruz. QR kodu okutun!' : 'Tablo sahnede canlı açılır.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _emptySize,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.offWhite,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'İlk skor geldiğinde ilk 10 burada',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: 22,
                    color: DeckColors.offWhite.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final visible = entries.take(_visibleRows).toList();
    return Column(
      children: [
        for (var index = 0; index < _visibleRows; index++) ...[
          Expanded(
            child: index < visible.length
                ? DeckReveal(
                    delay: Duration(milliseconds: 60 + index * 45),
                    offset: const Offset(DeckMotion.slideNudge, 0),
                    child: _row(index + 1, visible[index]),
                  )
                : const SizedBox.shrink(),
          ),
          if (index < _visibleRows - 1) const SizedBox(height: _rowGap),
        ],
      ],
    );
  }

  Widget _skeletonRow(int place) {
    final isOnPodium = place <= _podiumPlaces;
    final placeColor = isOnPodium ? _placeColor(place) : DeckColors.outlineLight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_rowRadius),
        border: Border.all(color: placeColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _placeWidth,
            child: Text(
              '$place.',
              style: TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _placeSize,
                fontWeight: FontWeight.w700,
                color: placeColor,
              ),
            ),
          ),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: place.isEven ? 0.48 : 0.62,
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: DeckColors.outlineLight.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Container(
            width: 68,
            height: 16,
            decoration: BoxDecoration(
              color: placeColor.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(int place, HallBoardEntry entry) {
    final isOnPodium = place <= _podiumPlaces;
    final placeColor = _placeColor(place);
    return Container(
      key: ValueKey<String>('hall-board-row-$place'),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isOnPodium ? placeColor.withValues(alpha: _podiumFillOpacity) : DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(_rowRadius),
        border: Border.all(color: isOnPodium ? placeColor : DeckColors.outline),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _placeWidth,
            child: Text(
              '$place.',
              style: TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _placeSize,
                fontWeight: FontWeight.w700,
                color: placeColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              hallBoardDisplayName(entry.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: DeckFonts.sans,
                fontSize: _nameSize,
                fontWeight: FontWeight.w600,
                color: DeckColors.offWhite,
              ),
            ),
          ),
          Text(
            '${entry.rounds} tur',
            style: const TextStyle(fontFamily: DeckFonts.mono, fontSize: _roundsSize, color: DeckColors.mutedText),
          ),
          const SizedBox(width: 20),
          Text(
            '${entry.score}',
            style: const TextStyle(
              fontFamily: DeckFonts.mono,
              fontSize: _scoreSize,
              fontWeight: FontWeight.w700,
              color: DeckColors.googleYellow,
            ),
          ),
        ],
      ),
    );
  }
}

/// Framed photo of the physical stage prizes for the Konya main hall.
class _KonyaPrizesPhoto extends StatelessWidget {
  const _KonyaPrizesPhoto({this.fit = BoxFit.cover});

  static const double _radius = 16;

  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DeckColors.surfaceInset,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.65), width: 1.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/konya_prizes.jpg',
        width: double.infinity,
        height: double.infinity,
        fit: fit,
      ),
    );
  }
}

/// Izmir stage prize hero card (replaces Konya-badged prize photo with clean Dash + Izmir prizes).
class _IzmirPrizesHero extends StatelessWidget {
  const _IzmirPrizesHero({this.showPrizeRows = false});

  final bool showPrizeRows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DeckColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.65), width: 1.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: DeckColors.googleYellow.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: DeckColors.googleYellow.withValues(alpha: 0.6)),
                ),
                child: const Text(
                  'DEVFEST İZMİR · İLK 3 ÖDÜL',
                  style: TextStyle(
                    fontFamily: DeckFonts.mono,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: DeckColors.googleYellow,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: showPrizeRows ? 5 : 1,
            child: Center(
              child: DeckPulseHalo(
                color: DeckColors.googleYellow,
                maxScale: 1.18,
                active: DeckMotion.ambientEnabled(context),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: DeckColors.googleYellow, width: 3),
                  ),
                  child: Image.asset(
                    'assets/images/dash_original.png',
                    fit: BoxFit.contain,
                    semanticLabel: 'DevFest İzmir birincilik ödülü Dash',
                  ),
                ),
              ),
            ),
          ),
          if (showPrizeRows) ...[
            const SizedBox(height: 12),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < hallPrizes.length; index++) ...[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: DeckColors.surfaceInset,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: hallPrizes[index].color.withValues(alpha: 0.45)),
                        ),
                        child: Row(
                          children: [
                            _PrizeVectorIcon(
                              place: hallPrizes[index].place,
                              color: hallPrizes[index].color,
                              size: 32,
                              fallback: hallPrizes[index].icon,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  '${hallPrizes[index].place}. ${hallPrizes[index].name}',
                                  style: const TextStyle(
                                    fontFamily: DeckFonts.sans,
                                    fontSize: 22,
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
                    if (index < hallPrizes.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The three prizes, one row each, paired with the real prize photo (or Dash hero on Izmir).
class HallPrizeList extends StatelessWidget {
  const HallPrizeList({super.key});

  static const double _iconSize = 44;
  static const double _placeSize = 20;
  static const double _nameSize = 30;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(
          flex: 6,
          child: isIzmirDeck ? _IzmirPrizesHero() : _KonyaPrizesPhoto(fit: BoxFit.contain),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < hallPrizes.length; index++) ...[
                Expanded(child: _prizeTile(hallPrizes[index])),
                if (index < hallPrizes.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _prizeTile(HallPrize prize) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isIzmirDeck ? DeckColors.surfaceElevated : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isIzmirDeck ? Border.all(color: prize.color.withValues(alpha: 0.45), width: 1.5) : null,
      ),
      child: Row(
        children: [
          _PrizeVectorIcon(place: prize.place, color: prize.color, size: _iconSize, fallback: prize.icon),
          const SizedBox(width: 16),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${prize.place}. OLANA',
                    style: TextStyle(
                      fontFamily: DeckFonts.mono,
                      fontSize: _placeSize,
                      fontWeight: FontWeight.w700,
                      color: prize.color,
                    ),
                  ),
                  Text(
                    prize.name,
                    style: const TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _nameSize,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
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

/// The closing podium. The standing is frozen when the slide opens; [revealedPlaces] counts how
/// many places are shown, third place first.
class WinnersPodiumView extends StatefulWidget {
  const WinnersPodiumView({required this.revealedPlaces, this.board, super.key});

  final int revealedPlaces;

  /// Injected in tests; the slides share [HallBoard.instance].
  final HallBoard? board;

  @override
  State<WinnersPodiumView> createState() => _WinnersPodiumViewState();
}

class _WinnersPodiumViewState extends State<WinnersPodiumView> {
  static const double _gap = 18;
  static const int _firstPlaceFlex = 10;
  static const int _secondPlaceFlex = 8;
  static const int _thirdPlaceFlex = 7;
  static const int _totalFlex = 10;

  late final HallBoard _board = widget.board ?? HallBoard.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_freezeLatestStanding());
  }

  /// A board that was never frozen is read once more, so the podium is not older than the game.
  /// Never permanently freeze an empty board after a failed network read so stage Wi-Fi recovery works.
  Future<void> _freezeLatestStanding() async {
    if (!_board.isFrozen) {
      await _board.refresh();
    }
    if (_board.entries.isNotEmpty || (_board.hasAnswer && !_board.isLastFetchFailed)) {
      _board.freeze();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _board,
      builder: (context, _) {
        final podiumRow = Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _step(place: 2, flex: _secondPlaceFlex)),
            const SizedBox(width: _gap),
            Expanded(child: _step(place: 1, flex: _firstPlaceFlex)),
            const SizedBox(width: _gap),
            Expanded(child: _step(place: 3, flex: _thirdPlaceFlex)),
          ],
        );
        final podiumStack = Stack(
          children: [
            podiumRow,
            Positioned.fill(
              child: DeckCelebrationBurst(
                trigger: widget.revealedPlaces >= 3 && _board.entries.isNotEmpty,
              ),
            ),
          ],
        );
        final canRetry = !_board.isFrozen && _board.isLastFetchFailed && _board.entries.isEmpty;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: podiumStack),
                  if (canRetry) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        key: const ValueKey<String>('podium-retry-button'),
                        onPressed: () => unawaited(_freezeLatestStanding()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DeckColors.googleYellow,
                          side: BorderSide(color: DeckColors.googleYellow.withValues(alpha: 0.7)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        label: Text(
                          _board.isLastFetchFailed ? 'Bağlantı koptu · Yeniden dene' : 'Skorları yenile',
                          style: const TextStyle(
                            fontFamily: DeckFonts.sans,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: _gap),
            const Expanded(
              flex: 4,
              child: DeckReveal(
                delay: Duration(milliseconds: 220),
                child: DiagramPanel(
                  label: 'HEDİYELER',
                  tag: 'SAHNEDE',
                  accentColor: DeckColors.googleYellow,
                  child: isIzmirDeck ? _IzmirPrizesHero(showPrizeRows: true) : _KonyaPrizesPhoto(fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Third place is revealed first, the winner last.
  bool _isRevealed(int place) => widget.revealedPlaces > hallPrizes.length - place;

  Widget _step({required int place, required int flex}) {
    final entry = place <= _board.entries.length ? _board.entries[place - 1] : null;
    final prize = hallPrizes.firstWhere((candidate) => candidate.place == place);
    final delayMs = switch (place) {
      3 => 120,
      2 => 220,
      _ => 320,
    };
    return Column(
      children: [
        if (flex < _totalFlex) Spacer(flex: _totalFlex - flex),
        Expanded(
          flex: flex,
          child: DeckReveal(
            delay: Duration(milliseconds: delayMs),
            offset: const Offset(0, 36),
            child: _PodiumStep(prize: prize, entry: _isRevealed(place) ? entry : null, isRevealed: _isRevealed(place)),
          ),
        ),
      ],
    );
  }
}

class _PodiumStep extends StatefulWidget {
  const _PodiumStep({required this.prize, required this.entry, required this.isRevealed});

  static const double _radius = 20;
  static const double _fillOpacity = 0.16;
  static const double _unrevealedFillOpacity = 0.08;
  static const double _placeSize = 64;
  static const double _nameSize = 48;
  static const double _scoreSize = 28;
  static const double _prizeSize = 34;
  static const double _prizeIconSize = 60;
  static const double _hiddenSize = 104;
  static const Duration _revealDuration = Duration(milliseconds: 420);

  final HallPrize prize;
  final HallBoardEntry? entry;
  final bool isRevealed;

  @override
  State<_PodiumStep> createState() => _PodiumStepState();
}

class _PodiumStepState extends State<_PodiumStep> with SingleTickerProviderStateMixin {
  late final AnimationController _revealController;
  late final Animation<double> _revealScale;
  late final Animation<double> _revealOpacity;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(vsync: this, duration: _PodiumStep._revealDuration);
    _revealScale = Tween<double>(begin: 0.84, end: 1).animate(
      CurvedAnimation(parent: _revealController, curve: DeckMotion.pop),
    );
    _revealOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _revealController, curve: const Interval(0, 0.65, curve: DeckMotion.smooth)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (widget.isRevealed && DeckMotion.shouldAnimate(context)) {
      unawaited(_revealController.forward(from: 0));
    } else {
      _revealController.value = 1;
    }
  }

  @override
  void didUpdateWidget(_PodiumStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isRevealed && widget.isRevealed) {
      if (DeckMotion.shouldAnimate(context)) {
        unawaited(_revealController.forward(from: 0));
      } else {
        _revealController.value = 1;
      }
    } else if (oldWidget.isRevealed && !widget.isRevealed) {
      _revealController.value = 1;
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prize = widget.prize;
    final winner = widget.entry;
    final isRevealed = widget.isRevealed;
    final fillOpacity = isRevealed ? _PodiumStep._fillOpacity : _PodiumStep._unrevealedFillOpacity;
    final borderColor = isRevealed ? prize.color : prize.color.withValues(alpha: 0.65);

    return AnimatedContainer(
      key: ValueKey<String>('podium-step-${prize.place}'),
      duration: const Duration(milliseconds: 320),
      curve: DeckMotion.smooth,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Color.alphaBlend(prize.color.withValues(alpha: fillOpacity), DeckColors.surfaceElevated),
        borderRadius: BorderRadius.circular(_PodiumStep._radius),
        border: Border.all(color: borderColor, width: isRevealed ? 2.5 : 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${prize.place}.',
            style: TextStyle(
              fontFamily: DeckFonts.sans,
              fontSize: _PodiumStep._placeSize,
              fontWeight: FontWeight.w700,
              height: 1,
              color: prize.color,
            ),
          ),
          if (!isRevealed)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '?',
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: _PodiumStep._hiddenSize,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: prize.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sahnede canlı açılır',
                  style: TextStyle(
                    fontFamily: DeckFonts.sans,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: DeckColors.offWhite.withValues(alpha: 0.72),
                  ),
                ),
              ],
            )
          else
            FadeTransition(
              opacity: _revealOpacity,
              child: ScaleTransition(
                scale: _revealScale,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        winner == null ? 'Henüz kimse yok' : hallBoardDisplayName(winner.name),
                        style: const TextStyle(
                          fontFamily: DeckFonts.sans,
                          fontSize: _PodiumStep._nameSize,
                          fontWeight: FontWeight.w700,
                          color: DeckColors.offWhite,
                        ),
                      ),
                      if (winner != null)
                        Text(
                          '${winner.score} puan · ${winner.rounds} tur',
                          style: const TextStyle(
                            fontFamily: DeckFonts.mono,
                            fontSize: _PodiumStep._scoreSize,
                            color: DeckColors.googleYellow,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PrizeVectorIcon(
                place: prize.place,
                color: prize.color,
                size: _PodiumStep._prizeIconSize,
                fallback: prize.icon,
              ),
              const SizedBox(width: 14),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    prize.name,
                    style: const TextStyle(
                      fontFamily: DeckFonts.sans,
                      fontSize: _PodiumStep._prizeSize,
                      fontWeight: FontWeight.w700,
                      color: DeckColors.offWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrizeVectorIcon extends StatelessWidget {
  const _PrizeVectorIcon({
    required this.place,
    required this.color,
    required this.size,
    required this.fallback,
  });

  final int place;
  final Color color;
  final double size;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    if (place == 1) {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.08),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: color, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/images/dash_original.png',
          fit: BoxFit.contain,
          semanticLabel: 'Dash',
        ),
      );
    }
    if (place == 2 || place == 3) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _PrizeGlyphPainter(place: place, color: color)),
      );
    }
    return Icon(fallback, size: size, color: color);
  }
}

class _PrizeGlyphPainter extends CustomPainter {
  const _PrizeGlyphPainter({required this.place, required this.color});

  final int place;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color.withValues(alpha: 0.22);

    if (place == 2) {
      final leftLens = RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.34, size.width * 0.36, size.height * 0.34),
        Radius.circular(size.width * 0.12),
      );
      final rightLens = RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.56, size.height * 0.34, size.width * 0.36, size.height * 0.34),
        Radius.circular(size.width * 0.12),
      );
      canvas.drawRRect(leftLens, fill);
      canvas.drawRRect(rightLens, fill);
      canvas.drawRRect(leftLens, stroke);
      canvas.drawRRect(rightLens, stroke);
      canvas.drawLine(
        Offset(size.width * 0.44, size.height * 0.46),
        Offset(size.width * 0.56, size.height * 0.46),
        stroke,
      );
      return;
    }

    // Place 3: layered sticker sheet with folded peel corner.
    final backCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.1, size.width * 0.66, size.height * 0.66),
      Radius.circular(size.width * 0.12),
    );
    final frontCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.12, size.height * 0.24, size.width * 0.68, size.height * 0.66),
      Radius.circular(size.width * 0.12),
    );
    canvas.drawRRect(backCard, fill);
    canvas.drawRRect(backCard, stroke);
    canvas.drawRRect(frontCard, Paint()..color = DeckColors.surfaceElevated);
    canvas.drawRRect(frontCard, stroke);
    canvas.drawCircle(Offset(size.width * 0.46, size.height * 0.57), size.width * 0.13, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PrizeGlyphPainter oldDelegate) =>
      oldDelegate.place != place || oldDelegate.color != color;
}
