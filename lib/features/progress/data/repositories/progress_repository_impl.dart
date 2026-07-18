import 'package:fluffy_drop/features/progress/data/datasources/progress_local_datasource.dart';
import 'package:fluffy_drop/features/progress/domain/entities/player_progress.dart';
import 'package:fluffy_drop/features/progress/domain/repositories/progress_repository.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  ProgressRepositoryImpl(this._datasource);

  final ProgressLocalDatasource _datasource;

  @override
  Future<PlayerProgress> load() async => _datasource.load();

  @override
  Future<void> save(PlayerProgress progress) => _datasource.save(progress);

  @override
  Future<void> reset() => _datasource.reset();
}
