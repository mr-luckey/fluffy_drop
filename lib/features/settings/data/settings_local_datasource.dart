import 'package:hive_ce/hive.dart';

class SettingsLocalDatasource {
  static const boxName = 'settings';

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox(boxName);
    }
  }

  Box get _box => Hive.box(boxName);

  bool get musicEnabled => _box.get('music', defaultValue: true) as bool;
  bool get sfxEnabled => _box.get('sfx', defaultValue: true) as bool;
  bool get hapticsEnabled => _box.get('haptics', defaultValue: true) as bool;

  Future<void> setMusic(bool value) => _box.put('music', value);
  Future<void> setSfx(bool value) => _box.put('sfx', value);
  Future<void> setHaptics(bool value) => _box.put('haptics', value);
}
