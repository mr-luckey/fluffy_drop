import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TutorialHandOverlay extends StatelessWidget {
  const TutorialHandOverlay({super.key, this.visible = true});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0.2, 0.1),
        child: Image(
          image: Assets.images.ui.tutorialHand.provider(),
          width: 120.w,
          height: 120.w,
        ),
      ),
    );
  }
}
