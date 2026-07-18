import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgLabDeep,
    required this.boardFrame,
    required this.boardFill,
    required this.bannerBlue,
    required this.bannerYellowStroke,
    required this.coinGold,
    required this.textWhite,
    required this.panelLight,
    required this.lockedGrey,
    required this.fluffyYellow,
    required this.fluffyPink,
    required this.fluffyBlue,
    required this.fluffyGreen,
    required this.fluffyPurple,
    required this.fluffyRed,
    required this.fluffyOrange,
    required this.fluffyWhite,
    required this.fluffyCyan,
    required this.boardCell,
  });

  final Color bgLabDeep;
  final Color boardFrame;
  final Color boardFill;
  final Color bannerBlue;
  final Color bannerYellowStroke;
  final Color coinGold;
  final Color textWhite;
  final Color panelLight;
  final Color lockedGrey;
  final Color fluffyYellow;
  final Color fluffyPink;
  final Color fluffyBlue;
  final Color fluffyGreen;
  final Color fluffyPurple;
  final Color fluffyRed;
  final Color fluffyOrange;
  final Color fluffyWhite;
  final Color fluffyCyan;
  final Color boardCell;

  static const light = AppColors(
    bgLabDeep: Color(0xFF1A2A5A),
    boardFrame: Color(0xFF7EC8F5),
    boardFill: Color(0xFF6EC8FF),
    bannerBlue: Color(0xFF2B7FFF),
    bannerYellowStroke: Color(0xFFFFD54A),
    coinGold: Color(0xFFFFC107),
    textWhite: Color(0xFFFFFFFF),
    panelLight: Color(0xFFF5F8FC),
    lockedGrey: Color(0xFF9AA3B2),
    fluffyYellow: Color(0xFFFFD400),
    fluffyPink: Color(0xFFFF4FA3),
    fluffyBlue: Color(0xFF2EA8FF),
    fluffyGreen: Color(0xFF3DFF6E),
    fluffyPurple: Color(0xFFB44DFF),
    fluffyRed: Color(0xFFFF3B3B),
    fluffyOrange: Color(0xFFFF9A1F),
    fluffyWhite: Color(0xFFF5F7FA),
    fluffyCyan: Color(0xFF00E8D8),
    boardCell: Color(0xFFE8F6FF),
  );

  @override
  AppColors copyWith({
    Color? bgLabDeep,
    Color? boardFrame,
    Color? boardFill,
    Color? bannerBlue,
    Color? bannerYellowStroke,
    Color? coinGold,
    Color? textWhite,
    Color? panelLight,
    Color? lockedGrey,
    Color? fluffyYellow,
    Color? fluffyPink,
    Color? fluffyBlue,
    Color? fluffyGreen,
    Color? fluffyPurple,
    Color? fluffyRed,
    Color? fluffyOrange,
    Color? fluffyWhite,
    Color? fluffyCyan,
    Color? boardCell,
  }) {
    return AppColors(
      bgLabDeep: bgLabDeep ?? this.bgLabDeep,
      boardFrame: boardFrame ?? this.boardFrame,
      boardFill: boardFill ?? this.boardFill,
      bannerBlue: bannerBlue ?? this.bannerBlue,
      bannerYellowStroke: bannerYellowStroke ?? this.bannerYellowStroke,
      coinGold: coinGold ?? this.coinGold,
      textWhite: textWhite ?? this.textWhite,
      panelLight: panelLight ?? this.panelLight,
      lockedGrey: lockedGrey ?? this.lockedGrey,
      fluffyYellow: fluffyYellow ?? this.fluffyYellow,
      fluffyPink: fluffyPink ?? this.fluffyPink,
      fluffyBlue: fluffyBlue ?? this.fluffyBlue,
      fluffyGreen: fluffyGreen ?? this.fluffyGreen,
      fluffyPurple: fluffyPurple ?? this.fluffyPurple,
      fluffyRed: fluffyRed ?? this.fluffyRed,
      fluffyOrange: fluffyOrange ?? this.fluffyOrange,
      fluffyWhite: fluffyWhite ?? this.fluffyWhite,
      fluffyCyan: fluffyCyan ?? this.fluffyCyan,
      boardCell: boardCell ?? this.boardCell,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgLabDeep: Color.lerp(bgLabDeep, other.bgLabDeep, t)!,
      boardFrame: Color.lerp(boardFrame, other.boardFrame, t)!,
      boardFill: Color.lerp(boardFill, other.boardFill, t)!,
      bannerBlue: Color.lerp(bannerBlue, other.bannerBlue, t)!,
      bannerYellowStroke: Color.lerp(bannerYellowStroke, other.bannerYellowStroke, t)!,
      coinGold: Color.lerp(coinGold, other.coinGold, t)!,
      textWhite: Color.lerp(textWhite, other.textWhite, t)!,
      panelLight: Color.lerp(panelLight, other.panelLight, t)!,
      lockedGrey: Color.lerp(lockedGrey, other.lockedGrey, t)!,
      fluffyYellow: Color.lerp(fluffyYellow, other.fluffyYellow, t)!,
      fluffyPink: Color.lerp(fluffyPink, other.fluffyPink, t)!,
      fluffyBlue: Color.lerp(fluffyBlue, other.fluffyBlue, t)!,
      fluffyGreen: Color.lerp(fluffyGreen, other.fluffyGreen, t)!,
      fluffyPurple: Color.lerp(fluffyPurple, other.fluffyPurple, t)!,
      fluffyRed: Color.lerp(fluffyRed, other.fluffyRed, t)!,
      fluffyOrange: Color.lerp(fluffyOrange, other.fluffyOrange, t)!,
      fluffyWhite: Color.lerp(fluffyWhite, other.fluffyWhite, t)!,
      fluffyCyan: Color.lerp(fluffyCyan, other.fluffyCyan, t)!,
      boardCell: Color.lerp(boardCell, other.boardCell, t)!,
    );
  }
}
