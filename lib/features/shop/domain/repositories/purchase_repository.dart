abstract class PurchaseRepository {
  Future<bool> purchaseCoins(int amount);
  Future<bool> purchaseBoosterPack();
  Future<bool> purchaseRemoveAds();
}
