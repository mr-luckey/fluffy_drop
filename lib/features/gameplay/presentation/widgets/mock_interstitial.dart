import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Full-screen mock ad. Close enabled after 2s via FutureBuilder (no setState).
class MockInterstitial extends StatelessWidget {
  const MockInterstitial({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.bgLabDeep,
      child: SafeArea(
        child: FutureBuilder<bool>(
          future: Future<bool>.delayed(
            const Duration(seconds: 2),
            () => true,
          ),
          builder: (context, snapshot) {
            final canClose = snapshot.data == true;
            return Stack(
              children: [
                Center(
                  child: Text(
                    'Ad',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 72.sp,
                      color: colors.textWhite,
                    ),
                  ),
                ),
                if (canClose)
                  Positioned(
                    top: 24.h,
                    right: 24.w,
                    child: IconButton(
                      onPressed: onClose,
                      icon: Icon(
                        Icons.close,
                        color: colors.textWhite,
                        size: 48.sp,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
