import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/game_session_datasource.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/repositories/level_repository.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/hint_finder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class GameplayEvent extends Equatable {
  const GameplayEvent();

  @override
  List<Object?> get props => [];
}

class LoadLevel extends GameplayEvent {
  const LoadLevel(this.id, {this.resume = true});
  final int id;
  final bool resume;

  @override
  List<Object?> get props => [id, resume];
}

class DragWellStart extends GameplayEvent {
  const DragWellStart(this.wellId);
  final String wellId;

  @override
  List<Object?> get props => [wellId];
}

/// Finger offset in cells from where the drag started (row, col).
class DragWellUpdate extends GameplayEvent {
  const DragWellUpdate({required this.deltaRows, required this.deltaCols});
  final int deltaRows;
  final int deltaCols;

  @override
  List<Object?> get props => [deltaRows, deltaCols];
}

class DragWellEnd extends GameplayEvent {
  const DragWellEnd();
}

class UseBoosterMagnet extends GameplayEvent {
  const UseBoosterMagnet(this.wellId);
  final String wellId;

  @override
  List<Object?> get props => [wellId];
}

class UseBoosterClaw extends GameplayEvent {
  const UseBoosterClaw(this.fluffyId, this.wellId);
  final String fluffyId;
  final String wellId;

  @override
  List<Object?> get props => [fluffyId, wellId];
}

/// Applies one solver-suggested safe move.
class UseHint extends GameplayEvent {
  const UseHint();
}

class PauseGame extends GameplayEvent {
  const PauseGame();
}

class ResumeGame extends GameplayEvent {
  const ResumeGame();
}

class RestartLevel extends GameplayEvent {
  const RestartLevel();
}

class AckWinNavigation extends GameplayEvent {
  const AckWinNavigation();
}

sealed class GameplayState extends Equatable {
  const GameplayState();

  @override
  List<Object?> get props => [];
}

class GameplayInitial extends GameplayState {
  const GameplayInitial();
}

class GameplayLoading extends GameplayState {
  const GameplayLoading();
}

class GameplayPlaying extends GameplayState {
  const GameplayPlaying({
    required this.board,
    this.activeWellId,
    this.dragStartOrigin,
    this.lastAbsorbed = 0,
    this.lastCleared = false,
  });

  final BoardState board;
  final String? activeWellId;
  final GridPos? dragStartOrigin;
  final int lastAbsorbed;
  final bool lastCleared;

  @override
  List<Object?> get props =>
      [board, activeWellId, dragStartOrigin, lastAbsorbed, lastCleared];
}

class GameplayAnimating extends GameplayState {
  const GameplayAnimating({required this.board});

  final BoardState board;

  @override
  List<Object?> get props => [board];
}

class GameplayPaused extends GameplayState {
  const GameplayPaused({required this.board});

  final BoardState board;

  @override
  List<Object?> get props => [board];
}

class GameplayWon extends GameplayState {
  const GameplayWon({
    required this.levelId,
    required this.coinsEarned,
    required this.difficulty,
    required this.board,
  });

  final int levelId;
  final int coinsEarned;
  final String difficulty;
  final BoardState board;

  @override
  List<Object?> get props => [levelId, coinsEarned, difficulty, board];
}

class GameplayFailed extends GameplayState {
  const GameplayFailed({
    required this.levelId,
    required this.board,
    this.reason = 'bomb',
  });

  final int levelId;
  final BoardState board;
  final String reason;

  @override
  List<Object?> get props => [levelId, board, reason];
}

