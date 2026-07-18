import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy.dart';
import 'package:fluffy_drop/features/gameplay/presentation/fluffy_color_paint.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';

/// Fluffy cartoon — sprite art with transparent background.
class FluffyToken extends StatelessWidget {
  const FluffyToken({
    super.key,
    required this.fluffy,
    required this.size,
  });

  final Fluffy fluffy;
  final double size;

  static final _bases = <AssetGenImage>[
    Assets.images.characters.fluffyYellowIdle,
    Assets.images.characters.fluffyPinkIdle,
    Assets.images.characters.fluffyBlueIdle,
    Assets.images.characters.fluffyGreenIdle,
    Assets.images.characters.fluffyPurpleIdle,
    Assets.images.characters.fluffyRedIdle,
    Assets.images.characters.fluffyOrangeIdle,
    Assets.images.characters.fluffyWhiteIdle,
    Assets.images.characters.fluffyCyanIdle,
  ];

  @override
  Widget build(BuildContext context) {
    final idx = fluffy.color.index;
    final base = _bases[idx % _bases.length];
    final image = Image(
      image: base.provider(),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      gaplessPlayback: true,
      errorBuilder: (_, error, stack) => _CartoonFallback(
        color: fluffy.color.paint,
        size: size,
      ),
    );

    if (idx < _bases.length) {
      return SizedBox(width: size, height: size, child: image);
    }

    // Extra colors: keep cartoon body, shift hue via color matrix-ish tint.
    return SizedBox(
      width: size,
      height: size,
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(_tintMatrix(fluffy.color.paint)),
        child: image,
      ),
    );
  }

  /// Mild saturation boost toward [tint] without crushing face whites.
  static List<double> _tintMatrix(Color tint) {
    final r = tint.r;
    final g = tint.g;
    final b = tint.b;
    const a = 0.55; // blend toward tint
    const k = 1 - a;
    return <double>[
      k + a * r, a * r, a * r, 0, 0,
      a * g, k + a * g, a * g, 0, 0,
      a * b, a * b, k + a * b, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

class _CartoonFallback extends StatelessWidget {
  const _CartoonFallback({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FluffyCartoonPainter(color),
    );
  }
}

class _FluffyCartoonPainter extends CustomPainter {
  _FluffyCartoonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(s / 2, s / 2 + s * 0.04);
    final body = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.35),
        colors: [
          Color.lerp(color, Colors.white, 0.4)!,
          color,
          Color.lerp(color, Colors.black, 0.1)!,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: s * 0.42));
    canvas.drawCircle(c, s * 0.4, body);

    final ear = Paint()..color = Color.lerp(color, Colors.black, 0.08)!;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - s * 0.28, c.dy - s * 0.28),
        width: s * 0.22,
        height: s * 0.28,
      ),
      ear,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + s * 0.28, c.dy - s * 0.28),
        width: s * 0.22,
        height: s * 0.28,
      ),
      ear,
    );

    final eyeWhite = Paint()..color = Colors.white;
    final pupil = Paint()..color = const Color(0xFF1A1A1A);
    final eyeY = c.dy - s * 0.05;
    canvas.drawCircle(Offset(c.dx - s * 0.12, eyeY), s * 0.09, eyeWhite);
    canvas.drawCircle(Offset(c.dx + s * 0.12, eyeY), s * 0.09, eyeWhite);
    canvas.drawCircle(Offset(c.dx - s * 0.1, eyeY), s * 0.045, pupil);
    canvas.drawCircle(Offset(c.dx + s * 0.14, eyeY), s * 0.045, pupil);

    final smile = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + s * 0.08),
        width: s * 0.28,
        height: s * 0.2,
      ),
      0.15,
      2.8,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(covariant _FluffyCartoonPainter old) => old.color != color;
}
