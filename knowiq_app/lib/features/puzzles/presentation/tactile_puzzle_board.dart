import 'package:flutter/material.dart';
import '../../../core/constants/motion_tokens.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/sound_fx_service.dart';
import '../../../core/widgets/confetti_burst.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../domain/tactile_puzzle_engine.dart';

/// Interactive tactile puzzle playground rendering all 6 [TactilePuzzleFamily]
/// modules (Sliding Tile, Circuit Path, Balance Scale, Shape Dial, Paper Folding,
/// and Route Planning) with Undo, Reset, Hints, and deterministic completion callbacks.
class TactilePuzzleStudioScreen extends StatefulWidget {
  final TactilePuzzleFamily initialFamily;
  final int difficulty;
  final int seed;
  final bool soundEnabled;
  final bool celebrationsEnabled;
  final void Function(TactilePuzzleSpec spec)? onSolved;

  const TactilePuzzleStudioScreen({
    super.key,
    this.initialFamily = TactilePuzzleFamily.slidingTile,
    this.difficulty = 1,
    this.seed = 1042,
    this.soundEnabled = true,
    this.celebrationsEnabled = true,
    this.onSolved,
  });

  @override
  State<TactilePuzzleStudioScreen> createState() =>
      _TactilePuzzleStudioScreenState();
}

class _TactilePuzzleStudioScreenState extends State<TactilePuzzleStudioScreen> {
  late TactilePuzzleFamily _family = widget.initialFamily;
  late int _difficulty = widget.difficulty;
  late int _seed = widget.seed;
  late TactilePuzzleSpec _spec;

