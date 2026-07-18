import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppScaffoldBg extends StatelessWidget {
  const AppScaffoldBg({
    super.key,
    required this.child,
    this.dim = false,
    this.useRoomBlur = false,
  });

  final Widget child;
  final bool dim;
  final bool useRoomBlur;

  @override
  Widget build(BuildContext context) {
    final bg = useRoomBlur
        ? Assets.images.backgrounds.bgRoomBlur
        : Assets.images.backgrounds.bgLab;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image(image: bg.provider(), fit: BoxFit.cover),
        ),
        if (dim)
          Positioned.fill(
            child: ColoredBox(
              color: context.colors.bgLabDeep.withValues(alpha: 0.55),
            ),
          ),
        child,
      ],
    );
  }
}

class CoinChip extends StatelessWidget {
  const CoinChip({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 72.h,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: colors.panelLight.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(36.r),
        border: Border.all(color: colors.coinGold, width: 3),
        boxShadow: [
          BoxShadow(
            color: colors.bgLabDeep.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image(
            image: Assets.images.ui.coin.provider(),
            width: 48.w,
            height: 48.w,
          ),
          SizedBox(width: 12.w),
          Text(
            '$coins',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
              fontSize: 36.sp,
              color: colors.bgLabDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryCtaButton extends StatelessWidget {
  const PrimaryCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: (height ?? 120).h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(colors.bannerBlue, Colors.white, 0.15)!,
              colors.bannerBlue,
              Color.lerp(colors.bannerBlue, Colors.black, 0.12)!,
            ],
          ),
          borderRadius: BorderRadius.circular(60.r),
          border: Border.all(color: colors.bannerYellowStroke, width: 6),
          boxShadow: [
            BoxShadow(
              color: colors.bgLabDeep.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            fontSize: 56.sp,
            color: colors.textWhite,
            decoration: TextDecoration.none,
            decorationThickness: 0,
            shadows: const [
              Shadow(offset: Offset(0, 2), blurRadius: 0, color: Colors.black26),
            ],
          ),
        ),
      ),
    );
  }
}

class SecondaryCtaButton extends StatelessWidget {
  const SecondaryCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 96.h,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.panelLight,
          borderRadius: BorderRadius.circular(48.r),
          border: Border.all(color: colors.bannerBlue, width: 4),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            fontSize: 40.sp,
            color: colors.bannerBlue,
            decoration: TextDecoration.none,
            decorationThickness: 0,
          ),
        ),
      ),
    );
  }
}

class IconRoundButton extends StatelessWidget {
  const IconRoundButton({
    super.key,
    required this.asset,
    required this.onPressed,
  });

  final AssetGenImage asset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 88.w,
        height: 88.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colors.bgLabDeep.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Image(image: asset.provider(), width: 88.w, height: 88.w),
      ),
    );
  }
}

enum FluffyPose { idle, wave, celebrate }

class FluffyMascot extends StatelessWidget {
  const FluffyMascot({
    super.key,
    required this.colorName,
    this.pose = FluffyPose.idle,
    this.size = 120,
  });

  final String colorName;
  final FluffyPose pose;
  final double size;

  AssetGenImage get _asset {
    final images = Assets.images.characters;
    switch (colorName) {
      case 'pink':
        return pose == FluffyPose.wave
            ? images.fluffyPinkWave
            : pose == FluffyPose.celebrate
                ? images.fluffyPinkCelebrate
                : images.fluffyPinkIdle;
      case 'blue':
        return pose == FluffyPose.wave
            ? images.fluffyBlueWave
            : pose == FluffyPose.celebrate
                ? images.fluffyBlueCelebrate
                : images.fluffyBlueIdle;
      case 'green':
        return pose == FluffyPose.wave
            ? images.fluffyGreenWave
            : pose == FluffyPose.celebrate
                ? images.fluffyGreenCelebrate
                : images.fluffyGreenIdle;
      case 'purple':
        return pose == FluffyPose.wave
            ? images.fluffyPurpleWave
            : pose == FluffyPose.celebrate
                ? images.fluffyPurpleCelebrate
                : images.fluffyPurpleIdle;
      case 'red':
        return pose == FluffyPose.wave
            ? images.fluffyRedWave
            : pose == FluffyPose.celebrate
                ? images.fluffyRedCelebrate
                : images.fluffyRedIdle;
      case 'orange':
        return pose == FluffyPose.wave
            ? images.fluffyOrangeWave
            : pose == FluffyPose.celebrate
                ? images.fluffyOrangeCelebrate
                : images.fluffyOrangeIdle;
      case 'white':
        return pose == FluffyPose.wave
            ? images.fluffyWhiteWave
            : pose == FluffyPose.celebrate
                ? images.fluffyWhiteCelebrate
                : images.fluffyWhiteIdle;
      case 'cyan':
        return pose == FluffyPose.wave
            ? images.fluffyCyanWave
            : pose == FluffyPose.celebrate
                ? images.fluffyCyanCelebrate
                : images.fluffyCyanIdle;
      default:
        return pose == FluffyPose.wave
            ? images.fluffyYellowWave
            : pose == FluffyPose.celebrate
                ? images.fluffyYellowCelebrate
                : images.fluffyYellowIdle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image(
      image: _asset.provider(),
      width: size.w,
      height: size.w,
      filterQuality: FilterQuality.high,
    );
  }
}

class PanelCard extends StatelessWidget {
  const PanelCard({
    super.key,
    required this.child,
    this.width,
    this.height,
  });

  final Widget child;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: width?.w,
      height: height?.h,
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: colors.panelLight,
        borderRadius: BorderRadius.circular(40.r),
        border: Border.all(color: colors.boardFrame, width: 4),
        boxShadow: [
          BoxShadow(
            color: colors.bgLabDeep.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class LogoComposite extends StatelessWidget {
  const LogoComposite({super.key, this.scale = 1.0});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width * 0.9;
        final width = (maxW * scale).clamp(200.0, 900.0);
        return Image(
          image: Assets.images.logo.logoFluffyDrop.provider(),
          width: width,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        );
      },
    );
  }
}

