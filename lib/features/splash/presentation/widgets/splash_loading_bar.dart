import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashLoadingBar extends StatelessWidget {
  const SplashLoadingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppConstants.splashMinDuration,
      curve: Curves.easeInOut,
      builder: (context, progress, _) {
        return Container(
          width: 480.w,
          height: 16.h,
          decoration: BoxDecoration(
            color: colors.lockedGrey.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(8.r),
          ),
          clipBehavior: Clip.antiAlias,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 480.w * progress,
              height: 16.h,
              decoration: BoxDecoration(
                color: colors.bannerYellowStroke,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
        );
      },
    );
  }
}
