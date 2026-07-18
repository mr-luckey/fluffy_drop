import 'dart:convert';
import 'dart:io';

import 'package:fluffy_drop/features/gameplay/data/models/level_config_dto.dart';
import 'package:level_gen/solvability_solver.dart';

/// Fast verify: hint-chain solve (same path the in-game Hint button uses).
Future<void> main(List<String> args) async {
  final start = args.isNotEmpty ? int.parse(args[0]) : 1;
  final end = args.length > 1 ? int.parse(args[1]) : 200;

  var dir = Directory('${Directory.current.path}/../../assets/levels');
  if (!dir.existsSync()) {
    dir = Directory('${Directory.current.path}/assets/levels');
  }

  final solver = SolvabilitySolver();
  var ok = 0;
  var fail = 0;
  final fails = <int>[];

  for (var id = start; id <= end; id++) {
    final file = File(
      '${dir.path}/level_${id.toString().padLeft(3, '0')}.json',
    );
    if (!file.existsSync()) {
      stdout.writeln('MISSING $id');
      fail++;
      fails.add(id);
      continue;
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final config = LevelConfigDto.fromJson(json).toEntity();

    final budget = id <= 2
        ? 12
        : id <= 80
            ? 50
            : id <= 200
                ? 70
                : 100;

    // Prefer greedy chain (fast). BFS only as fallback for tiny boards.
    var pass = solver.isSolvableByHints(config, maxHints: budget);
    if (!pass && config.wells.length <= 2 && config.rows <= 5) {
      pass = solver.isSolvable(config, moveBudget: 24);
    }

    if (pass) {
      ok++;
    } else {
      fail++;
      fails.add(id);
      stdout.writeln('FAIL $id');
    }
    if (id % 100 == 0) {
      stdout.writeln('… $id  ok=$ok fail=$fail');
    }
  }

  final total = end - start + 1;
  stdout.writeln('$ok/$total ${fail == 0 ? "OK" : "FAILED ($fail)"}');
  if (fails.isNotEmpty) {
    stdout.writeln('Failed ids: $fails');
  }
  exit(fail == 0 ? 0 : 1);
}
