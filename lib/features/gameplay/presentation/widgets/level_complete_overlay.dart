import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({
    super.key,
    required this.coinsEarned,
    required this.onNext,
    required this.onLevels,
  });

  final int coinsEarned;
  final VoidCallback onNext;
  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.bgLabDeep.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 40.h),
        child: PanelCard(
          width: 900,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FluffyMascot(
                colorName: 'yellow',
                pose: FluffyPose.celebrate,
                size: 200,
              ),
              SizedBox(height: 20.h),
              Text(
                'LEVEL CLEAR!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: 64.sp,
                  color: colors.bannerBlue,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '+$coinsEarned',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 48.sp,
                      color: colors.coinGold,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'coins',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 32.sp,
                      color: colors.bgLabDeep,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),
              PrimaryCtaButton(label: 'NEXT', onPressed: onNext),
              SizedBox(height: 20.h),
              SecondaryCtaButton(label: 'LEVELS', onPressed: onLevels),
            ],
          ),
        ),
      ),
    );
  }
}
