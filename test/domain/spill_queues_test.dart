import 'package:fluffy_drop/features/gameplay/domain/entities/board_queue.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/use_cases/spill_queues.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SpillQueues', () {
    test('spills front fluffy onto free edge cell', () {
      const spill = SpillQueues();
      final state = BoardState(
        levelId: 1,
        difficulty: 'easy',
        rows: 4,
        cols: 4,
        blocked: const [],
        bombs: const [],
        wells: const [
          Well(
            id: 'w1',
            color: FluffyColor.yellow,
            shape: [GridPos(r: 0, c: 0)],
            origin: GridPos(r: 2, c: 2),
            capacity: 2,
          ),
        ],
        fluffies: const [],
        queues: const [
          BoardQueue(
            id: 'qL',
            edge: QueueEdge.left,
            index: 1,
            fluffies: [
              Fluffy(id: 'f1', color: FluffyColor.yellow, queueId: 'qL'),
              Fluffy(id: 'f2', color: FluffyColor.yellow, queueId: 'qL'),
            ],
            badgeCount: 2,
          ),
        ],
        specials: const [],
      );

      final result = spill(state);
      expect(result.spilledCount, 1);
      expect(result.state.fluffies, hasLength(1));
      expect(result.state.fluffies.first.cell, const GridPos(r: 1, c: 0));
      expect(result.state.queues.first.fluffies, hasLength(1));
      expect(result.state.queues.first.badgeCount, 1);
    });

    test('does not spill onto occupied cell', () {
      const spill = SpillQueues();
      final state = BoardState(
        levelId: 1,
        difficulty: 'easy',
        rows: 4,
        cols: 4,
        blocked: const [],
        bombs: const [],
        wells: const [],
        fluffies: const [
          Fluffy(
            id: 'fx',
            color: FluffyColor.pink,
            cell: GridPos(r: 1, c: 0),
          ),
        ],
        queues: const [
          BoardQueue(
            id: 'qL',
            edge: QueueEdge.left,
            index: 1,
            fluffies: [
              Fluffy(id: 'f1', color: FluffyColor.yellow, queueId: 'qL'),
            ],
            badgeCount: 1,
          ),
        ],
        specials: const [],
      );

      final result = spill(state);
      expect(result.spilledCount, 0);
      expect(result.state.queues.first.fluffies, hasLength(1));
    });
  });
}
