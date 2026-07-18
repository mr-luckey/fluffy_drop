import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LevelFailedOverlay extends StatelessWidget {
  const LevelFailedOverlay({
    super.key,
    required this.onRetry,
    required this.onHome,
  });

  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.bgLabDeep.withValues(alpha: 0.6),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
        child: PanelCard(
          width: 900,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '💥',
                style: TextStyle(fontSize: 96.sp, decoration: TextDecoration.none),
              ),
              SizedBox(height: 12.h),
              Text(
                'BOOM!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: 64.sp,
                  color: colors.fluffyRed,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'You hit a bomb. Avoid bombs and collect fluffies!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 28.sp,
                  color: colors.bgLabDeep,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 32.h),
              PrimaryCtaButton(label: 'RETRY', onPressed: onRetry),
              SizedBox(height: 20.h),
              SecondaryCtaButton(label: 'HOME', onPressed: onHome),
            ],
          ),
        ),
      ),
    );
  }
}
