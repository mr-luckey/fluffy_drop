import 'dart:convert';
import 'dart:io';

import 'package:fluffy_drop/features/gameplay/data/models/level_config_dto.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = const BoardRulesEngine();

  BoardState loadAsset(int id) {
    final path =
        'assets/levels/level_${id.toString().padLeft(3, '0')}.json';
    final raw = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    return BoardState.fromLevelConfig(LevelConfigDto.fromJson(raw).toEntity());
  }

  test('level 1 JSON → slide right → win', () {
    var board = loadAsset(1);
    final wellId = board.wells.first.id;
    for (var i = 0; i < 8; i++) {
      final r = engine.tryMove(
        state: board,
        wellId: wellId,
        delta: const GridPos(r: 0, c: 1),
      );
      expect(r.moved, isTrue, reason: 'step $i should move');
      board = r.state;
      if (r.won) {
        expect(board.fluffies, isEmpty);
        return;
      }
    }
    fail('level 1 did not win after sliding right');
  });

  test('levels 1-2 are winnable by greedy chase', () {
    for (var id = 1; id <= 2; id++) {
      var board = loadAsset(id);
      var guard = 0;
      while (board.fluffies.isNotEmpty && guard < 80) {
        guard++;
        var progressed = false;
        for (final well in List.of(board.wells)) {
          final target = board.fluffies
              .where((f) => f.color == well.color && f.cell != null)
              .map((f) => f.cell!)
              .toList();
          if (target.isEmpty) continue;
          final t = target.first;
          final dr = t.r.compareTo(well.origin.r);
          final dc = t.c.compareTo(well.origin.c);
          final step = dr != 0
              ? GridPos(r: dr.sign, c: 0)
              : GridPos(r: 0, c: dc.sign);
          if (step.r == 0 && step.c == 0) continue;
          final r = engine.tryMove(state: board, wellId: well.id, delta: step);
          if (r.moved) {
            board = r.state;
            progressed = true;
            if (r.won) break;
          }
        }
        if (!progressed) break;
      }
      expect(
        board.fluffies,
        isEmpty,
        reason: 'level $id should clear all fluffies',
      );
    }
  });
}