  // Board states
  late List<int> _tiles;
  final List<List<int>> _tileUndo = [];
  late Set<int> _circuitActive;
  late Set<int> _selectedWeights;
  late int _quarterTurns;
  late Set<int> _foldPicks;
  late List<int> _routeSteps;
  bool _showHint = false;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _loadSpec();
  }

  void _loadSpec() {
    _spec = TactilePuzzleGenerator.generate(
      family: _family,
      difficulty: _difficulty,
      seed: _seed,
    );
    _tiles = List<int>.from(_spec.initialTiles);
    _tileUndo.clear();
    _circuitActive = {0, _spec.gridRows * _spec.gridCols - 1};
    _selectedWeights = {};
    _quarterTurns = _spec.initialQuarterTurns;
    _foldPicks = {};
    _routeSteps = [0];
    _showHint = false;
    _solved = false;
  }

  void _handleSolved() {
    if (_solved) return;
    _solved = true;
    SoundFxService.playAnswerFeedback(
      isCorrect: true,
      soundEnabled: widget.soundEnabled,
    );
    widget.onSolved?.call(_spec);
  }

  void _tapSlideTile(int idx) {
    if (_solved) return;
    final cols = _spec.gridCols;
    final emptyIdx = _tiles.indexOf(0);
    final r1 = idx ~/ cols;
    final c1 = idx % cols;
    final r2 = emptyIdx ~/ cols;
    final c2 = emptyIdx % cols;
    if ((r1 - r2).abs() + (c1 - c2).abs() != 1) return;

    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      _tileUndo.add(List<int>.from(_tiles));
      _tiles[emptyIdx] = _tiles[idx];
      _tiles[idx] = 0;
      if (TactilePuzzleValidator.isSlidingSolved(_tiles)) {
        _handleSolved();
      }
    });
  }

  void _toggleCircuitCell(int idx) {
    if (_solved) return;
    final last = _spec.gridRows * _spec.gridCols - 1;
    if (idx == 0 || idx == last || _spec.blockedCells.contains(idx)) return;
    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      if (_circuitActive.contains(idx)) {
        _circuitActive.remove(idx);
      } else {
        _circuitActive.add(idx);
      }
      if (TactilePuzzleValidator.hasValidCircuitPath(
        rows: _spec.gridRows,
        cols: _spec.gridCols,
        blocked: _spec.blockedCells.toSet(),
        activePathOnly: _circuitActive,
      )) {
        _handleSolved();
      }
    });
  }

  void _toggleWeight(int w) {
    if (_solved) return;
    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      if (_selectedWeights.contains(w)) {
        _selectedWeights.remove(w);
      } else {
        _selectedWeights.add(w);
      }
      final rightSum =
          _spec.existingRightWeight + _selectedWeights.fold<int>(0, (a, b) => a + b);
      if (rightSum == _spec.leftTotalWeight) {
        _handleSolved();
      }
    });
  }

  void _rotateDial(int delta) {
    if (_solved) return;
    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      _quarterTurns = (_quarterTurns + delta) % 4;
      if (_quarterTurns < 0) _quarterTurns += 4;
      if (_quarterTurns == _spec.targetQuarterTurns) {
        _handleSolved();
      }
    });
  }

  void _toggleFoldCell(int idx) {
    if (_solved) return;
    if (_spec.foldSourceCells.contains(idx)) return;
    final inExpectedHalf = _spec.foldHorizontalAxis ? (idx >= 8) : ((idx % 4) >= 2);
    if (!inExpectedHalf) return;
    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      if (_foldPicks.contains(idx)) {
        _foldPicks.remove(idx);
      } else {
        _foldPicks.add(idx);
      }
      final target = _spec.expectedFoldCells.toSet();
      if (_foldPicks.length == target.length && _foldPicks.containsAll(target)) {
        _handleSolved();
      }
    });
  }

  void _tapRouteCell(int idx) {
    if (_solved) return;
    if (_spec.blockedCells.contains(idx)) return;
    if (_routeSteps.length > 1 && idx == _routeSteps[_routeSteps.length - 2]) {
      SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
      setState(() => _routeSteps.removeLast());
      return;
    }
    if (_routeSteps.contains(idx)) return;
    final prev = _routeSteps.last;
    final cols = _spec.gridCols;
    final dr = (prev ~/ cols - idx ~/ cols).abs();
    final dc = (prev % cols - idx % cols).abs();
    if (dr + dc != 1) return;
    SoundFxService.tapSelection(soundEnabled: widget.soundEnabled);
    setState(() {
      _routeSteps.add(idx);
      if (TactilePuzzleValidator.hasValidRouteViaWaypoint(
        rows: _spec.gridRows,
        cols: cols,
        waypoint: _spec.routeWaypointCell,
        blocked: _spec.blockedCells.toSet(),
        playerSequence: _routeSteps,
      )) {
        _handleSolved();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Puzzle Studio'),
        actions: [
          IconButton(
            tooltip: 'New Seed',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: () => setState(() {
              _seed += 137;
              _loadSpec();
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final fam in TactilePuzzleFamily.values)
                  ChoiceChip(
                    label: Text(fam.title),
                    selected: _family == fam,
                    onSelected: (_) => setState(() {
                      _family = fam;
                      _loadSpec();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('Easy')),
                ButtonSegment(value: 2, label: Text('Medium')),
                ButtonSegment(value: 3, label: Text('Hard')),
              ],
              selected: {_difficulty},
              onSelectionChanged: (sel) => setState(() {
                _difficulty = sel.first;
                _loadSpec();
              }),
            ),
            const SizedBox(height: 14),
            KnowSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_spec.family.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(_spec.objective, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: KnowMotionTokens.duration(
                        context, KnowMotionTokens.card),
                    switchInCurve: KnowMotionTokens.easeOut,
                    child: KeyedSubtree(
                      key: ValueKey('${_family.name}_$_seed'),
                      child: _buildBoard(c, theme),
                    ),
                  ),
                  if (_showHint) ...[
                    const SizedBox(height: 14),
                    KnowSurfaceCard(
                      color: c.primarySoft,
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _spec.hint,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: c.primary),
                      ),
                    ),
                  ],
                  if (_solved) ...[
                    const SizedBox(height: 14),
                    KnowSpringPop(
                      child: KnowSurfaceCard(
                        color: c.emeraldSoft,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            KnowAnimatedCheckmark(
                              size: 28,
                              color: c.emerald,
                              showRing: true,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Puzzle Solved!',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: c.emerald),
                                  ),
                                  Text(
                                    _spec.explanation,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          if (!_solved &&
                              _family == TactilePuzzleFamily.slidingTile &&
                              _tileUndo.isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => setState(() {
                                _tiles = _tileUndo.removeLast();
                              }),
                              icon: const Icon(Icons.undo_rounded, size: 17),
                              label: const Text('Undo'),
                            ),
                          OutlinedButton.icon(
                            onPressed: () => setState(_loadSpec),
                            icon: const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text('Reset'),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _showHint = !_showHint),
                        icon: const Icon(Icons.lightbulb_outline_rounded,
                            size: 18),
                        label: Text(_showHint ? 'Hide hint' : 'Hint'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
            if (_solved && widget.celebrationsEnabled)
              const Align(
                alignment: Alignment.topCenter,
                child: ConfettiBurst(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(KnowColors c, ThemeData theme) {
    switch (_family) {
      case TactilePuzzleFamily.slidingTile:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _spec.gridCols,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _tiles.length,
              itemBuilder: (_, i) {
                final val = _tiles[i];
                if (val == 0) {
                  return Container(
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                  );
                }
                final inPlace = val == i + 1;
                return KnowInteractiveSurface(
                  onTap: () => _tapSlideTile(i),
                  borderRadius: BorderRadius.circular(14),
                  color: inPlace ? c.emeraldSoft : c.primarySoft,
                  border: Border.all(
                    color: inPlace ? c.emerald : c.primary,
                    width: 1.6,
                  ),
                  child: Center(
                    child: Text(
                      '$val',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: inPlace ? c.emerald : c.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );

      case TactilePuzzleFamily.circuitConnect:
        final total = _spec.gridRows * _spec.gridCols;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _spec.gridCols,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: total,
              itemBuilder: (_, i) {
                final isBlocked = _spec.blockedCells.contains(i);
                final isStart = i == 0;
                final isEnd = i == total - 1;
                final active = _circuitActive.contains(i);
                return KnowInteractiveSurface(
                  onTap: () => _toggleCircuitCell(i),
                  borderRadius: BorderRadius.circular(12),
                  color: isBlocked
                      ? c.borderStrong
                      : (active
                          ? (_solved ? c.emeraldSoft : c.primarySoft)
                          : c.surfaceSubtle),
                  border: Border.all(
                    color: isBlocked
                        ? c.borderStrong
                        : (active
                            ? (_solved ? c.emerald : c.primary)
                            : c.border),
                    width: active ? 2 : 1,
                  ),
                  child: Center(
                    child: isBlocked
                        ? Icon(Icons.block_rounded,
                            size: 20, color: c.textSecondary)
                        : Text(
                            isStart
                                ? 'IN'
                                : (isEnd ? 'OUT' : (active ? '⚡' : '·')),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: active ? c.primary : c.textSecondary,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        );

      case TactilePuzzleFamily.balanceScale:
        final rightSum = _spec.existingRightWeight +
            _selectedWeights.fold<int>(0, (a, b) => a + b);
        final diff = (rightSum - _spec.leftTotalWeight).clamp(-12, 12);
        final tilt = diff * 0.018;
        return Column(
          children: [
            AnimatedRotation(
              turns: tilt,
              duration: const Duration(milliseconds: 220),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _solved ? c.emeraldSoft : c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _solved ? c.emerald : c.borderStrong,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Left: ${_spec.leftTotalWeight}g',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      _solved
                          ? Icons.balance_rounded
                          : Icons.linear_scale_rounded,
                      color: _solved ? c.emerald : c.primary,
                    ),
                    Text(
                      'Right: ${rightSum}g',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _solved ? c.emerald : c.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                for (final w in _spec.weightChoices)
                  FilterChip(
                    label: Text('${w}g'),
                    selected: _selectedWeights.contains(w),
                    onSelected: (_) => _toggleWeight(w),
                  ),
              ],
            ),
          ],
        );

      case TactilePuzzleFamily.shapeRotation:
        final currentDeg = _quarterTurns * 90;
        final goalDeg = _spec.targetQuarterTurns * 90;
        return Column(
          children: [
            Text(
              'Goal Bearing: $goalDeg° · Current: $currentDeg°',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onHorizontalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                if (v.abs() > 80) _rotateDial(v > 0 ? 1 : -1);
              },
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _solved ? c.emeraldSoft : c.primarySoft,
                  border: Border.all(
                    color: _solved ? c.emerald : c.primary,
                    width: 2,
                  ),
                ),
                child: AnimatedRotation(
                  turns: _quarterTurns / 4.0,
                  duration: const Duration(milliseconds: 180),
                  child: Transform.rotate(
                    angle: 0,
                    child: Icon(
                      Icons.navigation_rounded,
                      size: 48,
                      color: _solved ? c.emerald : c.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _rotateDial(-1),
                  icon: const Icon(Icons.rotate_left_rounded),
                  label: const Text('-90°'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => _rotateDial(1),
                  icon: const Icon(Icons.rotate_right_rounded),
                  label: const Text('+90°'),
                ),
              ],
            ),
          ],
        );

      case TactilePuzzleFamily.paperFolding:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 16,
              itemBuilder: (_, i) {
                final isSrc = _spec.foldSourceCells.contains(i);
                final picked = _foldPicks.contains(i);
                final isTargetHalf =
                    _spec.foldHorizontalAxis ? (i >= 8) : ((i % 4) >= 2);
                return KnowInteractiveSurface(
                  onTap: isTargetHalf ? () => _toggleFoldCell(i) : null,
                  borderRadius: BorderRadius.circular(12),
                  color: isSrc
                      ? c.primary
                      : (picked
                          ? (_solved ? c.emerald : c.amber)
                          : (isTargetHalf ? c.surfaceSubtle : c.primarySoft)),
                  border: Border.all(
                    color: picked ? c.primary : c.border,
                    width: (isSrc || picked) ? 2 : 1,
                  ),
                  child: Center(
                    child: Icon(
                      isSrc || picked
                          ? Icons.radio_button_checked_rounded
                          : Icons.crop_square_rounded,
                      size: 18,
                      color: (isSrc || picked) ? Colors.white : c.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        );

      case TactilePuzzleFamily.routePlan:
        final lastCell = _spec.gridRows * _spec.gridCols - 1;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _spec.gridCols,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _spec.gridRows * _spec.gridCols,
              itemBuilder: (_, i) {
                final blocked = _spec.blockedCells.contains(i);
                final inPath = _routeSteps.contains(i);
                final isHead = _routeSteps.last == i;
                final isWay = i == _spec.routeWaypointCell;
                final label = i == 0
                    ? 'S'
                    : (i == lastCell ? 'G' : (isWay ? '★' : (inPath ? '•' : '')));
                return KnowInteractiveSurface(
                  onTap: () => _tapRouteCell(i),
                  borderRadius: BorderRadius.circular(12),
                  color: blocked
                      ? c.borderStrong
                      : (isHead
                          ? (_solved ? c.emerald : c.primary)
                          : (inPath ? c.primarySoft : c.surfaceSubtle)),
                  border: Border.all(
                    color: isWay ? c.amber : (inPath ? c.primary : c.border),
                    width: isWay || isHead ? 2 : 1,
                  ),
                  child: Center(
                    child: blocked
                        ? Icon(Icons.landscape_rounded,
                            size: 18, color: c.textSecondary)
                        : Text(
                            label,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: isHead
                                  ? Colors.white
                                  : (isWay ? c.amber : c.primary),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        );
    }
  }
}
