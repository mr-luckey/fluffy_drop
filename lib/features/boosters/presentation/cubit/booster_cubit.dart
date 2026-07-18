import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BoosterState extends Equatable {
  const BoosterState({
    required this.magnetCount,
    required this.clawCount,
    required this.magnetUnlocked,
    required this.clawUnlocked,
  });

  final int magnetCount;
  final int clawCount;
  final bool magnetUnlocked;
  final bool clawUnlocked;

  @override
  List<Object?> get props =>
      [magnetCount, clawCount, magnetUnlocked, clawUnlocked];
}

class BoosterCubit extends Cubit<BoosterState> {
  BoosterCubit(this._progressCubit)
      : super(
          BoosterState(
            magnetCount: _progressCubit.state.progress.magnetCount,
            clawCount: _progressCubit.state.progress.clawCount,
            magnetUnlocked: _progressCubit.state.progress.magnetUnlocked,
            clawUnlocked: _progressCubit.state.progress.clawUnlocked,
          ),
        ) {
    _progressCubit.stream.listen((s) {
      emit(
        BoosterState(
          magnetCount: s.progress.magnetCount,
          clawCount: s.progress.clawCount,
          magnetUnlocked: s.progress.magnetUnlocked,
          clawUnlocked: s.progress.clawUnlocked,
        ),
      );
    });
  }

  final ProgressCubit _progressCubit;
}
