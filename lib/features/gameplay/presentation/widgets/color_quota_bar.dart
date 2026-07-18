import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/presentation/fluffy_color_paint.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom strip: each color + how many dolls still need to go into holes.
class ColorQuotaBar extends StatelessWidget {
  const ColorQuotaBar({super.key, required this.board});

  final BoardState board;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remaining = <FluffyColor, int>{};
    for (final f in board.fluffies) {
      remaining[f.color] = (remaining[f.color] ?? 0) + 1;
    }
    // Also show colors that still have wells (empty quota = done).
    for (final w in board.wells) {
      remaining.putIfAbsent(w.color, () => 0);
    }

    final entries = remaining.entries.toList()
      ..sort((a, b) => a.key.index.compareTo(b.key.index));

    if (entries.isEmpty) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 10.h),
        decoration: BoxDecoration(
          color: colors.panelLight.withValues(alpha: 0.96),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          border: Border(
            top: BorderSide(
              color: colors.bannerYellowStroke.withValues(alpha: 0.85),
              width: 2.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.bgLabDeep.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Drop into holes',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 22.sp,
                color: colors.bgLabDeep,
                decoration: TextDecoration.none,
              ),
            ),
            SizedBox(height: 8.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final e in entries) ...[
                    _QuotaChip(color: e.key, remaining: e.value),
                    SizedBox(width: 8.w),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuotaChip extends StatelessWidget {
  const _QuotaChip({required this.color, required this.remaining});

  final FluffyColor color;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final paint = color.paint;
    final done = remaining <= 0;
    return Opacity(
      opacity: done ? 0.45 : 1,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: paint, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: paint.withValues(alpha: 0.35),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: paint,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: paint.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              done ? '✓' : '×$remaining',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 26.sp,
                color: context.colors.bgLabDeep,
                decoration: TextDecoration.none,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
