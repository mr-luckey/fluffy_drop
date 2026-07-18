import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/level_select/presentation/cubit/level_select_cubit.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LevelNode extends StatelessWidget {
  const LevelNode({
    super.key,
    required this.node,
    required this.onTap,
  });

  final LevelNodeVm node;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLocked = node.status == LevelNodeStatus.locked;
    final isCurrent = node.status == LevelNodeStatus.current;
    final isCleared = node.status == LevelNodeStatus.cleared;

    Color fillColor;
    if (isLocked) {
      fillColor = colors.lockedGrey;
    } else {
      fillColor = colors.bannerBlue;
    }

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Container(
        width: 168.w,
        height: 168.w,
        decoration: BoxDecoration(
          color: fillColor,
          shape: BoxShape.circle,
          border: isCurrent
              ? Border.all(color: colors.bannerYellowStroke, width: 6)
              : null,
          boxShadow: isCurrent
              ? [
                  BoxShadow(
                    color: colors.bannerYellowStroke.withValues(alpha: 0.55),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isLocked)
              Image(
                image: Assets.images.ui.iconLock.provider(),
                width: 56.w,
                height: 56.w,
                color: colors.panelLight,
              )
            else
              Text(
                '${node.id}',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: 40.sp,
                  color: colors.textWhite,
                ),
              ),
            if (isCleared)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: colors.fluffyGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.textWhite, width: 2),
                  ),
                  child: Icon(
                    Icons.check,
                    size: 24.sp,
                    color: colors.textWhite,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
