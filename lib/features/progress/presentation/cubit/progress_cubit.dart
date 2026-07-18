import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/features/progress/domain/entities/player_progress.dart';
import 'package:fluffy_drop/features/progress/domain/repositories/progress_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProgressState extends Equatable {
  const ProgressState({required this.progress});

  final PlayerProgress progress;

  @override
  List<Object?> get props => [progress];
}

class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit(this._repository)
      : super(ProgressState(progress: PlayerProgress.initial()));

  final ProgressRepository _repository;

  Future<void> load() async {
    final progress = await _repository.load();
    emit(ProgressState(progress: progress));
  }

  Future<void> clearLevel(int levelId, {required String difficulty}) async {
    var p = state.progress;
    final cleared = {...p.clearedIds, levelId};
    final nextUnlock =
        levelId + 1 > p.currentUnlock ? levelId + 1 : p.currentUnlock;
    final coins = p.coins + AppConstants.baseWinCoins + _bandBonus(difficulty);

    var magnetUnlocked = p.magnetUnlocked;
    var clawUnlocked = p.clawUnlocked;
    var magnetCount = p.magnetCount;
    var clawCount = p.clawCount;

    if (!magnetUnlocked && cleared.contains(AppConstants.magnetUnlockLevel)) {
      magnetUnlocked = true;
      magnetCount += AppConstants.boosterGrantOnUnlock;
    }
    if (!clawUnlocked && cleared.contains(AppConstants.clawUnlockLevel)) {
      clawUnlocked = true;
      clawCount += AppConstants.boosterGrantOnUnlock;
    }

    p = p.copyWith(
      clearedIds: cleared,
      currentUnlock: nextUnlock.clamp(1, AppConstants.totalLevels),
      coins: coins,
      magnetUnlocked: magnetUnlocked,
      clawUnlocked: clawUnlocked,
      magnetCount: magnetCount,
      clawCount: clawCount,
    );
    await _repository.save(p);
    emit(ProgressState(progress: p));
  }

  Future<void> addCoins(int amount) async {
    final p = state.progress.copyWith(coins: state.progress.coins + amount);
    await _repository.save(p);
    emit(ProgressState(progress: p));
  }

  Future<bool> spendCoins(int amount) async {
    if (state.progress.coins < amount) return false;
    final p = state.progress.copyWith(coins: state.progress.coins - amount);
    await _repository.save(p);
    emit(ProgressState(progress: p));
    return true;
  }

  Future<void> addBoosters({int magnet = 0, int claw = 0}) async {
    final p = state.progress.copyWith(
      magnetCount: state.progress.magnetCount + magnet,
      clawCount: state.progress.clawCount + claw,
    );
    await _repository.save(p);
    emit(ProgressState(progress: p));
  }

  Future<bool> consumeMagnet() async {
    if (!state.progress.magnetUnlocked || state.progress.magnetCount <= 0) {
      return false;
    }
    final p =
        state.progress.copyWith(magnetCount: state.progress.magnetCount - 1);
    await _repository.save(p);
    emit(ProgressState(progress: p));
    return true;
  }

  Future<bool> consumeClaw() async {
    if (!state.progress.clawUnlocked || state.progress.clawCount <= 0) {
      return false;
    }
    final p = state.progress.copyWith(clawCount: state.progress.clawCount - 1);
    await _repository.save(p);
    emit(ProgressState(progress: p));
    return true;
  }

  Future<void> setAdsRemoved() async {
    final p = state.progress.copyWith(adsRemoved: true);
    await _repository.save(p);
    emit(ProgressState(progress: p));
  }

  Future<void> addSpinTickets(int n) async {
    final p =
        state.progress.copyWith(spinTickets: state.progress.spinTickets + n);
    await _repository.save(p);
    emit(ProgressState(progress: p));
  }

  Future<bool> consumeSpinTicket() async {
    if (state.progress.spinTickets <= 0) return false;
    final p =
        state.progress.copyWith(spinTickets: state.progress.spinTickets - 1);
    await _repository.save(p);
    emit(ProgressState(progress: p));
    return true;
  }

  Future<void> reset() async {
    await _repository.reset();
    emit(ProgressState(progress: PlayerProgress.initial()));
  }

  int _bandBonus(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 5;
      case 'normal':
        return 10;
      case 'hard':
        return 20;
      case 'veryHard':
        return 30;
      case 'expert':
        return 40;
      default:
        return 0;
    }
  }
}
