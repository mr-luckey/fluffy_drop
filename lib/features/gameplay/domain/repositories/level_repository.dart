import '../entities/level_config.dart';

abstract class LevelRepository {
  Future<LevelConfig> getLevel(int id);
}
