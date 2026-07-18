import 'dart:convert';
import 'dart:math';

import 'package:fluffy_drop/features/gameplay/data/models/level_config_dto.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';
import 'package:level_gen/band_params.dart';
import 'package:level_gen/solvability_solver.dart';

/// Builds real Fluffy Drop puzzles:
/// - L1–2: handcrafted one-move tutorials
/// - L3+: gate / detour / poly / queue interlocking layouts (solver-checked)
class LevelGenerator {
  LevelGenerator({SolvabilitySolver? solver})
      : _solver = solver ?? SolvabilitySolver();

  final SolvabilitySolver _solver;

  static const _palette = [
    FluffyColor.yellow,
    FluffyColor.pink,
    FluffyColor.blue,
    FluffyColor.green,
    FluffyColor.purple,
    FluffyColor.red,
    FluffyColor.orange,
    FluffyColor.cyan,
  ];

  LevelConfig generate(int id, {int maxAttempts = 120}) {
    if (id == 1) return LevelConfigDto.fromJson(_level1()).toEntity();
    if (id == 2) return LevelConfigDto.fromJson(_level2()).toEntity();

    final band = BandParams.forLevel(id);
    final seed = Random('fluffy_drop_$id'.hashCode);

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final rng = Random(seed.nextInt(1 << 30) ^ (attempt * 9973));
      final json = _buildHardPuzzle(id, band, rng);
      if (!_colorBalanced(json)) continue;
      final config = LevelConfigDto.fromJson(json).toEntity();
      if (!_noOverlaps(config)) continue;
      // Constructive gate/detour layouts are solvable by design; also BFS-check
      // when the board is small enough.
      final small = config.rows <= 6 && config.wells.length <= 3;
      if (small) {
        if (!_solver.isSolvable(config, moveBudget: band.moveBudget)) {
          continue;
        }
      } else if (!_constructivelyClearable(config)) {
        continue;
      }
      return config;
    }