class GameplayBloc extends Bloc<GameplayEvent, GameplayState> {
  GameplayBloc({
    required LevelRepository levelRepository,
    required GameSessionDatasource session,
    BoardRulesEngine? engine,
    HintFinder? hintFinder,
  })  : _levels = levelRepository,
        _session = session,
        _engine = engine ?? const BoardRulesEngine(),
        _hints =
            hintFinder ?? HintFinder(engine: engine ?? const BoardRulesEngine()),
        super(const GameplayInitial()) {
    on<LoadLevel>(_onLoad);
    on<DragWellStart>(_onDragStart);
    on<DragWellUpdate>(_onDragUpdate);
    on<DragWellEnd>(_onDragEnd);
    on<UseBoosterMagnet>(_onMagnet);
    on<UseBoosterClaw>(_onClaw);
    on<UseHint>(_onHint);
    on<PauseGame>(_onPause);
    on<ResumeGame>(_onResume);
    on<RestartLevel>(_onRestart);
    on<AckWinNavigation>(_onAckWin);
  }

  final LevelRepository _levels;
  final GameSessionDatasource _session;
  final BoardRulesEngine _engine;
  final HintFinder _hints;
  int? _levelId;

  Future<void> _onLoad(LoadLevel event, Emitter<GameplayState> emit) async {
    emit(const GameplayLoading());
    final config = await _levels.getLevel(event.id);
    var board = BoardState.fromLevelConfig(config);
    _levelId = event.id;

    final shouldResume = event.resume &&
        _session.levelId == event.id &&
        _session.moves.isNotEmpty;

    if (shouldResume) {
      for (final step in _session.moves) {
        final result = _engine.tryMove(
          state: board,
          wellId: step['wellId'] as String,
          delta: GridPos(
            r: step['dr'] as int,
            c: step['dc'] as int,
          ),
        );
        if (!result.moved || result.failed) break;
        board = result.state;
        if (result.won) {
          await _session.clear();
          emit(
            GameplayWon(
              levelId: board.levelId,
              coinsEarned: _coinsFor(board.difficulty),
              difficulty: board.difficulty,
              board: board,
            ),
          );
          return;
        }
      }
    } else {
      await _session.startLevel(event.id);
    }

    emit(GameplayPlaying(board: board));
  }

  Future<void> _recordStep(String wellId, GridPos delta) async {
    await _session.appendMove(wellId: wellId, dr: delta.r, dc: delta.c);
  }

  Future<void> _emitTerminal({
    required Emitter<GameplayState> emit,
    required BoardState board,
    required bool won,
    required bool failed,
  }) async {
    await _session.clear();
    if (failed) {
      emit(GameplayFailed(levelId: board.levelId, board: board));
      return;
    }
    if (won) {
      emit(
        GameplayWon(
          levelId: board.levelId,
          coinsEarned: _coinsFor(board.difficulty),
          difficulty: board.difficulty,
          board: board,
        ),
      );
    }
  }

  void _onDragStart(DragWellStart event, Emitter<GameplayState> emit) {
    final current = state;
    if (current is! GameplayPlaying) return;
    final well = current.board.wellById(event.wellId);
    if (well == null) return;
    emit(
      GameplayPlaying(
        board: current.board,
        activeWellId: event.wellId,
        dragStartOrigin: well.origin,
      ),
    );
  }

  Future<void> _onDragUpdate(
    DragWellUpdate event,
    Emitter<GameplayState> emit,
  ) async {
    final current = state;
    if (current is! GameplayPlaying) return;
    final wellId = current.activeWellId;
    final start = current.dragStartOrigin;
    if (wellId == null || start == null) return;

    var board = current.board;
    final well = board.wellById(wellId);
    if (well == null) return;

    final desired = GridPos(
      r: start.r + event.deltaRows,
      c: start.c + event.deltaCols,
    );

    var absorbed = 0;
    var cleared = false;
    var won = false;
    var failed = false;

    while (true) {
      final w = board.wellById(wellId);
      if (w == null) break;
      final dr = desired.r.compareTo(w.origin.r);
      final dc = desired.c.compareTo(w.origin.c);
      if (dr == 0 && dc == 0) break;

      final step = (dr.abs() >= dc.abs() && dr != 0)
          ? GridPos(r: dr.sign, c: 0)
          : GridPos(r: 0, c: dc.sign);

      final result = _engine.tryMove(
        state: board,
        wellId: wellId,
        delta: step,
      );
      if (!result.moved) break;

      await _recordStep(wellId, step);
      board = result.state;
      absorbed += result.absorbedCount;
      cleared = cleared || result.cleared;
      won = result.won;
      failed = result.failed;
      if (won || failed) break;
    }

    if (won || failed) {
      await _emitTerminal(
        emit: emit,
        board: board,
        won: won,
        failed: failed,
      );
      return;
    }

    emit(
      GameplayPlaying(
        board: board,
        activeWellId: wellId,
        dragStartOrigin: start,
        lastAbsorbed: absorbed,
        lastCleared: cleared,
      ),
    );
  }

