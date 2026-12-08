import 'dart:collection';
import '../../../core/utils/seeded_rng.dart';

enum TactilePuzzleFamily {
  slidingTile('Sliding Tiles', 'Order numbers logically with legal slides'),
  circuitConnect('Circuit Path', 'Route continuous power from IN to OUT'),
  balanceScale('Balance Scale', 'Place counterweights to balance both pans'),
  shapeRotation('Shape Dial', 'Rotate the target piece to match the goal angle'),
  paperFolding('Paper Folding', 'Predict the mirrored punch holes across the fold'),
  routePlan('Route Planning', 'Plot a step-by-step path via ★ to the exit');

  final String title;
  final String objective;
  const TactilePuzzleFamily(this.title, this.objective);
}

class TactilePuzzleSpec {
  final String puzzleId;
  final TactilePuzzleFamily family;
  final int difficulty; // 1..3
  final String objective;
  final int seed;
  final String version;
  final String hint;
  final String explanation;
  final int estimatedSeconds;

  // Sliding tile fields
  final int gridRows;
  final int gridCols;
  final List<int> initialTiles; // 0 = empty

  // Circuit fields
  final List<int> blockedCells; // linear indices that cannot conduct

  // Balance fields
  final int leftTotalWeight;
  final int existingRightWeight;
  final List<int> weightChoices;

  // Rotation fields
  final int targetQuarterTurns; // 1, 2, or 3 (90, 180, 270 deg)
  final int initialQuarterTurns;

  // Paper Folding fields (4x4 grid)
  final List<int> foldSourceCells;
  final List<int> expectedFoldCells;
  final bool foldHorizontalAxis;

  // Route Planning field (4x4 grid, 0 -> routeWaypointCell -> 15)
  final int routeWaypointCell;

  const TactilePuzzleSpec({
    required this.puzzleId,
    required this.family,
    required this.difficulty,
    required this.objective,
    required this.seed,
    this.version = '2.0.0',
    required this.hint,
    required this.explanation,
    this.estimatedSeconds = 45,
    this.gridRows = 3,
    this.gridCols = 3,
    this.initialTiles = const [],
    this.blockedCells = const [],
    this.leftTotalWeight = 0,
    this.existingRightWeight = 0,
    this.weightChoices = const [],
    this.targetQuarterTurns = 1,
    this.initialQuarterTurns = 0,
    this.foldSourceCells = const [],
    this.expectedFoldCells = const [],
    this.foldHorizontalAxis = false,
    this.routeWaypointCell = 5,
  });
}

/// Automated solvability verifier & deterministic solution validator.
abstract final class TactilePuzzleValidator {
  static bool isSolvable(TactilePuzzleSpec spec) {
    switch (spec.family) {
      case TactilePuzzleFamily.slidingTile:
        return isSlidingSolvable(
          spec.initialTiles,
          rows: spec.gridRows,
          cols: spec.gridCols,
        );
      case TactilePuzzleFamily.circuitConnect:
        return hasValidCircuitPath(
          rows: spec.gridRows,
          cols: spec.gridCols,
          blocked: spec.blockedCells.toSet(),
        );
      case TactilePuzzleFamily.balanceScale:
        final needed = spec.leftTotalWeight - spec.existingRightWeight;
        if (needed <= 0) return false;
        // Subset sum check across weightChoices
        final reachable = <int>{0};
        for (final w in spec.weightChoices) {
          reachable.addAll(reachable.map((s) => s + w).toList());
        }
        return reachable.contains(needed);
      case TactilePuzzleFamily.shapeRotation:
        return spec.targetQuarterTurns >= 1 && spec.targetQuarterTurns <= 3;
      case TactilePuzzleFamily.paperFolding:
        return spec.foldSourceCells.isNotEmpty &&
            spec.expectedFoldCells.isNotEmpty;
      case TactilePuzzleFamily.routePlan:
        return hasValidRouteViaWaypoint(
          rows: spec.gridRows,
          cols: spec.gridCols,
          waypoint: spec.routeWaypointCell,
          blocked: spec.blockedCells.toSet(),
        );
    }
  }

