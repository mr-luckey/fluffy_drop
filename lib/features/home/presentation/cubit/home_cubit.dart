import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/game_session_datasource.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeState extends Equatable {
  const HomeState({
    required this.coins,
    required this.lastUnlockedLevel,
    required this.resumeLevelId,
    required this.hasSavedMoves,
  });

  final int coins;
  final int lastUnlockedLevel;
  /// Level to open on PLAY (saved session or unlock).
  final int resumeLevelId;
  final bool hasSavedMoves;

  @override
  List<Object?> get props =>
      [coins, lastUnlockedLevel, resumeLevelId, hasSavedMoves];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._progressCubit, this._session)
      : super(_derive(_progressCubit, _session)) {
    _progressCubit.stream.listen((_) => refresh());
  }

  final ProgressCubit _progressCubit;
  final GameSessionDatasource _session;

  static HomeState _derive(
    ProgressCubit progress,
    GameSessionDatasource session,
  ) {
    final p = progress.state.progress;
    final savedId = session.levelId;
    final hasMoves = session.hasSession && session.moves.isNotEmpty;
    return HomeState(
      coins: p.coins,
      lastUnlockedLevel: p.currentUnlock,
      resumeLevelId: savedId ?? p.currentUnlock,
      hasSavedMoves: hasMoves,
    );
  }

  void refresh() => emit(_derive(_progressCubit, _session));
}
