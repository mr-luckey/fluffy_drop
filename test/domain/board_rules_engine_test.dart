import 'package:flutter_test/flutter_test.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_queue.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';

BoardState buildTestState({
  int rows = 5,
  int cols = 5,
  List<Well> wells = const [],
  List<Fluffy> fluffies = const [],
  List<BoardQueue> queues = const [],
  List<GridPos> blocked = const [],
  List<GridPos> bombs = const [],
}) {
  return BoardState.fromLevelConfig(
    LevelConfig(
      id: 1,
      difficulty: 'tutorial',
      rows: rows,
      cols: cols,
      blocked: blocked,
      bombs: bombs,
      wells: wells,
      fluffies: fluffies,
      queues: queues,
      specials: const [],
    ),
  );
}

Well singleCellWell({
  required String id,
  required FluffyColor color,
  required int r,
  required int c,
  int capacity = 1,
  int filled = 0,
}) {
  return Well(
    id: id,
    color: color,
    shape: const [GridPos(r: 0, c: 0)],
    origin: GridPos(r: r, c: c),
    capacity: capacity,
    filled: filled,
  );
}

Fluffy boardFluffy({
  required String id,
  required FluffyColor color,
  required int r,
  required int c,
}) {
  return Fluffy(
    id: id,
    color: color,
    cell: GridPos(r: r, c: c),
  );
}

Fluffy queueFluffy({
  required String id,
  required FluffyColor color,
  required String queueId,
}) {
  return Fluffy(
    id: id,
    color: color,
    queueId: queueId,
  );
}

BoardQueue buildQueue({
  required String id,
  required List<Fluffy> fluffies,
  QueueEdge edge = QueueEdge.left,
  int index = 0,
  int badgeCount = 0,
}) {
  return BoardQueue(
    id: id,
    edge: edge,
    index: index,
    fluffies: fluffies,
    badgeCount: badgeCount,
  );
}

