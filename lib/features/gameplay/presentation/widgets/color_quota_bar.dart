import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/board_state.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/features/gameplay/presentation/fluffy_color_paint.dart';
import 'package:fluffy_drop/features/gameplay/presentation/widgets/fluffy_face.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Bottom strip: fluffy cartoons + remaining dolls per color.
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
        padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.98),
              const Color(0xFFE8F4FF),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          border: Border(
            top: BorderSide(color: colors.bannerYellowStroke, width: 3),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.bgLabDeep.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Collect fluffies',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 24.sp,
                color: colors.bannerBlue,
                decoration: TextDecoration.none,
              ),
            ),
            SizedBox(height: 10.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final e in entries) ...[
                    _QuotaChip(color: e.key, remaining: e.value),
                    SizedBox(width: 10.w),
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
      opacity: done ? 0.4 : 1,
      child: Container(
        padding: EdgeInsets.fromLTRB(8.w, 6.h, 12.w, 6.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: paint, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: paint.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FluffyFace(color: color, size: 44.w),
            SizedBox(width: 6.w),
            Text(
              done ? '✓' : '×$remaining',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 28.sp,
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
