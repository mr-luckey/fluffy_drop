import 'package:flutter_test/flutter_test.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/use_cases/absorb_fluffies.dart';
import 'package:fluffy_drop/features/gameplay/domain/use_cases/clear_well_if_full.dart';
import 'package:fluffy_drop/features/gameplay/domain/use_cases/try_move_well.dart';

BoardState buildState({
  required List<Well> wells,
  List<Fluffy> fluffies = const [],
  List<GridPos> blocked = const [],
  List<GridPos> bombs = const [],
  int rows = 5,
  int cols = 5,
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
      queues: const [],
      specials: const [],
    ),
  );
}

Well wellAt({
  required String id,
  required FluffyColor color,
  required int r,
  required int c,
  int capacity = 1,
  int filled = 0,
  List<GridPos> shape = const [GridPos(r: 0, c: 0)],
}) {
  return Well(
    id: id,
    color: color,
    shape: shape,
    origin: GridPos(r: r, c: c),
    capacity: capacity,
    filled: filled,
  );
}

void main() {
  group('TryMoveWell', () {
    const tryMoveWell = TryMoveWell();

    test('allows valid in-bounds move', () {
      final state = buildState(
        wells: [wellAt(id: 'w1', color: FluffyColor.pink, r: 1, c: 1)],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 1),
      );

      expect(next.wells.single.origin, const GridPos(r: 1, c: 2));
    });

    test('rejects move out of bounds', () {
      final state = buildState(
        wells: [wellAt(id: 'w1', color: FluffyColor.pink, r: 0, c: 0)],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: -1, c: 0),
      );

      expect(next, same(state));
    });

    test('rejects move onto blocked cell', () {
      final state = buildState(
        wells: [wellAt(id: 'w1', color: FluffyColor.pink, r: 1, c: 1)],
        blocked: const [GridPos(r: 1, c: 2)],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 1),
      );

      expect(next, same(state));
    });

    test('rejects move that overlaps another well', () {
      final state = buildState(
        wells: [
          wellAt(id: 'w1', color: FluffyColor.pink, r: 1, c: 1),
          wellAt(id: 'w2', color: FluffyColor.blue, r: 1, c: 2),
        ],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 1),
      );

      expect(next, same(state));
    });

    test('rejects zero delta', () {
      final state = buildState(
        wells: [wellAt(id: 'w1', color: FluffyColor.pink, r: 1, c: 1)],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 0),
      );

      expect(next, same(state));
    });

    test('polyomino collision uses all occupied cells', () {
      final state = buildState(
        wells: [
          Well(
            id: 'w1',
            color: FluffyColor.green,
            shape: const [
              GridPos(r: 0, c: 0),
              GridPos(r: 0, c: 1),
            ],
            origin: const GridPos(r: 1, c: 1),
            capacity: 2,
          ),
          wellAt(id: 'w2', color: FluffyColor.red, r: 1, c: 3),
        ],
      );

      final next = tryMoveWell(
        state: state,
        wellId: 'w1',
        delta: const GridPos(r: 0, c: 1),
      );

      expect(next, same(state));
    });
  });

  group('AbsorbFluffies', () {
    const absorbFluffies = AbsorbFluffies();

    test('absorbs only same-color fluffies under well cells', () {
      final well = wellAt(
        id: 'w1',
        color: FluffyColor.yellow,
        r: 2,
        c: 2,
        capacity: 3,
      );
      final state = buildState(
        wells: [well],
        fluffies: [
          Fluffy(
            id: 'f1',
            color: FluffyColor.yellow,
            cell: const GridPos(r: 2, c: 2),
          ),
          Fluffy(
            id: 'f2',
            color: FluffyColor.yellow,
            cell: const GridPos(r: 3, c: 2),
          ),
          Fluffy(
            id: 'f3',
            color: FluffyColor.blue,
            cell: const GridPos(r: 2, c: 2),
          ),
        ],
      );

      final result = absorbFluffies(state: state, well: well);

      expect(result.absorbedCount, 1);
      expect(result.state.fluffies.map((f) => f.id), ['f2', 'f3']);
      expect(result.state.wells.single.filled, 1);
    });
  });

  group('ClearWellIfFull', () {
    const clearWellIfFull = ClearWellIfFull();

    test('removes well when filled reaches capacity', () {
      final well = wellAt(
        id: 'w1',
        color: FluffyColor.cyan,
        r: 0,
        c: 0,
        capacity: 2,
        filled: 2,
      );
      final state = buildState(wells: [well]);

      final result = clearWellIfFull(state: state, well: well);

      expect(result.cleared, isTrue);
      expect(result.state.wells, isEmpty);
    });

    test('keeps well when not full', () {
      final well = wellAt(
        id: 'w1',
        color: FluffyColor.cyan,
        r: 0,
        c: 0,
        capacity: 2,
        filled: 1,
      );
      final state = buildState(wells: [well]);

      final result = clearWellIfFull(state: state, well: well);

      expect(result.cleared, isFalse);
      expect(result.state.wells, hasLength(1));
    });
  });
}
