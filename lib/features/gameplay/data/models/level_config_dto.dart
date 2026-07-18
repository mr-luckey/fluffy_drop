import 'package:fluffy_drop/features/gameplay/domain/entities/board_queue.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/special_tile.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';

class LevelConfigDto {
  const LevelConfigDto(this.raw);

  final Map<String, dynamic> raw;

  factory LevelConfigDto.fromJson(Map<String, dynamic> json) =>
      LevelConfigDto(json);

  LevelConfig toEntity() {
    final byId = <String, Map<String, dynamic>>{};
    for (final f in (raw['fluffies'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()) {
      byId[f['id'] as String] = f;
    }

    final queueFluffyIds = <String>{};
    final queues = <BoardQueue>[];
    for (final q in (raw['queues'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()) {
      final ids = (q['fluffyIds'] as List<dynamic>? ?? []).cast<String>();
      queueFluffyIds.addAll(ids);
      final queueFluffies = <Fluffy>[];
      for (final id in ids) {
        final src = byId[id];
        if (src == null) continue;
        queueFluffies.add(
          Fluffy(
            id: id,
            color: FluffyColor.fromString(src['color'] as String),
            queueId: q['id'] as String,
          ),
        );
      }
      queues.add(
        BoardQueue(
          id: q['id'] as String,
          edge: QueueEdge.values.firstWhere(
            (e) => e.name == (q['edge'] as String),
          ),
          index: q['index'] as int,
          fluffies: queueFluffies,
          badgeCount: (q['badge'] as int?) ?? queueFluffies.length,
        ),
      );
    }

    final boardFluffies = <Fluffy>[];
    for (final entry in byId.entries) {
      if (queueFluffyIds.contains(entry.key)) continue;
      final f = entry.value;
      boardFluffies.add(
        Fluffy(
          id: entry.key,
          color: FluffyColor.fromString(f['color'] as String),
          cell: f['cell'] != null ? _pos(f['cell'] as List<dynamic>) : null,
        ),
      );
    }

    return LevelConfig(
      id: raw['id'] as int,
      difficulty: raw['difficulty'] as String,
      rows: raw['rows'] as int,
      cols: raw['cols'] as int,
      blocked: (raw['blocked'] as List<dynamic>? ?? [])
          .map((e) => _pos(e as List<dynamic>))
          .toList(),
      bombs: (raw['bombs'] as List<dynamic>? ?? [])
          .map((e) => _pos(e as List<dynamic>))
          .toList(),
      wells: (raw['wells'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map(
            (w) => Well(
              id: w['id'] as String,
              color: FluffyColor.fromString(w['color'] as String),
              origin: _pos(w['origin'] as List<dynamic>),
              shape: (w['shape'] as List<dynamic>)
                  .map((e) => _pos(e as List<dynamic>))
                  .toList(),
              capacity: w['capacity'] as int,
              filled: (w['filled'] as int?) ?? 0,
            ),
          )
          .toList(),
      fluffies: boardFluffies,
      queues: queues,
      specials: (raw['specials'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map(_parseSpecial)
          .toList(),
    );
  }

  static GridPos _pos(List<dynamic> pair) =>
      GridPos(r: pair[0] as int, c: pair[1] as int);

  static SpecialTile _parseSpecial(Map<String, dynamic> s) {
    final typeRaw = s['type'] as String;
    final type = SpecialTileType.values.firstWhere((t) => t.name == typeRaw);
    SlideAxis? axis;
    final axisRaw = s['axis'] as String?;
    if (axisRaw != null) {
      axis = SlideAxis.values.firstWhere((a) => a.name == axisRaw);
    }
    return SpecialTile(
      type: type,
      cells: (s['cells'] as List<dynamic>)
          .map((e) => _pos(e as List<dynamic>))
          .toList(),
      axis: axis,
    );
  }
}

class LevelConfigMapper {
  const LevelConfigMapper();

  LevelConfig fromJson(Map<String, dynamic> json) =>
      LevelConfigDto.fromJson(json).toEntity();
}
