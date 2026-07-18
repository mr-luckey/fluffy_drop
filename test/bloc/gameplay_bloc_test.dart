import 'package:bloc_test/bloc_test.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/game_session_datasource.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_queue.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/domain/repositories/level_repository.dart';
import 'package:fluffy_drop/features/gameplay/presentation/bloc/gameplay_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeLevels implements LevelRepository {
  @override
  Future<LevelConfig> getLevel(int id) async {
    return const LevelConfig(
      id: 1,
      difficulty: 'tutorial',
      rows: 4,
      cols: 4,
      blocked: [],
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
          cell: GridPos(r: 1, c: 2),
        ),
      ],
      queues: <BoardQueue>[],
      specials: [],
    );
  }
}

void main() {
  group('GameplayBloc', () {
    blocTest<GameplayBloc, GameplayState>(
      'load → drag → win',
      build: () => GameplayBloc(
        levelRepository: _FakeLevels(),
        session: GameSessionDatasource.memory(),
      ),
      act: (bloc) async {
        bloc.add(const LoadLevel(1));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const DragWellStart('w1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const DragWellUpdate(deltaRows: 0, deltaCols: 2));
      },
      wait: const Duration(milliseconds: 20),
      expect: () => [
        isA<GameplayLoading>(),
        isA<GameplayPlaying>(),
        isA<GameplayPlaying>(),
        isA<GameplayWon>(),
      ],
    );
  });
}