  /// Checks two-stage orthogonal reachability: 0 -> waypoint -> lastCell.
  static bool hasValidRouteViaWaypoint({
    required int rows,
    required int cols,
    required int waypoint,
    required Set<int> blocked,
    List<int>? playerSequence,
  }) {
    final goal = rows * cols - 1;
    if (blocked.contains(0) ||
        blocked.contains(waypoint) ||
        blocked.contains(goal)) {
      return false;
    }
    if (playerSequence != null) {
      if (playerSequence.isEmpty ||
          playerSequence.first != 0 ||
          playerSequence.last != goal ||
          !playerSequence.contains(waypoint)) {
        return false;
      }
      for (var i = 1; i < playerSequence.length; i++) {
        final prev = playerSequence[i - 1];
        final curr = playerSequence[i];
        if (blocked.contains(curr)) return false;
        final dr = (prev ~/ cols - curr ~/ cols).abs();
        final dc = (prev % cols - curr % cols).abs();
        if (dr + dc != 1) return false;
      }
      return true;
    }

    final failed = <int>{};
    bool dfs(int cur, int mask, bool seenWaypoint) {
      final hit = seenWaypoint || cur == waypoint;
      if (cur == goal) return hit;
      final stateKey = (mask << 6) | (cur << 1) | (hit ? 1 : 0);
      if (failed.contains(stateKey)) return false;

      final r = cur ~/ cols;
      final c = cur % cols;
      for (final nxt in [
        if (r > 0) (r - 1) * cols + c,
        if (r < rows - 1) (r + 1) * cols + c,
        if (c > 0) r * cols + (c - 1),
        if (c < cols - 1) r * cols + (c + 1),
      ]) {
        final bit = 1 << nxt;
        if ((mask & bit) == 0 && !blocked.contains(nxt)) {
          if (dfs(nxt, mask | bit, hit)) return true;
        }
      }
      failed.add(stateKey);
      return false;
    }

    return dfs(0, 1, false);
  }

  /// Standard inversion-parity theorem for N x M sliding puzzles.
  static bool isSlidingSolvable(
    List<int> tiles, {
    required int rows,
    required int cols,
  }) {
    if (tiles.length != rows * cols) return false;
    final seen = tiles.toSet();
    if (seen.length != tiles.length) return false;
    if (!seen.contains(0)) return false;

    var inversions = 0;
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i] == 0) continue;
      for (var j = i + 1; j < tiles.length; j++) {
        if (tiles[j] == 0) continue;
        if (tiles[i] > tiles[j]) inversions++;
      }
    }
    if (cols.isOdd) {
      return inversions.isEven;
    }
    final emptyIdx = tiles.indexOf(0);
    final emptyRowFromBottom = rows - (emptyIdx ~/ cols);
    return (emptyRowFromBottom.isOdd && inversions.isEven) ||
        (emptyRowFromBottom.isEven && inversions.isOdd);
  }

  static bool isSlidingSolved(List<int> tiles) {
    if (tiles.isEmpty) return false;
    for (var i = 0; i < tiles.length - 1; i++) {
      if (tiles[i] != i + 1) return false;
    }
    return tiles.last == 0;
  }

  /// BFS connectivity check from top-left (0) to bottom-right (rows*cols - 1).
  static bool hasValidCircuitPath({
    required int rows,
    required int cols,
    required Set<int> blocked,
    Set<int>? activePathOnly,
  }) {
    final start = 0;
    final goal = rows * cols - 1;
    if (blocked.contains(start) || blocked.contains(goal)) return false;
    if (activePathOnly != null &&
        (!activePathOnly.contains(start) || !activePathOnly.contains(goal))) {
      return false;
    }

    final q = Queue<int>()..add(start);
    final visited = <int>{start};
    while (q.isNotEmpty) {
      final curr = q.removeFirst();
      if (curr == goal) return true;
      final r = curr ~/ cols;
      final c = curr % cols;
      final neighbors = <int>[
        if (r > 0) (r - 1) * cols + c,
        if (r < rows - 1) (r + 1) * cols + c,
        if (c > 0) r * cols + (c - 1),
        if (c < cols - 1) r * cols + (c + 1),
      ];
      for (final next in neighbors) {
        if (visited.contains(next) || blocked.contains(next)) continue;
        if (activePathOnly != null && !activePathOnly.contains(next)) continue;
        visited.add(next);
        q.add(next);
      }
    }
    return false;
  }
}

