import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/events/presentation/cubit/spin_cubit.dart';
import 'package:fluffy_drop/features/events/presentation/widgets/spin_wheel.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SpinWheelPage extends StatelessWidget {
  const SpinWheelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SpinCubit>(),
      child: BlocListener<SpinCubit, SpinState>(
        listenWhen: (previous, current) =>
            !current.spinning &&
            current.lastReward != null &&
            (previous.lastReward != current.lastReward ||
                previous.spinning != current.spinning),
        listener: (context, state) {
          final reward = state.lastReward;
          if (reward == null) return;
          _showRewardDialog(context, reward);
        },
        child: const _SpinWheelBody(),
      ),
    );
  }

  void _showRewardDialog(BuildContext context, SpinReward reward) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('You won!'),
        content: Text(_rewardLabel(reward)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Nice!'),
          ),
        ],
      ),
    );
  }

  String _rewardLabel(SpinReward reward) {
    switch (reward) {
      case SpinReward.magnet:
        return 'Magnet booster +1';
      case SpinReward.claw:
        return 'Claw booster +1';
      case SpinReward.coins:
        return '+100 coins';
      case SpinReward.x2:
        return '+50 coins (x2 bonus)';
      case SpinReward.hat:
        return 'Spin ticket +1';
      case SpinReward.minutes15:
        return '15 minutes unlimited play (stub)';
    }
  }
}

class _SpinWheelBody extends StatelessWidget {
  const _SpinWheelBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppScaffoldBg(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(40.w, 8.h, 40.w, 0),
              child: Row(
                children: [
                  _BackButton(onPressed: () => context.pop()),
                  Expanded(
                    child: Text(
                      'Lucky Spin',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 56.sp,
                        color: colors.textWhite,
                      ),
                    ),
                  ),
                  SizedBox(width: 88.w),
                ],
              ),
            ),
            SizedBox(height: 80.h),
            Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                BlocBuilder<SpinCubit, SpinState>(
                  builder: (context, state) {
                    final highlightIndex = state.lastReward == null
                        ? null
                        : SpinCubit.rewards.indexOf(state.lastReward!);
                    return SpinWheel(highlightIndex: highlightIndex);
                  },
                ),
                Positioned(
                  top: -24.h,
                  child: CustomPaint(
                    size: Size(48.w, 40.h),
                    painter: _PointerPainter(color: colors.bannerYellowStroke),
                  ),
                ),
              ],
            ),
            SizedBox(height: 48.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 130.w),
              child: BlocBuilder<SpinCubit, SpinState>(
                builder: (context, state) {
                  return PrimaryCtaButton(
                    label: state.spinning ? 'SPINNING...' : 'SPIN',
                    onPressed: state.spinning
                        ? null
                        : () => context.read<SpinCubit>().spin(),
                  );
                },
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              '1 ticket or ${AppConstants.spinCostCoins} coins',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w500,
                fontSize: 28.sp,
                color: colors.panelLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 88.w,
        height: 88.w,
        decoration: BoxDecoration(
          color: colors.panelLight.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.arrow_back_ios_new,
          size: 36.sp,
          color: colors.bgLabDeep,
        ),
      ),
    );
  }
}
