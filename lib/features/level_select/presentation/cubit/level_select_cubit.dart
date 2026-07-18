import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum LevelNodeStatus { locked, unlocked, cleared, current }

class LevelNodeVm extends Equatable {
  const LevelNodeVm({required this.id, required this.status});

  final int id;
  final LevelNodeStatus status;

  @override
  List<Object?> get props => [id, status];
}

class LevelSelectState extends Equatable {
  const LevelSelectState({required this.nodes, required this.coins});

  final List<LevelNodeVm> nodes;
  final int coins;

  @override
  List<Object?> get props => [nodes, coins];
}

class LevelSelectCubit extends Cubit<LevelSelectState> {
  LevelSelectCubit(this._progressCubit)
      : super(LevelSelectState(nodes: const [], coins: 0)) {
    refresh();
    _progressCubit.stream.listen((_) => refresh());
  }

  final ProgressCubit _progressCubit;

  void refresh() {
    final p = _progressCubit.state.progress;
    final nodes = List<LevelNodeVm>.generate(AppConstants.totalLevels, (i) {
      final id = i + 1;
      if (p.isCleared(id)) {
        return LevelNodeVm(id: id, status: LevelNodeStatus.cleared);
      }
      if (id == p.currentUnlock && p.isUnlocked(id)) {
        return LevelNodeVm(id: id, status: LevelNodeStatus.current);
      }
      if (p.isUnlocked(id)) {
        return LevelNodeVm(id: id, status: LevelNodeStatus.unlocked);
      }
      return LevelNodeVm(id: id, status: LevelNodeStatus.locked);
    });
    emit(LevelSelectState(nodes: nodes, coins: p.coins));
  }
}
