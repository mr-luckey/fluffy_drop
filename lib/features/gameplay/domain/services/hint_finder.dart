import 'dart:collection';

import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';

class HintMove {
  const HintMove({required this.wellId, required this.delta});

  final String wellId;
  final GridPos delta;
}

/// Finds one safe move that advances toward a win.
class HintFinder {
  HintFinder({BoardRulesEngine? engine})
      : _engine = engine ?? const BoardRulesEngine();

  final BoardRulesEngine _engine;

  static const _dirs = [
    GridPos(r: -1, c: 0),
    GridPos(r: 1, c: 0),
    GridPos(r: 0, c: -1),
    GridPos(r: 0, c: 1),
  ];

  /// First move of a shortest winning path when searchable; else a greedy
  /// progress move (never onto bombs).
  HintMove? findHint(BoardState start, {int moveBudget = 28}) {
    if (_isWon(start) || start.wells.isEmpty) return null;

    // Small boards: full BFS for optimal hint.
    if (start.wells.length <= 3 && start.rows <= 6) {
      final bfs = _bfsFirstMove(start, moveBudget: moveBudget);
      if (bfs != null) return bfs;
    }

    return greedyHint(start);
  }

  HintMove? _bfsFirstMove(BoardState start, {required int moveBudget}) {
    final visited = <String>{_key(start)};
    final queue = Queue<({BoardState state, int moves, HintMove? first})>();
    queue.add((state: start, moves: 0, first: null));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current.moves >= moveBudget) continue;

      for (final well in current.state.wells) {
        for (final delta in _dirs) {
          final result = _engine.tryMove(
            state: current.state,
            wellId: well.id,
            delta: delta,
          );
          if (!result.moved || result.failed) continue;

          final first =
              current.first ?? HintMove(wellId: well.id, delta: delta);

          if (result.won) return first;

          final k = _key(result.state);
          if (!visited.add(k)) continue;
          queue.add((
            state: result.state,
            moves: current.moves + 1,
            first: first,
          ));
        }
      }
    }
    return null;
  }

  /// Prefer: absorb/clear → move gate wells onto their row → approach fluffy.
  HintMove? greedyHint(BoardState state) {
    HintMove? absorbMove;
    HintMove? gateAlignMove;
    HintMove? approachMove;

    // Sort wells: later gates first (wN before w1) so nested blockers unpack correctly.
    final wells = List.of(state.wells)
      ..sort((a, b) {
        final ai = _wellIndex(a.id);
        final bi = _wellIndex(b.id);
        final byId = bi.compareTo(ai);
        if (byId != 0) return byId;
        final aAligned = _alignedWithTarget(state, a);
        final bAligned = _alignedWithTarget(state, b);
        if (aAligned == bAligned) return 0;
        return aAligned ? 1 : -1;
      });

    for (final well in wells) {
      for (final delta in _dirs) {
        final result = _engine.tryMove(
          state: state,
          wellId: well.id,
          delta: delta,
        );
        if (!result.moved || result.failed) continue;
        final move = HintMove(wellId: well.id, delta: delta);

        if (result.absorbedCount > 0 || result.cleared || result.won) {
          return move;
        }
        absorbMove ??= move;

        final target = _nearestTarget(state, well);
        if (target == null) continue;

        final after = result.state.wellById(well.id);
        if (after == null) continue;

        // Align onto target row/col before approaching.
        final needsRow = well.origin.r != target.r;
        final needsCol = well.origin.c != target.c;
        if (needsRow && after.origin.r == target.r) {
          gateAlignMove ??= move;
        }
        if (needsCol && !needsRow && after.origin.c == target.c) {
          gateAlignMove ??= move;
        }

        final beforeDist =
            (well.origin.r - target.r).abs() + (well.origin.c - target.c).abs();
        final afterDist =
            (after.origin.r - target.r).abs() + (after.origin.c - target.c).abs();
        if (afterDist < beforeDist) {
          approachMove ??= move;
        }
      }
    }
    return gateAlignMove ?? approachMove ?? absorbMove;
  }

  int _wellIndex(String id) {
    final digits = String.fromCharCodes(
      id.codeUnits.where((c) => c >= 48 && c <= 57),
    );
    return int.tryParse(digits) ?? 0;
  }

  bool _alignedWithTarget(BoardState state, Well well) {
    final target = _nearestTarget(state, well);
    if (target == null) return true;
    return well.origin.r == target.r || well.origin.c == target.c;
  }

  GridPos? _nearestTarget(BoardState state, Well well) {
    final targets = state.fluffies
        .where((f) => f.color == well.color && f.cell != null)
        .map((f) => f.cell!)
        .toList();
    if (targets.isEmpty) return null;
    targets.sort((a, b) {
      final da = (well.origin.r - a.r).abs() + (well.origin.c - a.c).abs();
      final db = (well.origin.r - b.r).abs() + (well.origin.c - b.c).abs();
      return da.compareTo(db);
    });
    return targets.first;
  }

  bool _isWon(BoardState state) {
    if (state.fluffies.isNotEmpty) return false;
    for (final q in state.queues) {
      if (q.fluffies.isNotEmpty) return false;
    }
    return true;
  }

  String _key(BoardState s) {
    final wells = s.wells
        .map((w) => '${w.id}:${w.origin.r},${w.origin.c}:${w.filled}')
        .join('|');
    final fluffies = s.fluffies
        .map((f) => '${f.id}:${f.cell?.r},${f.cell?.c}')
        .join('|');
    final queues = s.queues
        .map((q) => '${q.id}:${q.fluffies.map((f) => f.id).join(',')}')
        .join('|');
    return '$wells#$fluffies#$queues';
  }
}
