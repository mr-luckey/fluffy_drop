import 'dart:collection';

import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/hint_finder.dart';

class SolvabilitySolver {
  SolvabilitySolver({BoardRulesEngine? engine})
      : _engine = engine ?? const BoardRulesEngine(),
        _hints = HintFinder(engine: engine ?? const BoardRulesEngine());

  final BoardRulesEngine _engine;
  final HintFinder _hints;

  static const _dirs = [
    GridPos(r: -1, c: 0),
    GridPos(r: 1, c: 0),
    GridPos(r: 0, c: -1),
    GridPos(r: 0, c: 1),
  ];

  /// True if the level can be cleared within [moveBudget] safe well moves.
  bool isSolvable(LevelConfig config, {required int moveBudget}) {
    final start = BoardState.fromLevelConfig(config);
    if (_isWon(start)) return true;

    final visited = <String>{};
    final queue = Queue<({BoardState state, int moves})>();
    queue.add((state: start, moves: 0));
    visited.add(_key(start));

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
          if (result.won) return true;
          final k = _key(result.state);
          if (visited.add(k)) {
            queue.add((state: result.state, moves: current.moves + 1));
          }
        }
      }
    }
    return false;
  }

  /// Verifies by repeatedly applying greedy hints until win or stuck.
  bool isSolvableByHints(LevelConfig config, {int maxHints = 160}) {
    var board = BoardState.fromLevelConfig(config);
    String? prevKey;
    for (var i = 0; i < maxHints; i++) {
      if (_isWon(board)) return true;
      final hint = _hints.greedyHint(board);
      if (hint == null) return false;
      final result = _engine.tryMove(
        state: board,
        wellId: hint.wellId,
        delta: hint.delta,
      );
      if (!result.moved || result.failed) return false;
      board = result.state;
      if (result.won) return true;
      final k = _key(board);
      if (k == prevKey) return false; // no progress
      prevKey = k;
    }
    return _isWon(board);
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
