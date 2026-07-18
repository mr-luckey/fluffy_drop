import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/features/boosters/presentation/cubit/booster_cubit.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Floating chip HUD stuck over the full-screen board (top bar only).
class FloatingGameHud extends StatelessWidget {
  const FloatingGameHud({
    super.key,
    required this.levelId,
    required this.onPause,
    required this.onHint,
    required this.onMagnet,
    required this.onClaw,
  });

  final int levelId;
  final VoidCallback onPause;
  final VoidCallback onHint;
  final VoidCallback onMagnet;
  final VoidCallback onClaw;

  @override
  Widget build(BuildContext context) {
    // Positioned so the Stack does not stretch this into full-screen height.
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              HudChip(onTap: onPause, child: const _PauseGlyph()),
              SizedBox(width: 8.w),
              HudChip(
                onTap: onHint,
                child: Text(
                  '?',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w700,
                    fontSize: 34.sp,
                    color: context.colors.bannerBlue,
                    decoration: TextDecoration.none,
                    height: 1,
                  ),
                ),
              ),
              const Spacer(),
              HudChip(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  'Lv. $levelId',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w700,
                    fontSize: 26.sp,
                    color: context.colors.bannerBlue,
                    decoration: TextDecoration.none,
                    height: 1,
                  ),
                ),
              ),
              const Spacer(),
              FloatingBoosterTray(onMagnet: onMagnet, onClaw: onClaw),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept for any older references; prefer [FloatingGameHud].
class GameHud extends StatelessWidget {
  const GameHud({
    super.key,
    required this.levelId,
    required this.onPause,
    required this.onHint,
    required this.onMagnet,
    required this.onClaw,
  });

  final int levelId;
  final VoidCallback onPause;
  final VoidCallback onHint;
  final VoidCallback onMagnet;
  final VoidCallback onClaw;

  @override
  Widget build(BuildContext context) {
    return FloatingGameHud(
      levelId: levelId,
      onPause: onPause,
      onHint: onHint,
      onMagnet: onMagnet,
      onClaw: onClaw,
    );
  }
}

class HudChip extends StatelessWidget {
  const HudChip({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = 64.w;

    // Fixed height chip — never expand to Row/Stack max height.
    final chip = SizedBox(
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.panelLight.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: colors.bannerYellowStroke.withValues(alpha: 0.85),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.bgLabDeep.withValues(alpha: 0.22),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: 14.w),
          child: Center(child: child),
        ),
      ),
    );

    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}

class _PauseGlyph extends StatelessWidget {
  const _PauseGlyph();

  @override
  Widget build(BuildContext context) {
    return Image(
      image: Assets.images.ui.iconPause.provider(),
      width: 32.w,
      height: 32.w,
    );
  }
}

class FloatingBoosterTray extends StatelessWidget {
  const FloatingBoosterTray({
    super.key,
    required this.onMagnet,
    required this.onClaw,
  });

  final VoidCallback onMagnet;
  final VoidCallback onClaw;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BoosterCubit, BoosterState>(
      builder: (context, state) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BoosterChip(
              asset: Assets.images.ui.iconMagnet,
              count: state.magnetCount,
              unlocked: state.magnetUnlocked,
              onTap: onMagnet,
            ),
            SizedBox(width: 8.w),
            _BoosterChip(
              asset: Assets.images.ui.iconClaw,
              count: state.clawCount,
              unlocked: state.clawUnlocked,
              onTap: onClaw,
            ),
          ],
        );
      },
    );
  }
}

class _BoosterChip extends StatelessWidget {
  const _BoosterChip({
    required this.asset,
    required this.count,
    required this.unlocked,
    required this.onTap,
  });

  final AssetGenImage asset;
  final int count;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Opacity(
      opacity: unlocked ? 1 : 0.45,
      child: GestureDetector(
        onTap: unlocked && count > 0 ? onTap : null,
        child: HudChip(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: SizedBox(
            width: 40.w,
            height: 40.w,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Image(image: asset.provider(), width: 32.w, height: 32.w),
                Positioned(
                  right: -8,
                  top: -8,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    decoration: BoxDecoration(
                      color: colors.bannerBlue,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16.sp,
                        color: colors.textWhite,
                        decoration: TextDecoration.none,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HintButton extends StatelessWidget {
  const HintButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return HudChip(
      onTap: onPressed,
      child: Text(
        '?',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.w700,
          fontSize: 34.sp,
          color: context.colors.bannerBlue,
          decoration: TextDecoration.none,
          height: 1,
        ),
      ),
    );
  }
}

class IconRoundPause extends StatelessWidget {
  const IconRoundPause({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return HudChip(onTap: onPressed, child: const _PauseGlyph());
  }
}

class BoosterTray extends StatelessWidget {
  const BoosterTray({
    super.key,
    required this.onMagnet,
    required this.onClaw,
  });

  final VoidCallback onMagnet;
  final VoidCallback onClaw;

  @override
  Widget build(BuildContext context) {
    return FloatingBoosterTray(onMagnet: onMagnet, onClaw: onClaw);
  }
}
