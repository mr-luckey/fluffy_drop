import 'package:fluffy_drop/features/gameplay/data/datasources/level_local_datasource.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/repositories/level_repository.dart';

class LevelRepositoryImpl implements LevelRepository {
  LevelRepositoryImpl(this._datasource);

  final LevelLocalDatasource _datasource;

  @override
  Future<LevelConfig> getLevel(int id) => _datasource.loadLevel(id);
}