/// Deterministic tactile puzzle generator guaranteed to produce solvable boards.
abstract final class TactilePuzzleGenerator {
  static TactilePuzzleSpec generate({
    required TactilePuzzleFamily family,
    required int difficulty,
    required int seed,
  }) {
    final d = difficulty.clamp(1, 3);
    final rng = SeededRng(seed);
    switch (family) {
      case TactilePuzzleFamily.slidingTile:
        final rows = d == 1 ? 2 : 3;
        final cols = 3;
        final tiles = [for (var i = 1; i < rows * cols; i++) i, 0];
        var emptyIdx = tiles.length - 1;
        var prevIdx = -1;
        final scrambleSteps = d == 1 ? 10 : (d == 2 ? 18 : 26);
        for (var s = 0; s < scrambleSteps; s++) {
          final r = emptyIdx ~/ cols;
          final c = emptyIdx % cols;
          final moves = <int>[
            if (r > 0) (r - 1) * cols + c,
            if (r < rows - 1) (r + 1) * cols + c,
            if (c > 0) r * cols + (c - 1),
            if (c < cols - 1) r * cols + (c + 1),
          ]..remove(prevIdx);
          final pick = moves[rng.nextInt(moves.length)];
          tiles[emptyIdx] = tiles[pick];
          tiles[pick] = 0;
          prevIdx = emptyIdx;
          emptyIdx = pick;
        }
        // Guarantee non-trivial start
        if (TactilePuzzleValidator.isSlidingSolved(tiles)) {
          final last = tiles.length - 1;
          tiles[last] = tiles[last - 1];
          tiles[last - 1] = 0;
        }
        return TactilePuzzleSpec(
          puzzleId: 'tac_slide_d${d}_$seed',
          family: family,
          difficulty: d,
          objective: 'Arrange tiles 1–${rows * cols - 1} in ascending order.',
          seed: seed,
          hint: 'Lock the top row in order first, then solve the remaining tiles.',
          explanation:
              'Sliding adjacent tiles along valid paths preserves permutation parity until ascending order is restored.',
          estimatedSeconds: d == 1 ? 30 : 55,
          gridRows: rows,
          gridCols: cols,
          initialTiles: List.unmodifiable(tiles),
        );

      case TactilePuzzleFamily.circuitConnect:
        final rows = d >= 3 ? 4 : 3;
        final cols = d >= 2 ? 4 : 3;
        final blocked = <int>{};
        final obstacleBudget = d == 1 ? 2 : (d == 2 ? 4 : 5);
        for (var k = 0; k < 24 && blocked.length < obstacleBudget; k++) {
          final cand = rng.nextInt(rows * cols);
          if (cand == 0 || cand == rows * cols - 1 || blocked.contains(cand)) {
            continue;
          }
          final trial = {...blocked, cand};
          if (TactilePuzzleValidator.hasValidCircuitPath(
            rows: rows,
            cols: cols,
            blocked: trial,
          )) {
            blocked.add(cand);
          }
        }
        return TactilePuzzleSpec(
          puzzleId: 'tac_circuit_d${d}_$seed',
          family: family,
          difficulty: d,
          objective:
              'Tap open nodes to route an unbroken circuit from IN (top-left) to OUT (bottom-right).',
          seed: seed,
          hint: 'Only horizontally or vertically adjacent nodes conduct power.',
          explanation:
              'Graph reachability succeeds when adjacent open nodes form an uninterrupted orthogonal path from IN to OUT.',
          estimatedSeconds: 35,
          gridRows: rows,
          gridCols: cols,
          blockedCells: List.unmodifiable(blocked.toList()..sort()),
        );

      case TactilePuzzleFamily.balanceScale:
        final existingRight = d == 1 ? 3 : (d == 2 ? 5 : 7);
        final pool = d == 1
            ? [2, 3, 5, 7, 8]
            : (d == 2 ? [2, 4, 5, 7, 9, 11] : [3, 4, 6, 8, 11, 13]);
        final a = pool[rng.nextInt(pool.length)];
        final b = pool[(rng.nextInt(pool.length - 1) + 1) % pool.length];
        final targetDelta = (a == b && d == 1) ? a + 3 : a + (d >= 2 ? b : 0);
        final choices = <int>{a, b, ...pool.take(4)}.toList()..sort();
        // Ensure exact needed delta is achievable
        final leftTotal = existingRight +
            (choices.contains(targetDelta)
                ? targetDelta
                : choices.first + choices.last);
        return TactilePuzzleSpec(
          puzzleId: 'tac_balance_d${d}_$seed',
          family: family,
          difficulty: d,
          objective:
              'Add weights to the right pan until Left (${leftTotal}g) equals Right.',
          seed: seed,
          hint: 'Compute the difference: ${leftTotal}g − ${existingRight}g = ?g.',
          explanation:
              'Equilibrium holds when total left mass (${leftTotal}g) equals existing right mass (${existingRight}g) plus added counterweights.',
          estimatedSeconds: 25,
          leftTotalWeight: leftTotal,
          existingRightWeight: existingRight,
          weightChoices: List.unmodifiable(choices),
        );

      case TactilePuzzleFamily.shapeRotation:
        final target = 1 + rng.nextInt(3); // 90, 180, 270 deg clockwise
        return TactilePuzzleSpec(
          puzzleId: 'tac_rotate_d${d}_$seed',
          family: family,
          difficulty: d,
          objective:
              'Rotate the compass arrow to ${target * 90}° clockwise to match the target bearing.',
          seed: seed,
          hint: 'Each +90° tap or right swipe rotates one quarter-turn clockwise.',
          explanation:
              'Every 90° quarter-turn steps clockwise around the 360° circle: 90° → 180° → 270° → 0°.',
          estimatedSeconds: 20,
          targetQuarterTurns: target,
          initialQuarterTurns: 0,
        );

      case TactilePuzzleFamily.paperFolding:
        final horiz = d >= 2 && rng.nextInt(2) == 1;
        final punchPool = horiz
            ? const [0, 1, 2, 3, 4, 5, 6, 7] // top half of 4x4
            : const [0, 1, 4, 5, 8, 9, 12, 13]; // left half of 4x4
        final shuffled = rng.shuffled(punchPool);
        final punchCount = d == 1 ? 2 : (d == 2 ? 3 : 4);
        final src = shuffled.take(punchCount).toList()..sort();
        final mirrored = src.map((idx) {
          final r = idx ~/ 4;
          final c = idx % 4;
          return horiz ? (3 - r) * 4 + c : r * 4 + (3 - c);
        }).toList()
          ..sort();
        return TactilePuzzleSpec(
          puzzleId: 'tac_fold_d${d}_$seed',
          family: family,
          difficulty: d,
          objective: horiz
              ? 'Sheet is folded top-over-bottom along the middle crease. Tap where the unfolded holes mirror on the bottom half.'
              : 'Sheet is folded left-over-right along the center crease. Tap where the unfolded holes mirror on the right half.',
          seed: seed,
          hint: horiz
              ? 'Top row reflects symmetrically into the bottom row (r → 3 - r).'
              : 'Left column reflects symmetrically into the right column (c → 3 - c).',
          explanation:
              'Reflecting holes across the fold axis preserves perpendicular distance from the center crease.',
          estimatedSeconds: 30,
          gridRows: 4,
          gridCols: 4,
          foldSourceCells: List.unmodifiable(src),
          expectedFoldCells: List.unmodifiable(mirrored),
          foldHorizontalAxis: horiz,
        );

      case TactilePuzzleFamily.routePlan:
        const rows = 4;
        const cols = 4;
        final waypoint = rng.nextInt(2) == 0 ? 5 : 6;
        final blocked = <int>{};
        final budget = d == 1 ? 2 : (d == 2 ? 3 : 4);
        for (var k = 0; k < 20 && blocked.length < budget; k++) {
          final cand = rng.nextInt(rows * cols);
          if (cand == 0 ||
              cand == waypoint ||
              cand == rows * cols - 1 ||
              blocked.contains(cand)) {
            continue;
          }
          final trial = {...blocked, cand};
          if (TactilePuzzleValidator.hasValidRouteViaWaypoint(
            rows: rows,
            cols: cols,
            waypoint: waypoint,
            blocked: trial,
          )) {
            blocked.add(cand);
          }
        }
        return TactilePuzzleSpec(
          puzzleId: 'tac_route_d${d}_$seed',
          family: family,
          difficulty: d,
          objective:
              'Step orthogonally from S through checkpoint ★ and reach exit G without hitting barriers.',
          seed: seed,
          hint:
              'Tap adjacent tiles one step at a time from your current marker; ensure you visit ★ before G.',
          explanation:
              'Valid route planning chains orthogonally adjacent tiles while passing required checkpoints around obstacles.',
          estimatedSeconds: 40,
          gridRows: rows,
          gridCols: cols,
          blockedCells: List.unmodifiable(blocked.toList()..sort()),
          routeWaypointCell: waypoint,
        );
    }
  }
}
