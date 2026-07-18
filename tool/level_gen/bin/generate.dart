import 'dart:io';

import 'package:level_gen/level_generator.dart';

void main(List<String> args) {
  final start = args.isNotEmpty ? int.parse(args[0]) : 1;
  final end = args.length > 1 ? int.parse(args[1]) : 200;

  var dir = Directory('${Directory.current.path}/../../assets/levels');
  if (!dir.existsSync()) {
    dir = Directory('${Directory.current.path}/assets/levels');
  }
  dir.createSync(recursive: true);

  final gen = LevelGenerator();
  stdout.writeln('Generating REAL puzzles $start–$end (L1–2 simple, L3+ hard)');

  var gates = 0;
  for (var id = start; id <= end; id++) {
    final json = gen.generateJson(id);
    final wells = (json['wells'] as List).length;
    final blocked = (json['blocked'] as List).length;
    final queues = (json['queues'] as List).length;
    if (wells >= 2) gates++;

    File('${dir.path}/level_${id.toString().padLeft(3, '0')}.json')
        .writeAsStringSync(encodeLevel(json));

    if (id % 50 == 0 || id <= 5) {
      stdout.writeln(
        '  L$id  wells=$wells blocked=$blocked queues=$queues  '
        '${json['difficulty']} ${json['rows']}x${json['cols']}',
      );
    }
  }
  stdout.writeln('Done ${end - start + 1} levels. multi-well≈$gates');
}
