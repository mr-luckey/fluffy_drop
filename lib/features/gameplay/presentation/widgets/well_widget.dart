import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/well.dart';
import 'package:fluffy_drop/features/gameplay/presentation/fluffy_color_paint.dart';
import 'package:flutter/material.dart';

/// Bright colored hole / bin — fluffies drop into this.
class WellWidget extends StatelessWidget {
  const WellWidget({
    super.key,
    required this.well,
    required this.cellSize,
    required this.selected,
  });

  final Well well;
  final double cellSize;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = well.color.paint;
    final maxC = well.shape.map((e) => e.c).reduce((a, b) => a > b ? a : b);
    final maxR = well.shape.map((e) => e.r).reduce((a, b) => a > b ? a : b);
    final w = (maxC + 1) * cellSize;
    final h = (maxR + 1) * cellSize;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final cell in well.shape)
            Positioned(
              left: cell.c * cellSize,
              top: cell.r * cellSize,
              width: cellSize,
              height: cellSize,
              child: _HoleCell(
                color: color,
                selected: selected,
                filled: well.filled,
                capacity: well.capacity,
                showLabel: cell == well.shape.first,
                accent: context.colors.bannerYellowStroke,
              ),
            ),
        ],
      ),
    );
  }
}

class _HoleCell extends StatelessWidget {
  const _HoleCell({
    required this.color,
    required this.selected,
    required this.filled,
    required this.capacity,
    required this.showLabel,
    required this.accent,
  });

  final Color color;
  final bool selected;
  final int filled;
  final int capacity;
  final bool showLabel;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.maxWidth;
        final rim = (s * 0.14).clamp(4.0, 12.0);
        return Container(
          margin: EdgeInsets.all(s * 0.04),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(color, Colors.white, 0.35)!,
                color,
                Color.lerp(color, Colors.black, 0.15)!,
              ],
            ),
            border: Border.all(
              color: selected ? accent : Colors.white.withValues(alpha: 0.9),
              width: selected ? 3.5 : 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.55),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
              if (selected)
                BoxShadow(
                  color: accent.withValues(alpha: 0.7),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(rim),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(s * 0.2),
                gradient: const RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 0.9,
                  colors: [
                    Color(0xFF2A2A35),
                    Color(0xFF0E0E14),
                  ],
                ),
                border: Border.all(
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                    spreadRadius: -1,
                  ),
                ],
              ),
              child: showLabel
                  ? Center(
                      child: Text(
                        '$filled/$capacity',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: (s * 0.22).clamp(10, 20),
                          color: Colors.white,
                          decoration: TextDecoration.none,
                          height: 1,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 2),
                          ],
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
