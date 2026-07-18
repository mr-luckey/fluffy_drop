import 'dart:math' as math;

import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SpinWheel extends StatelessWidget {
  const SpinWheel({super.key, this.highlightIndex});

  final int? highlightIndex;

  static const _labels = [
    'Magnet',
    'Claw',
    '100',
    'x2',
    'Hat',
    '15m',
  ];

  static const _segmentColors = [
    Color(0xFFFF5AA5),
    Color(0xFF3BA3FF),
    Color(0xFFFFD400),
    Color(0xFF5ED66A),
    Color(0xFF9B6BFF),
    Color(0xFFFF9A3D),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 720.w,
      height: 720.w,
      child: CustomPaint(
        painter: _SpinWheelPainter(
          labels: _labels,
          segmentColors: _segmentColors,
          highlightIndex: highlightIndex,
          textColor: context.colors.textWhite,
          rimColor: context.colors.bannerYellowStroke,
        ),
      ),
    );
  }
}

class _SpinWheelPainter extends CustomPainter {
  const _SpinWheelPainter({
    required this.labels,
    required this.segmentColors,
    required this.textColor,
    required this.rimColor,
    this.highlightIndex,
  });

  final List<String> labels;
  final List<Color> segmentColors;
  final Color textColor;
  final Color rimColor;
  final int? highlightIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const segmentCount = 6;
    const sweep = 2 * math.pi / segmentCount;
    const startAngle = -math.pi / 2 - sweep / 2;

    for (var i = 0; i < segmentCount; i++) {
      final paint = Paint()
        ..color = segmentColors[i % segmentColors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 8),
        startAngle + sweep * i,
        sweep,
        true,
        paint,
      );

      final labelAngle = startAngle + sweep * i + sweep / 2;
      final labelRadius = radius * 0.62;
      final labelOffset = Offset(
        center.dx + labelRadius * math.cos(labelAngle),
        center.dy + labelRadius * math.sin(labelAngle),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: textColor,
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            fontSize: 36.sp,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(labelOffset.dx, labelOffset.dy);
      canvas.rotate(labelAngle + math.pi / 2);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }

    final rimPaint = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(center, radius - 4, rimPaint);

    final hubPaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, 36, hubPaint);

    if (highlightIndex != null) {
      final highlightPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 16),
        startAngle + sweep * highlightIndex!,
        sweep,
        true,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter oldDelegate) {
    return oldDelegate.highlightIndex != highlightIndex;
  }
}
