import 'package:flutter/material.dart';
import 'package:fluffy_drop/core/theme/app_typography.dart';

class ResponsiveText extends StatelessWidget {
  const ResponsiveText(
    this.text, {
    super.key,
    this.size = 32,
    this.bold = false,
    this.color,
    this.textAlign,
  });

  final String text;
  final double size;
  final bool bold;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: bold
          ? AppTypography.title(color: color, size: size)
          : AppTypography.body(color: color, size: size),
    );
  }
}
