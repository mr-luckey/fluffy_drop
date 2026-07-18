import '../entities/board_queue.dart';
import '../entities/board_state.dart';
import '../entities/fluffy.dart';
import '../entities/grid_pos.dart';

class SpillQueuesResult {
  const SpillQueuesResult({
    required this.state,
    required this.spilledCount,
  });

  final BoardState state;
  final int spilledCount;
}

/// Edge queues spill one fluffy onto a free entry cell (engaging drip feed).
class SpillQueues {
  const SpillQueues();

  SpillQueuesResult call(BoardState state) {
    var boardFluffies = List<Fluffy>.from(state.fluffies);
    final updatedQueues = <BoardQueue>[];
    var spilled = 0;

    for (final queue in state.queues) {
      if (queue.fluffies.isEmpty) {
        updatedQueues.add(queue);
        continue;
      }

      final entry = entryCell(state: state, queue: queue);
      if (entry == null ||
          !_isCellFree(
            state: state,
            fluffies: boardFluffies,
            cell: entry,
          )) {
        updatedQueues.add(queue);
        continue;
      }

      final front = queue.fluffies.first;
      final rest = queue.fluffies.sublist(1);
      boardFluffies = [
        ...boardFluffies,
        Fluffy(id: front.id, color: front.color, cell: entry),
      ];
      updatedQueues.add(
        queue.copyWith(fluffies: rest, badgeCount: rest.length),
      );
      spilled++;
    }

    return SpillQueuesResult(
      state: state.copyWith(fluffies: boardFluffies, queues: updatedQueues),
      spilledCount: spilled,
    );
  }

  static GridPos? entryCell({
    required BoardState state,
    required BoardQueue queue,
  }) {
    final index = queue.index;
    switch (queue.edge) {
      case QueueEdge.top:
        if (index < 0 || index >= state.cols) return null;
        return GridPos(r: 0, c: index);
      case QueueEdge.bottom:
        if (index < 0 || index >= state.cols) return null;
        return GridPos(r: state.rows - 1, c: index);
      case QueueEdge.left:
        if (index < 0 || index >= state.rows) return null;
        return GridPos(r: index, c: 0);
      case QueueEdge.right:
        if (index < 0 || index >= state.rows) return null;
        return GridPos(r: index, c: state.cols - 1);
    }
  }

  bool _isCellFree({
    required BoardState state,
    required List<Fluffy> fluffies,
    required GridPos cell,
  }) {
    if (state.blocked.any((b) => b == cell)) return false;
    if (state.bombs.any((b) => b == cell)) return false;
    if (fluffies.any((f) => f.cell == cell)) return false;
    for (final well in state.wells) {
      if (well.cells.any((c) => c == cell)) return false;
    }
    return true;
  }
}