void main() {
  group('BoardRulesEngine', () {
    const engine = BoardRulesEngine();

    test('tryMove absorbs matching fluffies and clears full wells', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.pink,
            r: 1,
            c: 1,
            capacity: 1,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.pink, r: 2, c: 1),
        ],
      );

      final result = engine.tryMove(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 1, c: 0),
      );

      expect(result.moved, isTrue);
      expect(result.absorbedCount, 1);
      expect(result.cleared, isTrue);
      expect(result.state.wells, isEmpty);
      expect(result.state.fluffies, isEmpty);
      expect(result.won, isTrue);
    });

    test('tryMove is blocked by mismatched color fluffies', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.pink,
            r: 1,
            c: 1,
            capacity: 1,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.blue, r: 2, c: 1),
        ],
      );

      final result = engine.tryMove(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 1, c: 0),
      );

      expect(result.moved, isFalse);
      expect(result.absorbedCount, 0);
      expect(result.state.wells.single.origin, const GridPos(r: 1, c: 1));
      expect(result.state.fluffies, hasLength(1));
    });

    test('tryMove onto bomb fails the level', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.yellow,
            r: 1,
            c: 1,
            capacity: 1,
          ),
        ],
        bombs: const [GridPos(r: 1, c: 2)],
      );

      final result = engine.tryMove(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 1),
      );

      expect(result.moved, isTrue);
      expect(result.failed, isTrue);
      expect(result.won, isFalse);
    });

    test('applyMagnet pulls board and queue fluffies up to capacity', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.yellow,
            r: 0,
            c: 0,
            capacity: 3,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.yellow, r: 2, c: 2),
          boardFluffy(id: 'f2', color: FluffyColor.yellow, r: 3, c: 3),
          boardFluffy(id: 'f3', color: FluffyColor.blue, r: 4, c: 4),
        ],
        queues: [
          buildQueue(
            id: 'q1',
            fluffies: [
              queueFluffy(
                id: 'f4',
                color: FluffyColor.yellow,
                queueId: 'q1',
              ),
              queueFluffy(
                id: 'f5',
                color: FluffyColor.yellow,
                queueId: 'q1',
              ),
            ],
          ),
        ],
      );

      final result = engine.applyMagnet(state: state, wellId: 'w1');

      expect(result.absorbedCount, 3);
      expect(result.cleared, isTrue);
      expect(result.state.wells, isEmpty);
      // Remaining yellow in queue spills onto board after well clears (chain).
      expect(result.state.fluffies.length, greaterThanOrEqualTo(1));
      expect(
        result.state.fluffies.any((f) => f.color == FluffyColor.blue),
        isTrue,
      );
      expect(result.won, isFalse);
    });

    test('applyClaw moves one matching fluffy from queue into well', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.green,
            r: 1,
            c: 1,
            capacity: 2,
          ),
        ],
        queues: [
          buildQueue(
            id: 'q1',
            fluffies: [
              queueFluffy(
                id: 'f1',
                color: FluffyColor.green,
                queueId: 'q1',
              ),
              queueFluffy(
                id: 'f2',
                color: FluffyColor.red,
                queueId: 'q1',
              ),
            ],
          ),
        ],
      );

      final result = engine.applyClaw(
        state: state,
        wellId: 'w1',
        fluffyId: 'f1',
      );

      expect(result.absorbedCount, 1);
      expect(result.cleared, isFalse);
      expect(result.state.wells.single.filled, 1);
      // Remaining queue fluffy can spill onto a free edge cell (chain feed).
      final remainingInQueue = result.state.queues.single.fluffies;
      final spilledRed = result.state.fluffies
          .where((f) => f.id == 'f2' && f.cell != null)
          .toList();
      expect(remainingInQueue.length + spilledRed.length, 1);
      expect(result.won, isFalse);
    });

    test('applyClaw clears well when capacity reached', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.orange,
            r: 0,
            c: 0,
            capacity: 1,
            filled: 0,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.orange, r: 2, c: 2),
        ],
      );

      final result = engine.applyClaw(
        state: state,
        wellId: 'w1',
        fluffyId: 'f1',
      );

      expect(result.absorbedCount, 1);
      expect(result.cleared, isTrue);
      expect(result.state.wells, isEmpty);
      expect(result.state.fluffies, isEmpty);
      expect(result.won, isTrue);
    });

    test('applyClaw rejects color mismatch', () {
      final state = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.purple,
            r: 0,
            c: 0,
            capacity: 2,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.cyan, r: 1, c: 1),
        ],
      );

      final result = engine.applyClaw(
        state: state,
        wellId: 'w1',
        fluffyId: 'f1',
      );

      expect(result.absorbedCount, 0);
      expect(result.cleared, isFalse);
      expect(result.state.wells.single.filled, 0);
      expect(result.state.fluffies, hasLength(1));
    });

    test('win requires board and queues to be empty', () {
      final clearedBoard = buildTestState(
        wells: [
          singleCellWell(
            id: 'w1',
            color: FluffyColor.white,
            r: 0,
            c: 0,
            capacity: 1,
          ),
        ],
        queues: [
          buildQueue(
            id: 'q1',
            fluffies: [
              queueFluffy(
                id: 'f1',
                color: FluffyColor.white,
                queueId: 'q1',
              ),
            ],
          ),
        ],
      );

      expect(engine.tryMove(
        state: clearedBoard,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 0),
      ).won, isFalse);

      final clawResult = engine.applyClaw(
        state: clearedBoard,
        wellId: 'w1',
        fluffyId: 'f1',
      );

      expect(clawResult.won, isTrue);
      expect(clawResult.cleared, isTrue);
    });

    test('color accounting stays balanced through move and absorb', () {
      final state = buildTestState(
        wells: [
          Well(
            id: 'w1',
            color: FluffyColor.pink,
            shape: const [
              GridPos(r: 0, c: 0),
              GridPos(r: 0, c: 1),
            ],
            origin: const GridPos(r: 1, c: 1),
            capacity: 2,
          ),
        ],
        fluffies: [
          boardFluffy(id: 'f1', color: FluffyColor.pink, r: 2, c: 1),
          boardFluffy(id: 'f2', color: FluffyColor.pink, r: 2, c: 2),
          boardFluffy(id: 'f3', color: FluffyColor.blue, r: 4, c: 4),
        ],
      );

      final pinkOnBoardBefore = state.fluffies
          .where((fluffy) => fluffy.color == FluffyColor.pink)
          .length;
      final pinkCapacity = state.wells
          .where((well) => well.color == FluffyColor.pink)
          .fold<int>(0, (sum, well) => sum + well.remainingCapacity);

      expect(pinkOnBoardBefore, 2);
      expect(pinkCapacity, 2);

      final result = engine.tryMove(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 1, c: 0),
      );

      final pinkOnBoardAfter = result.state.fluffies
          .where((fluffy) => fluffy.color == FluffyColor.pink)
          .length;
      final pinkInWellsAfter = result.state.wells
          .where((well) => well.color == FluffyColor.pink)
          .fold<int>(0, (sum, well) => sum + well.filled);

      expect(result.absorbedCount, 2);
      expect(pinkOnBoardAfter, 0);
      expect(pinkInWellsAfter, 0);
      expect(result.cleared, isTrue);
      expect(
        result.state.fluffies.where((fluffy) => fluffy.color == FluffyColor.blue),
        hasLength(1),
      );
    });
  });
}
