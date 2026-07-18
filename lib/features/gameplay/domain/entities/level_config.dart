import 'package:equatable/equatable.dart';

import 'board_queue.dart';
import 'fluffy.dart';
import 'grid_pos.dart';
import 'special_tile.dart';
import 'well.dart';

class LevelConfig extends Equatable {
  const LevelConfig({
    required this.id,
    required this.difficulty,
    required this.rows,
    required this.cols,
    required this.blocked,
    this.bombs = const [],
    required this.wells,
    required this.fluffies,
    required this.queues,
    required this.specials,
  });

  final int id;
  final String difficulty;
  final int rows;
  final int cols;
  /// Rock / wall cells — wells cannot enter these.
  final List<GridPos> blocked;
  /// Bomb cells — covering one with a well fails the level.
  final List<GridPos> bombs;
  final List<Well> wells;
  final List<Fluffy> fluffies;
  final List<BoardQueue> queues;
  final List<SpecialTile> specials;

  @override
  List<Object?> get props => [
        id,
        difficulty,
        rows,
        cols,
        blocked,
        bombs,
        wells,
        fluffies,
        queues,
        specials,
      ];
}
