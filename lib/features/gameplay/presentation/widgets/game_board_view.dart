import 'dart:math' as math;

import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/special_tile.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/presentation/board_focus.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/fluffy_token.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/well_widget.dart';
import 'package:flutter/material.dart';

/// Full-screen board camera — fills the phone, pans only when a chunk clears.
class GameBoardView extends StatefulWidget {
  const GameBoardView({
    super.key,
    required this.board,
    required this.activeWellId,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final BoardState board;
  final String? activeWellId;
  final void Function(String wellId) onDragStart;
  final void Function(int deltaRows, int deltaCols) onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  State<GameBoardView> createState() => _GameBoardViewState();
}

class _GameBoardViewState extends State<GameBoardView> {
  static const _focusCalc = BoardFocusCalculator();

  late BoardFocus _focus;
  int _levelId = -1;

  @override
  void initState() {
    super.initState();
    _focus = _focusCalc.compute(widget.board);
    _levelId = widget.board.levelId;
  }

  @override
  void didUpdateWidget(covariant GameBoardView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.board.levelId != _levelId) {
      _levelId = widget.board.levelId;
      _focus = _focusCalc.compute(widget.board);
      return;
    }

    if (_focus.isActiveOn(widget.board)) return;

    final next = _focusCalc.compute(widget.board);
    if (next != _focus) {
      setState(() => _focus = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final board = widget.board;
    final topPad = MediaQuery.paddingOf(context).top + 72;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewW = constraints.maxWidth;
        final viewH = math.max(1.0, constraints.maxHeight - topPad);
        if (viewW <= 0 || viewH <= 0) return const SizedBox.shrink();

        // Expand camera window to phone aspect so there is no empty sky gap.
        final focus = _focus.expandToAspect(board, viewW / viewH);

        final cellSize = math.min(
          viewW / focus.colCount,
          viewH / focus.rowCount,
        );

        final boardW = board.cols * cellSize;
        final boardH = board.rows * cellSize;

        final offsetX =
            viewW / 2 - (focus.minC + focus.maxC + 1) / 2.0 * cellSize;
        final offsetY = topPad +
            viewH / 2 -
            (focus.minR + focus.maxR + 1) / 2.0 * cellSize;

        return ColoredBox(
          color: const Color(0xFF4FB6FF),
          child: ClipRect(
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF7ED0FF),
                          Color(0xFF4FB6FF),
                          Color(0xFF2F9AE8),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 360),
                  curve: Curves.easeInOutCubic,
                  left: offsetX,
                  top: offsetY,
                  width: boardW,
                  height: boardH,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _BoardGridPainter(
                            rows: board.rows,
                            cols: board.cols,
                            cellSize: cellSize,
                            focus: focus,
                          ),
                        ),
                      ),
                      for (final pos in board.blocked)
                        Positioned(
                          left: pos.c * cellSize,
                          top: pos.r * cellSize,
                          width: cellSize,
                          height: cellSize,
                          child: Padding(
                            padding: EdgeInsets.all(cellSize * 0.05),
                            child: Image.asset(
                              'assets/images/boards/rock.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => const SizedBox(),
                            ),
                          ),
                        ),
                      for (final pos in board.bombs)
                        Positioned(
                          left: pos.c * cellSize,
                          top: pos.r * cellSize,
                          width: cellSize,
                          height: cellSize,
                          child: Padding(
                            padding: EdgeInsets.all(cellSize * 0.04),
                            child: Image.asset(
                              'assets/images/boards/bomb.png',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.dangerous,
                                color: Colors.redAccent,
                                size: cellSize * 0.7,
                              ),
                            ),
                          ),
                        ),
                      for (final special in board.specials)
                        for (final cell in special.cells)
                          Positioned(
                            left: cell.c * cellSize,
                            top: cell.r * cellSize,
                            width: cellSize,
                            height: cellSize,
                            child: Center(
                              child: Text(
                                special.type == SpecialTileType.mystery
                                    ? '?'
                                    : special.axis == SlideAxis.horizontal
                                        ? '↔'
                                        : '↕',
                                style: TextStyle(
                                  fontSize: cellSize * 0.4,
                                  fontWeight: FontWeight.bold,
                                  color: colors.bannerBlue,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                      for (final well in board.wells)
                        Positioned(
                          left: well.origin.c * cellSize,
                          top: well.origin.r * cellSize,
                          child: _buildWell(
                            well: well,
                            cellSize: cellSize,
                          ),
                        ),
                      for (final fluffy in board.fluffies)
                        if (fluffy.cell != null)
                          Positioned(
                            left: fluffy.cell!.c * cellSize + cellSize * 0.02,
                            top: fluffy.cell!.r * cellSize + cellSize * 0.02,
                            width: cellSize * 0.96,
                            height: cellSize * 0.96,
                            child: IgnorePointer(
                              child: FluffyToken(
                                fluffy: fluffy,
                                size: cellSize * 0.96,
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWell({
    required Well well,
    required double cellSize,
  }) {
    return _PanWell(
      wellId: well.id,
      cellSize: cellSize,
      onDragStart: widget.onDragStart,
      onDragUpdate: widget.onDragUpdate,
      onDragEnd: widget.onDragEnd,
      child: WellWidget(
        well: well,
        cellSize: cellSize,
        selected: well.id == widget.activeWellId,
      ),
    );
  }
}

class _BoardGridPainter extends CustomPainter {
  _BoardGridPainter({
    required this.rows,
    required this.cols,
    required this.cellSize,
    required this.focus,
  });

  final int rows;
  final int cols;
  final double cellSize;
  final BoardFocus focus;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1E7AD4),
    );

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * cellSize + 2.5,
            r * cellSize + 2.5,
            cellSize - 5,
            cellSize - 5,
          ),
          Radius.circular(cellSize * 0.22),
        );
        canvas.drawRRect(
          rect,
          Paint()..color = const Color(0xFFEAF7FF),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              c * cellSize + 6,
              r * cellSize + 6,
              cellSize - 12,
              cellSize - 12,
            ),
            Radius.circular(cellSize * 0.16),
          ),
          Paint()..color = const Color(0xFFC8ECFF),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoardGridPainter old) =>
      old.rows != rows ||
      old.cols != cols ||
      old.cellSize != cellSize ||
      old.focus != focus;
}

class _PanWell extends StatefulWidget {
  const _PanWell({
    required this.wellId,
    required this.cellSize,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.child,
  });

  final String wellId;
  final double cellSize;
  final void Function(String wellId) onDragStart;
  final void Function(int deltaRows, int deltaCols) onDragUpdate;
  final VoidCallback onDragEnd;
  final Widget child;

  @override
  State<_PanWell> createState() => _PanWellState();
}

class _PanWellState extends State<_PanWell> {
  Offset? _startGlobal;
  int _lastDr = 0;
  int _lastDc = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (d) {
        _startGlobal = d.globalPosition;
        _lastDr = 0;
        _lastDc = 0;
        widget.onDragStart(widget.wellId);
      },
      onPanUpdate: (d) {
        final start = _startGlobal;
        if (start == null || widget.cellSize <= 0) return;
        final dr =
            ((d.globalPosition.dy - start.dy) / widget.cellSize).round();
        final dc =
            ((d.globalPosition.dx - start.dx) / widget.cellSize).round();
        if (dr == _lastDr && dc == _lastDc) return;
        _lastDr = dr;
        _lastDc = dc;
        widget.onDragUpdate(dr, dc);
      },
      onPanEnd: (_) {
        _startGlobal = null;
        widget.onDragEnd();
      },
      onPanCancel: () {
        _startGlobal = null;
        widget.onDragEnd();
      },
      child: widget.child,
    );
  }
}
