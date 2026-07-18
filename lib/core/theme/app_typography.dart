import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Fredoka';

  static TextStyle title({Color? color, double size = 56}) => TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: size.sp,
        color: color,
      );

  static TextStyle body({Color? color, double size = 32}) => TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: size.sp,
        color: color,
      );

  static TextStyle cta({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 56.sp,
        color: color,
      );
}