  void _onDragEnd(DragWellEnd event, Emitter<GameplayState> emit) {
    final current = state;
    if (current is! GameplayPlaying) return;
    emit(GameplayPlaying(board: current.board));
  }

  Future<void> _onMagnet(
    UseBoosterMagnet event,
    Emitter<GameplayState> emit,
  ) async {
    final current = state;
    if (current is! GameplayPlaying) return;
    final result =
        _engine.applyMagnet(state: current.board, wellId: event.wellId);
    if (result.won) {
      await _emitTerminal(
        emit: emit,
        board: result.state,
        won: true,
        failed: false,
      );
      return;
    }
    emit(
      GameplayPlaying(
        board: result.state,
        lastAbsorbed: result.absorbedCount,
        lastCleared: result.cleared,
      ),
    );
  }

  Future<void> _onClaw(
    UseBoosterClaw event,
    Emitter<GameplayState> emit,
  ) async {
    final current = state;
    if (current is! GameplayPlaying) return;
    final result = _engine.applyClaw(
      state: current.board,
      wellId: event.wellId,
      fluffyId: event.fluffyId,
    );
    if (result.won) {
      await _emitTerminal(
        emit: emit,
        board: result.state,
        won: true,
        failed: false,
      );
      return;
    }
    emit(
      GameplayPlaying(
        board: result.state,
        lastAbsorbed: result.absorbedCount,
        lastCleared: result.cleared,
      ),
    );
  }

  Future<void> _onHint(UseHint event, Emitter<GameplayState> emit) async {
    final current = state;
    if (current is! GameplayPlaying) return;

    final hint = _hints.findHint(current.board);
    if (hint == null) return;

    final result = _engine.tryMove(
      state: current.board,
      wellId: hint.wellId,
      delta: hint.delta,
    );
    if (!result.moved) return;

    await _recordStep(hint.wellId, hint.delta);

    if (result.failed || result.won) {
      await _emitTerminal(
        emit: emit,
        board: result.state,
        won: result.won,
        failed: result.failed,
      );
      return;
    }

    emit(
      GameplayPlaying(
        board: result.state,
        activeWellId: hint.wellId,
        lastAbsorbed: result.absorbedCount,
        lastCleared: result.cleared,
      ),
    );
  }

  void _onPause(PauseGame event, Emitter<GameplayState> emit) {
    final current = state;
    if (current is GameplayPlaying) {
      emit(GameplayPaused(board: current.board));
    }
  }

  void _onResume(ResumeGame event, Emitter<GameplayState> emit) {
    final current = state;
    if (current is GameplayPaused) {
      emit(GameplayPlaying(board: current.board));
    }
  }

  Future<void> _onRestart(
    RestartLevel event,
    Emitter<GameplayState> emit,
  ) async {
    final id = _levelId;
    if (id == null) return;
    await _session.clear();
    add(LoadLevel(id, resume: false));
  }

  void _onAckWin(AckWinNavigation event, Emitter<GameplayState> emit) {}

  int _coinsFor(String difficulty) {
    const base = 10;
    switch (difficulty) {
      case 'easy':
        return base + 5;
      case 'normal':
        return base + 10;
      case 'hard':
        return base + 20;
      case 'veryHard':
        return base + 30;
      case 'expert':
        return base + 40;
      default:
        return base;
    }
  }
}
