import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SpinReward { magnet, claw, coins, x2, hat, minutes15 }

class SpinState extends Equatable {
  const SpinState({this.spinning = false, this.lastReward});

  final bool spinning;
  final SpinReward? lastReward;

  @override
  List<Object?> get props => [spinning, lastReward];
}

class SpinCubit extends Cubit<SpinState> {
  SpinCubit(this._progress) : super(const SpinState());

  final ProgressCubit _progress;
  final _rng = Random();

  static const rewards = SpinReward.values;

  Future<void> spin() async {
    if (state.spinning) return;
    final usedTicket = await _progress.consumeSpinTicket();
    if (!usedTicket) {
      final paid =
          await _progress.spendCoins(AppConstants.spinCostCoins);
      if (!paid) {
        emit(const SpinState());
        return;
      }
    }
    emit(const SpinState(spinning: true));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final reward = rewards[_rng.nextInt(rewards.length)];
    switch (reward) {
      case SpinReward.magnet:
        await _progress.addBoosters(magnet: 1);
      case SpinReward.claw:
        await _progress.addBoosters(claw: 1);
      case SpinReward.coins:
        await _progress.addCoins(100);
      case SpinReward.x2:
        await _progress.addCoins(50);
      case SpinReward.hat:
        await _progress.addSpinTickets(1);
      case SpinReward.minutes15:
        break;
    }
    emit(SpinState(lastReward: reward));
  }
}
