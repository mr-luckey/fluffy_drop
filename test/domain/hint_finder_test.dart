import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/hint_finder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hint returns a move that progresses toward win on L1 layout', () {
    final board = BoardState.fromLevelConfig(
      const LevelConfig(
        id: 1,
        difficulty: 'tutorial',
        rows: 4,
        cols: 4,
        blocked: [],
        bombs: [],
        wells: [
          Well(
            id: 'w1',
            color: FluffyColor.yellow,
            shape: [GridPos(r: 0, c: 0)],
            origin: GridPos(r: 1, c: 0),
            capacity: 1,
          ),
        ],
        fluffies: [
          Fluffy(
            id: 'f1',
            color: FluffyColor.yellow,
            cell: GridPos(r: 1, c: 3),
          ),
        ],
        queues: [],
        specials: [],
      ),
    );

    final hint = HintFinder().findHint(board);
    expect(hint, isNotNull);
    expect(hint!.wellId, 'w1');
    expect(hint.delta, const GridPos(r: 0, c: 1));
  });
}
