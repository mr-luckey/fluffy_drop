import 'package:fluffy_drop/features/progress/domain/entities/player_progress.dart';

abstract class ProgressRepository {
  Future<PlayerProgress> load();
  Future<void> save(PlayerProgress progress);
  Future<void> reset();
}
