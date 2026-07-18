import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EventPolaroidCard extends StatelessWidget {
  const EventPolaroidCard({
    super.key,
    required this.image,
    required this.rotationDegrees,
    this.onTap,
  });

  final AssetGenImage image;
  final double rotationDegrees;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Transform.rotate(
        angle: rotationDegrees * 3.14159265359 / 180,
        child: Container(
          width: 320.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image(
              image: image.provider(),
              width: 296.w,
              height: 296.w,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
