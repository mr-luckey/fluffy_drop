import 'package:equatable/equatable.dart';

import 'board_queue.dart';
import 'fluffy.dart';
import 'grid_pos.dart';
import 'level_config.dart';
import 'special_tile.dart';
import 'well.dart';

class BoardState extends Equatable {
  const BoardState({
    required this.levelId,
    required this.difficulty,
    required this.rows,
    required this.cols,
    required this.blocked,
    required this.bombs,
    required this.wells,
    required this.fluffies,
    required this.queues,
    required this.specials,
  });

  final int levelId;
  final String difficulty;
  final int rows;
  final int cols;
  final List<GridPos> blocked;
  final List<GridPos> bombs;
  final List<Well> wells;
  final List<Fluffy> fluffies;
  final List<BoardQueue> queues;
  final List<SpecialTile> specials;

  factory BoardState.fromLevelConfig(LevelConfig config) {
    return BoardState(
      levelId: config.id,
      difficulty: config.difficulty,
      rows: config.rows,
      cols: config.cols,
      blocked: List<GridPos>.from(config.blocked),
      bombs: List<GridPos>.from(config.bombs),
      wells: List<Well>.from(config.wells),
      fluffies: List<Fluffy>.from(config.fluffies),
      queues: config.queues
          .map(
            (queue) => queue.copyWith(
              fluffies: List<Fluffy>.from(queue.fluffies),
            ),
          )
          .toList(),
      specials: List<SpecialTile>.from(config.specials),
    );
  }

  Well? wellById(String id) {
    for (final well in wells) {
      if (well.id == id) {
        return well;
      }
    }
    return null;
  }

  Fluffy? fluffyById(String id) {
    for (final fluffy in fluffies) {
      if (fluffy.id == id) {
        return fluffy;
      }
    }
    for (final queue in queues) {
      for (final fluffy in queue.fluffies) {
        if (fluffy.id == id) {
          return fluffy;
        }
      }
    }
    return null;
  }

  bool isBomb(GridPos cell) => bombs.any((b) => b == cell);

  bool isRock(GridPos cell) => blocked.any((b) => b == cell);

  BoardState copyWith({
    int? levelId,
    String? difficulty,
    int? rows,
    int? cols,
    List<GridPos>? blocked,
    List<GridPos>? bombs,
    List<Well>? wells,
    List<Fluffy>? fluffies,
    List<BoardQueue>? queues,
    List<SpecialTile>? specials,
  }) {
    return BoardState(
      levelId: levelId ?? this.levelId,
      difficulty: difficulty ?? this.difficulty,
      rows: rows ?? this.rows,
      cols: cols ?? this.cols,
      blocked: blocked ?? this.blocked,
      bombs: bombs ?? this.bombs,
      wells: wells ?? this.wells,
      fluffies: fluffies ?? this.fluffies,
      queues: queues ?? this.queues,
      specials: specials ?? this.specials,
    );
  }

  @override
  List<Object?> get props => [
        levelId,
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
