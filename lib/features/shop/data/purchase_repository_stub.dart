import 'package:fluffy_drop/features/shop/domain/repositories/purchase_repository.dart';

class PurchaseRepositoryStub implements PurchaseRepository {
  @override
  Future<bool> purchaseCoins(int amount) async => true;

  @override
  Future<bool> purchaseBoosterPack() async => true;

  @override
  Future<bool> purchaseRemoveAds() async => true;
}
