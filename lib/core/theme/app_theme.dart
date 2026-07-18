import 'package:flutter/material.dart';
import 'package:fluffy_drop/core/theme/app_colors.dart';
import 'package:fluffy_drop/core/theme/app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colors = AppColors.light;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: colors.bgLabDeep,
      colorScheme: ColorScheme.light(
        primary: colors.bannerBlue,
        secondary: colors.bannerYellowStroke,
        surface: colors.panelLight,
        onPrimary: colors.textWhite,
        onSurface: colors.bgLabDeep,
      ),
      extensions: const [AppColors.light],
      textTheme: TextTheme(
        displayLarge: AppTypography.title(color: colors.textWhite, size: 72)
            .copyWith(decoration: TextDecoration.none),
        headlineMedium: AppTypography.title(color: colors.textWhite, size: 56)
            .copyWith(decoration: TextDecoration.none),
        bodyLarge: AppTypography.body(color: colors.textWhite, size: 32)
            .copyWith(decoration: TextDecoration.none),
        labelLarge: AppTypography.cta(color: colors.textWhite)
            .copyWith(decoration: TextDecoration.none),
      ),
    );
  }
}
