import '../entities/level_config.dart';
import '../repositories/level_repository.dart';

class LoadLevel {
  const LoadLevel(this._repository);

  final LevelRepository _repository;

  Future<LevelConfig> call(int id) => _repository.getLevel(id);
}
