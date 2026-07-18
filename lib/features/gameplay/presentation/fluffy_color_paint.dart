import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:flutter/material.dart';

extension FluffyColorPaint on FluffyColor {
  /// Bright, candy-like hues — distinct across 200 colors.
  Color get paint {
    // Named palette first for early levels (punchy & readable).
    const named = <Color>[
      Color(0xFFFFD400), // yellow
      Color(0xFFFF4FA3), // pink
      Color(0xFF2EA8FF), // blue
      Color(0xFF3DFF6E), // green
      Color(0xFFB44DFF), // purple
      Color(0xFFFF3B3B), // red
      Color(0xFFFF9A1F), // orange
      Color(0xFFF5F7FA), // white
      Color(0xFF00E8D8), // cyan
    ];
    if (index < named.length) return named[index];

    // Golden-angle hues, high sat / value for later levels.
    final hue = (index * 137.508) % 360.0;
    final sat = 0.88 + (index % 3) * 0.04;
    final val = 0.95 - (index % 5) * 0.02;
    return HSVColor.fromAHSV(
      1,
      hue,
      sat.clamp(0.82, 0.98),
      val.clamp(0.86, 1.0),
    ).toColor();
  }
}
