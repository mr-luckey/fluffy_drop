import 'package:fluffy_drop/features/gameplay/domain/entities/fluffy_color.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';

/// Tiny fluffy face for UI chrome (quota bar, chips) — same art as gameplay.
class FluffyFace extends StatelessWidget {
  const FluffyFace({
    super.key,
    required this.color,
    required this.size,
  });

  final FluffyColor color;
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
    final asset = _bases[color.index % _bases.length];
    return SizedBox(
      width: size,
      height: size,
      child: Image(
        image: asset.provider(),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
      ),
    );
  }
}
