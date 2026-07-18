import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.bgLabDeep.withValues(alpha: 0.55),
      alignment: Alignment.center,
      child: PanelCard(
        width: 820,
        height: 720,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'PAUSED',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 64.sp,
                color: colors.bgLabDeep,
              ),
            ),
            SizedBox(height: 40.h),
            PrimaryCtaButton(label: 'Resume', onPressed: onResume),
            SizedBox(height: 24.h),
            SecondaryCtaButton(label: 'Restart', onPressed: onRestart),
            SizedBox(height: 24.h),
            SecondaryCtaButton(label: 'Home', onPressed: onHome),
          ],
        ),
      ),
    );
  }
}
