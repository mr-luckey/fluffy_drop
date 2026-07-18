import 'dart:math' as math;

import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/grid_pos.dart';

/// Visible solve-window on a (possibly large) board.
class BoardFocus {
  const BoardFocus({
    required this.minR,
    required this.maxR,
    required this.minC,
    required this.maxC,
    required this.colorKeys,
  });

  final int minR;
  final int maxR;
  final int minC;
  final int maxC;
  final Set<int> colorKeys;

  int get rowCount => maxR - minR + 1;
  int get colCount => maxC - minC + 1;

  bool containsCell(GridPos p) =>
      p.r >= minR && p.r <= maxR && p.c >= minC && p.c <= maxC;

  bool containsWellOrigin(GridPos origin) => containsCell(origin);

  bool isActiveOn(BoardState board) {
    if (colorKeys.isEmpty) {
      return board.wells.isNotEmpty || board.fluffies.isNotEmpty;
    }
    for (final w in board.wells) {
      if (colorKeys.contains(w.color.index)) return true;
    }
    for (final f in board.fluffies) {
      if (colorKeys.contains(f.color.index)) return true;
    }
    return false;
  }

  /// Grow this window so its aspect matches the screen — kills empty letterbox.
  BoardFocus expandToAspect(BoardState board, double screenAspect) {
    if (screenAspect <= 0) return this;
    var minR = this.minR;
    var maxR = this.maxR;
    var minC = this.minC;
    var maxC = this.maxC;

    for (var i = 0; i < 64; i++) {
      final rows = maxR - minR + 1;
      final cols = maxC - minC + 1;
      final a = cols / rows;
      if ((a - screenAspect).abs() < 0.04) break;

      if (a < screenAspect) {
        // Too tall → add columns.
        if (minC > 0) {
          minC--;
        } else if (maxC < board.cols - 1) {
          maxC++;
        } else if (minR > 0) {
          minR--;
        } else if (maxR < board.rows - 1) {
          maxR++;
        } else {
          break;
        }
      } else {
        // Too wide → add rows.
        if (minR > 0) {
          minR--;
        } else if (maxR < board.rows - 1) {
          maxR++;
        } else if (minC > 0) {
          minC--;
        } else if (maxC < board.cols - 1) {
          maxC++;
        } else {
          break;
        }
      }
    }

    return BoardFocus(
      minR: minR,
      maxR: maxR,
      minC: minC,
      maxC: maxC,
      colorKeys: colorKeys,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BoardFocus &&
      other.minR == minR &&
      other.maxR == maxR &&
      other.minC == minC &&
      other.maxC == maxC &&
      other.colorKeys.length == colorKeys.length &&
      other.colorKeys.containsAll(colorKeys);

  @override
  int get hashCode =>
      Object.hash(minR, maxR, minC, maxC, Object.hashAll(colorKeys));
}

class BoardFocusCalculator {
  const BoardFocusCalculator();

  static const targetRows = 10;
  static const targetCols = 7;

  BoardFocus compute(BoardState board) {
    if (board.wells.isEmpty && board.fluffies.isEmpty) {
      return BoardFocus(
        minR: 0,
        maxR: board.rows - 1,
        minC: 0,
        maxC: board.cols - 1,
        colorKeys: const {},
      );
    }

    // Prefer full board when it fits a phone-friendly window.
    if (board.rows <= 12 && board.cols <= 9) {
      final keys = {
        ...board.wells.map((w) => w.color.index),
        ...board.fluffies.map((f) => f.color.index),
      };
      return BoardFocus(
        minR: 0,
        maxR: board.rows - 1,
        minC: 0,
        maxC: board.cols - 1,
        colorKeys: keys,
      );
    }

    final wells = [...board.wells]
      ..sort((a, b) => a.color.index.compareTo(b.color.index));

    if (wells.isEmpty) {
      return _fromPoints(
        board,
        board.fluffies.where((f) => f.cell != null).map((f) => f.cell!).toList(),
        board.fluffies.map((f) => f.color.index).toSet(),
      );
    }

    BoardFocus? best;
    for (var chunk = 1; chunk <= wells.length; chunk++) {
      final colors = wells.take(chunk).map((w) => w.color.index).toSet();
      final pts = <GridPos>[];
      for (final w in wells.where((w) => colors.contains(w.color.index))) {
        pts.addAll(w.cells);
      }
      for (final f in board.fluffies) {
        if (f.cell != null && colors.contains(f.color.index)) {
          pts.add(f.cell!);
        }
      }
      if (pts.isEmpty) continue;
      final focus = _fromPoints(board, pts, colors);
      if (focus.rowCount > targetRows || focus.colCount > targetCols) {
        return best ?? focus;
      }
      best = focus;
    }

    return best ??
        BoardFocus(
          minR: 0,
          maxR: board.rows - 1,
          minC: 0,
          maxC: board.cols - 1,
          colorKeys: wells.map((w) => w.color.index).toSet(),
        );
  }

  BoardFocus _fromPoints(
    BoardState board,
    List<GridPos> pts,
    Set<int> colors,
  ) {
    var minR = pts.map((p) => p.r).reduce(math.min);
    var maxR = pts.map((p) => p.r).reduce(math.max);
    var minC = pts.map((p) => p.c).reduce(math.min);
    var maxC = pts.map((p) => p.c).reduce(math.max);

    minR = math.max(0, minR - 1);
    maxR = math.min(board.rows - 1, maxR + 1);
    minC = math.max(0, minC - 1);
    maxC = math.min(board.cols - 1, maxC + 1);

    while (maxR - minR + 1 < math.min(targetRows, board.rows) &&
        (minR > 0 || maxR < board.rows - 1)) {
      if (minR > 0) minR--;
      if (maxR - minR + 1 < targetRows && maxR < board.rows - 1) maxR++;
    }
    while (maxC - minC + 1 < math.min(targetCols, board.cols) &&
        (minC > 0 || maxC < board.cols - 1)) {
      if (minC > 0) minC--;
      if (maxC - minC + 1 < targetCols && maxC < board.cols - 1) maxC++;
    }

    return BoardFocus(
      minR: minR,
      maxR: maxR,
      minC: minC,
      maxC: maxC,
      colorKeys: colors,
    );
  }
}
