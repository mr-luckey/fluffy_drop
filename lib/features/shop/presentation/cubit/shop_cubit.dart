import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/features/shop/domain/repositories/purchase_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShopState extends Equatable {
  const ShopState({this.message});

  final String? message;

  @override
  List<Object?> get props => [message];
}

class ShopCubit extends Cubit<ShopState> {
  ShopCubit(this._purchases, this._progress)
      : super(const ShopState());

  final PurchaseRepository _purchases;
  final ProgressCubit _progress;

  Future<void> buyCoins(int amount) async {
    final ok = await _purchases.purchaseCoins(amount);
    if (ok) {
      await _progress.addCoins(amount);
      emit(ShopState(message: 'Got $amount coins'));
    }
  }

  Future<void> buyBoosterPack() async {
    final ok = await _purchases.purchaseBoosterPack();
    if (ok) {
      await _progress.addBoosters(magnet: 3, claw: 3);
      emit(const ShopState(message: 'Boosters +3'));
    }
  }

  Future<void> buyRemoveAds() async {
    final ok = await _purchases.purchaseRemoveAds();
    if (ok) {
      await _progress.setAdsRemoved();
      emit(const ShopState(message: 'Ads removed'));
    }
  }
}