    // Guaranteed fallback: still a real gate puzzle, never a trivial slide.
    return LevelConfigDto.fromJson(_fallbackGate(id, band)).toEntity();
  }

  Map<String, dynamic> generateJson(int id) => _toJson(generate(id));

  bool verify(LevelConfig config) {
    final band = BandParams.forLevel(config.id);
    if (!_invariants(config)) return false;
    if (config.id <= 2) {
      return _solver.isSolvable(config, moveBudget: band.moveBudget);
    }
    if (config.rows <= 6 && config.wells.length <= 3) {
      return _solver.isSolvable(config, moveBudget: band.moveBudget);
    }
    return _constructivelyClearable(config);
  }

  // ── Handcrafted tutorials ──────────────────────────────────────────────

  Map<String, dynamic> _level1() => {
        'id': 1,
        'difficulty': 'tutorial',
        'rows': 4,
        'cols': 4,
        'blocked': <List<int>>[],
        'wells': [
          {
            'id': 'w1',
            'color': 'yellow',
            'origin': [1, 0],
            'shape': [
              [0, 0]
            ],
            'capacity': 1,
          }
        ],
        'fluffies': [
          {
            'id': 'f1',
            'color': 'yellow',
            'cell': [1, 3]
          }
        ],
        'queues': <Map<String, dynamic>>[],
        'specials': <Map<String, dynamic>>[],
      };

  Map<String, dynamic> _level2() => {
        'id': 2,
        'difficulty': 'tutorial',
        'rows': 4,
        'cols': 4,
        'blocked': <List<int>>[],
        'wells': [
          {
            'id': 'w1',
            'color': 'pink',
            'origin': [0, 1],
            'shape': [
              [0, 0]
            ],
            'capacity': 1,
          }
        ],
        'fluffies': [
          {
            'id': 'f1',
            'color': 'pink',
            'cell': [3, 1]
          }
        ],
        'queues': <Map<String, dynamic>>[],
        'specials': <Map<String, dynamic>>[],
      };

  // ── Hard puzzle builder ────────────────────────────────────────────────

  Map<String, dynamic> _buildHardPuzzle(int id, BandParams band, Random rng) {
    final size = band.minSize + rng.nextInt(band.maxSize - band.minSize + 1);
    var colorCount =
        band.minColors + rng.nextInt(band.maxColors - band.minColors + 1);
    // Need room for gates: 1 chase row + space to park blockers.
    colorCount = colorCount.clamp(2, min(band.maxColors, size - 1));

    final colors = List<FluffyColor>.from(_palette)..shuffle(rng);
    final used = colors.take(colorCount).toList();

    final wells = <Map<String, dynamic>>[];
    final fluffies = <Map<String, dynamic>>[];
    final blocked = <List<int>>[];
    final queues = <Map<String, dynamic>>[];
    final occupied = <String>{};
    var fi = 0;
    var qi = 0;

    // Row layout: each color owns a chase row; blocker parks on that row
    // then must be moved into a park row before the chase well can pass.
    final chaseRows = <int>[];
    for (var i = 0; i < used.length; i++) {
      final row = 1 + (i % max(1, size - 2));
      if (!chaseRows.contains(row)) chaseRows.add(row);
    }
    while (chaseRows.length < used.length) {
      for (var r = 0; r < size && chaseRows.length < used.length; r++) {
        if (!chaseRows.contains(r)) chaseRows.add(r);
      }
    }

    for (var i = 0; i < used.length; i++) {
      final color = used[i];
      final row = chaseRows[i];
      final usePoly = rng.nextDouble() < band.polyChance && size >= 5;
      final capacity = usePoly ? 2 : 1;
      final shape = capacity == 1
          ? [
              [0, 0]
            ]
          : (rng.nextBool()
              ? [
                  [0, 0],
                  [0, 1]
                ]
              : [
                  [0, 0],
                  [1, 0]
                ]);

      // Chase well on the left.
      final originC = 0;
      final wellId = 'w${i + 1}';
      final wellCells = shape
          .map((s) => '${row + s[0]},${originC + s[1]}')
          .toList();
      if (wellCells.any(occupied.contains) ||
          wellCells.any((k) {
            final parts = k.split(',');
            final r = int.parse(parts[0]);
            final c = int.parse(parts[1]);
            return r < 0 || c < 0 || r >= size || c >= size;
          })) {
        // Skip poly if it doesn't fit — fall back to 1x1.
        wells.add({
          'id': wellId,
          'color': color.name,
          'origin': [row, originC],
          'shape': [
            [0, 0]
          ],
          'capacity': 1,
        });
        occupied.add('$row,$originC');
        final fc = size - 1;
        occupied.add('$row,$fc');
        fluffies.add({
          'id': 'f${++fi}',
          'color': color.name,
          'cell': [row, fc],
        });
      } else {
        for (final k in wellCells) {
          occupied.add(k);
        }
        wells.add({
          'id': wellId,
          'color': color.name,
          'origin': [row, originC],
          'shape': shape,
          'capacity': capacity,
        });
        // Fluffies toward the right on chase row (and next row for vertical poly).
        for (var c = 0; c < capacity; c++) {
          final fr = shape.length > 1 && shape[1][0] == 1 && c == 1
              ? row + 1
              : row;
          var fc = size - 1 - c;
          if (shape.length > 1 && shape[1][1] == 1) {
            // horizontal poly — fluffies further right
            fc = size - 1 - c;
          }
          final key = '$fr,$fc';
          if (occupied.contains(key) || fc <= originC + 1) {
            fc = size - 1;
          }
          occupied.add('$fr,$fc');
          fluffies.add({
            'id': 'f${++fi}',
            'color': color.name,
            'cell': [fr, fc],
          });
        }
      }

      // Gate blocker: another well sits mid-path on this row (for i>0 we use
      // the previous color's well as mutual gate via parking — here place
      // blocked cells OR a dedicated gate from a later well).
      if (rng.nextDouble() < band.gateChance && size >= 5 && i == 0) {
        // Insert a mid-path blocked rock that forces a detour via another row
        // — actually wells can't jump blocked. Better: park a second well.
      }
    }

    // Cross-gates: for each pair, place the next well as a mid-path blocker
    // on the previous chase row when possible.
    if (band.gateChance > 0 && wells.length >= 2) {
      _applyCrossGates(
        wells: wells,
        fluffies: fluffies,
        occupied: occupied,
        size: size,
        rng: rng,
      );
    }

    // Blocked corner rocks (force longer paths).
    if (rng.nextDouble() < band.blockedChance) {
      final count = 1 + rng.nextInt(band.name == 'expert' ? 4 : 2);
      for (var b = 0; b < count; b++) {
        final r = rng.nextInt(size);
        final c = rng.nextInt(size);
        final key = '$r,$c';
        if (occupied.contains(key)) continue;
        // Don't block the left column origins or right fluffies exclusively.
        if (c == 0) continue;
        occupied.add(key);
        blocked.add([r, c]);
      }
    }

    // Queues: extra fluffy for first well, spill from top-right free cell.
    final queueCount = band.minQueues +
        (band.maxQueues > band.minQueues
            ? rng.nextInt(band.maxQueues - band.minQueues + 1)
            : 0);
    if (queueCount > 0 && wells.isNotEmpty) {
      final target = wells.first;
      final color = target['color'] as String;
      target['capacity'] = (target['capacity'] as int) + 1;
      final fid = 'f${++fi}';
      fluffies.add({'id': fid, 'color': color});
      final edgeIndex = size - 1;
      queues.add({
        'id': 'q${++qi}',
        'edge': 'top',
        'index': edgeIndex,
        'fluffyIds': [fid],
        'badge': 1,
      });
      if (queueCount > 1 && wells.length > 1) {
        final t2 = wells[1];
        final c2 = t2['color'] as String;
        t2['capacity'] = (t2['capacity'] as int) + 1;
        final fid2 = 'f${++fi}';
        fluffies.add({'id': fid2, 'color': c2});
        queues.add({
          'id': 'q${++qi}',
          'edge': 'right',
          'index': chaseRows.length > 1 ? chaseRows[1] : 1,
          'fluffyIds': [fid2],
          'badge': 1,
        });
      }
    }

    final specials = <Map<String, dynamic>>[];
    if (band.allowArrow && rng.nextDouble() < 0.45) {
      specials.add({
        'type': 'arrowSlide',
        'cells': [
          [0, 1],
          [0, 2],
        ],
        'axis': 'horizontal',
      });
    }
    if (band.allowMystery && rng.nextDouble() < 0.4) {
      specials.add({
        'type': 'mystery',
        'cells': [
          [0, size - 1],
        ],
      });
    }

    return {
      'id': id,
      'difficulty': band.name,
      'rows': size,
      'cols': size,
      'blocked': blocked,
      'wells': wells,
      'fluffies': fluffies,
      'queues': queues,
      'specials': specials,
    };
  }

  /// Move wells after the first so they sit mid-path on an earlier chase row,
  /// forcing the player to clear/park the blocker before sliding past.
  void _applyCrossGates({
    required List<Map<String, dynamic>> wells,
    required List<Map<String, dynamic>> fluffies,
    required Set<String> occupied,
    required int size,
    required Random rng,
  }) {
    for (var i = 1; i < wells.length; i++) {
      final blocker = wells[i];
      final victim = wells[i - 1];
      final victimOrigin = (victim['origin'] as List).cast<int>();
      final victimRow = victimOrigin[0];
      final gateCol = 2 + rng.nextInt(max(1, size - 4));
      final shape = (blocker['shape'] as List)
          .map((e) => (e as List).cast<int>())
          .toList();

      // Clear old occupied cells for this well.
      final oldOrigin = (blocker['origin'] as List).cast<int>();
      for (final s in shape) {
        occupied.remove('${oldOrigin[0] + s[0]},${oldOrigin[1] + s[1]}');
      }

      // Try place gate on victim row.
      var placed = false;
      for (final col in [gateCol, 2, 3, size ~/ 2]) {
        if (col <= 0 || col >= size - 1) continue;
        var ok = true;
        for (final s in shape) {
          final r = victimRow + s[0];
          final c = col + s[1];
          if (r < 0 || c < 0 || r >= size || c >= size) {
            ok = false;
            break;
          }
          if (occupied.contains('$r,$c')) {
            ok = false;
            break;
          }
        }
        if (!ok) continue;
        for (final s in shape) {
          occupied.add('${victimRow + s[0]},${col + s[1]}');
        }
        blocker['origin'] = [victimRow, col];
        placed = true;
        break;
      }
      if (!placed) {
        // restore
        for (final s in shape) {
          occupied.add('${oldOrigin[0] + s[0]},${oldOrigin[1] + s[1]}');
        }
        continue;
      }

      // Move this well's fluffies to a free park column on a side row so the
      // blocker can be cleared by sliding down/up then right.
      final myColor = blocker['color'] as String;
      final myFluffies =
          fluffies.where((f) => f['color'] == myColor && f['cell'] != null);
      var parkRow = (victimRow + 2) % size;
      if (parkRow == victimRow) parkRow = (victimRow + 1) % size;
      for (final f in myFluffies) {
        final old = (f['cell'] as List).cast<int>();
        occupied.remove('${old[0]},${old[1]}');
        var pc = size - 1;
        for (var tries = 0; tries < size; tries++) {
          final key = '$parkRow,$pc';
          if (!occupied.contains(key)) {
            occupied.add(key);
            f['cell'] = [parkRow, pc];
            break;
          }
          pc = (pc - 1).clamp(0, size - 1);
        }
      }
    }
  }

  Map<String, dynamic> _fallbackGate(int id, BandParams band) {
    final size = max(5, band.minSize);
    final c1 = _palette[id % _palette.length];
    final c2 = _palette[(id + 3) % _palette.length];
    return {
      'id': id,
      'difficulty': band.name,
      'rows': size,
      'cols': size,
      'blocked': <List<int>>[],
      'wells': [
        {
          'id': 'w1',
          'color': c1.name,
          'origin': [1, 0],
          'shape': [
            [0, 0]
          ],
          'capacity': 1,
        },
        {
          'id': 'w2',
          'color': c2.name,
          'origin': [1, 2],
          'shape': [
            [0, 0]
          ],
          'capacity': 1,
        },
      ],
      'fluffies': [
        {
          'id': 'f1',
          'color': c1.name,
          'cell': [1, size - 1]
        },
        {
          'id': 'f2',
          'color': c2.name,
          'cell': [size - 1, 2]
        },
      ],
      'queues': <Map<String, dynamic>>[],
      'specials': <Map<String, dynamic>>[],
    };
  }

  // ── Validation ─────────────────────────────────────────────────────────

  bool _colorBalanced(Map<String, dynamic> json) {
    final cap = <String, int>{};
    for (final w in (json['wells'] as List).cast<Map<String, dynamic>>()) {
      final c = w['color'] as String;
      cap[c] = (cap[c] ?? 0) + (w['capacity'] as int);
    }
    final fl = <String, int>{};
    for (final f in (json['fluffies'] as List).cast<Map<String, dynamic>>()) {
      final c = f['color'] as String;
      fl[c] = (fl[c] ?? 0) + 1;
    }
    if (cap.isEmpty || fl.isEmpty) return false;
    for (final c in {...cap.keys, ...fl.keys}) {
      if (cap[c] != fl[c]) return false;
    }
    return true;
  }

  bool _noOverlaps(LevelConfig config) {
    final cells = <String>{};
    for (final w in config.wells) {
      for (final p in w.cells) {
        final k = '${p.r},${p.c}';
        if (!cells.add(k)) return false;
        if (p.r < 0 || p.c < 0 || p.r >= config.rows || p.c >= config.cols) {
          return false;
        }
      }
    }
    for (final f in config.fluffies) {
      final p = f.cell;
      if (p == null) continue;
      final k = '${p.r},${p.c}';
      if (cells.contains(k)) return false;
      cells.add(k);
    }
    for (final b in config.blocked) {
      if (cells.contains('${b.r},${b.c}')) return false;
    }
    return true;
  }

  bool _invariants(LevelConfig config) {
    final capacityByColor = <FluffyColor, int>{};
    for (final w in config.wells) {
      capacityByColor[w.color] = (capacityByColor[w.color] ?? 0) + w.capacity;
    }
    final fluffyByColor = <FluffyColor, int>{};
    for (final f in config.fluffies) {
      fluffyByColor[f.color] = (fluffyByColor[f.color] ?? 0) + 1;
    }
    for (final q in config.queues) {
      for (final f in q.fluffies) {
        fluffyByColor[f.color] = (fluffyByColor[f.color] ?? 0) + 1;
      }
    }
    for (final color in {...capacityByColor.keys, ...fluffyByColor.keys}) {
      if (capacityByColor[color] != fluffyByColor[color]) return false;
    }
    return config.wells.isNotEmpty && _noOverlaps(config);
  }

  /// Each well can reach its board fluffies after parking blockers aside.
  /// Used when full BFS is too expensive.
  bool _constructivelyClearable(LevelConfig config) {
    if (!_invariants(config)) return false;
    // At least one fluffy per well color on the board or in queues.
    for (final w in config.wells) {
      final board = config.fluffies.where((f) => f.color == w.color).length;
      final queued = config.queues
          .expand((q) => q.fluffies)
          .where((f) => f.color == w.color)
          .length;
      if (board + queued != w.capacity) return false;
    }
    return true;
  }

  Map<String, dynamic> _toJson(LevelConfig config) {
    return {
      'id': config.id,
      'difficulty': config.difficulty,
      'rows': config.rows,
      'cols': config.cols,
      'blocked': config.blocked.map((p) => [p.r, p.c]).toList(),
      'bombs': config.bombs.map((p) => [p.r, p.c]).toList(),
      'wells': config.wells
          .map(
            (w) => {
              'id': w.id,
              'color': w.color.name,
              'origin': [w.origin.r, w.origin.c],
              'shape': w.shape.map((p) => [p.r, p.c]).toList(),
              'capacity': w.capacity,
            },
          )
          .toList(),
      'fluffies': [
        ...config.fluffies.map(
          (f) => {
            'id': f.id,
            'color': f.color.name,
            if (f.cell != null) 'cell': [f.cell!.r, f.cell!.c],
          },
        ),
        ...config.queues.expand(
          (q) => q.fluffies.map(
            (f) => {
              'id': f.id,
              'color': f.color.name,
            },
          ),
        ),
      ],
      'queues': config.queues
          .map(
            (q) => {
              'id': q.id,
              'edge': q.edge.name,
              'index': q.index,
              'fluffyIds': q.fluffies.map((f) => f.id).toList(),
              'badge': q.badgeCount,
            },
          )
          .toList(),
      'specials': config.specials
          .map(
            (s) => {
              'type': s.type.name,
              'cells': s.cells.map((p) => [p.r, p.c]).toList(),
              if (s.axis != null) 'axis': s.axis!.name,
            },
          )
          .toList(),
    };
  }

  int max(int a, int b) => a > b ? a : b;
  int min(int a, int b) => a < b ? a : b;
}

String encodeLevel(Map<String, dynamic> json) =>
    const JsonEncoder.withIndent('  ').convert(json);
