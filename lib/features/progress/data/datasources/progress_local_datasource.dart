import 'package:hive_ce/hive.dart';
import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/features/progress/domain/entities/player_progress.dart';

class ProgressLocalDatasource {
  static const boxName = 'player_progress';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Box get _box => Hive.box(boxName);

  PlayerProgress load() {
    final box = _box;
    if (!box.containsKey('coins')) {
      return PlayerProgress.initial();
    }
    final cleared = (box.get('clearedIds') as List<dynamic>? ?? [])
        .map((e) => e as int)
        .toSet();
    return PlayerProgress(
      currentUnlock: box.get('currentUnlock', defaultValue: 1) as int,
      clearedIds: cleared,
      coins: box.get('coins', defaultValue: AppConstants.startingCoins) as int,
      magnetCount: box.get('magnetCount', defaultValue: 0) as int,
      clawCount: box.get('clawCount', defaultValue: 0) as int,
      magnetUnlocked: box.get('magnetUnlocked', defaultValue: false) as bool,
      clawUnlocked: box.get('clawUnlocked', defaultValue: false) as bool,
      spinTickets: box.get('spinTickets', defaultValue: 0) as int,
      adsRemoved: box.get('adsRemoved', defaultValue: false) as bool,
    );
  }

  Future<void> save(PlayerProgress progress) async {
    final box = _box;
    await box.put('currentUnlock', progress.currentUnlock);
    await box.put('clearedIds', progress.clearedIds.toList());
    await box.put('coins', progress.coins);
    await box.put('magnetCount', progress.magnetCount);
    await box.put('clawCount', progress.clawCount);
    await box.put('magnetUnlocked', progress.magnetUnlocked);
    await box.put('clawUnlocked', progress.clawUnlocked);
    await box.put('spinTickets', progress.spinTickets);
    await box.put('adsRemoved', progress.adsRemoved);
  }

  Future<void> reset() async {
    await _box.clear();
    await save(PlayerProgress.initial());
  }
}
