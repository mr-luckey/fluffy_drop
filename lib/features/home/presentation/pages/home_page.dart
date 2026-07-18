import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:fluffy_drop/features/home/presentation/cubit/home_cubit.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<HomeCubit>()..refresh(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return AppScaffoldBg(
      child: SafeArea(
        child: BlocListener<ProgressCubit, ProgressState>(
          listener: (context, _) => context.read<HomeCubit>().refresh(),
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 28.w,
                      vertical: 8.h,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 16.h,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconRoundButton(
                                asset: Assets.images.ui.iconSettings,
                                onPressed: () {
                                  getIt<AudioCubit>().tap();
                                  context.push(AppRoutes.settings);
                                },
                              ),
                              const Spacer(),
                              Flexible(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: CoinChip(coins: state.coins),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          const LogoComposite(scale: 0.72),
                          SizedBox(height: 8.h),
                          // Mascot parade — replaces the muddy BG circle strip.
                          SizedBox(
                            height: 120.h,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  left: 24.w,
                                  bottom: 8.h,
                                  child: const FluffyMascot(
                                    colorName: 'pink',
                                    pose: FluffyPose.idle,
                                    size: 72,
                                  ),
                                ),
                                Positioned(
                                  right: 24.w,
                                  bottom: 8.h,
                                  child: const FluffyMascot(
                                    colorName: 'blue',
                                    pose: FluffyPose.idle,
                                    size: 72,
                                  ),
                                ),
                                const FluffyMascot(
                                  colorName: 'yellow',
                                  pose: FluffyPose.wave,
                                  size: 118,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          PrimaryCtaButton(
                            label: state.hasSavedMoves
                                ? 'RESUME  Lv.${state.resumeLevelId}'
                                : 'PLAY',
                            height: 112,
                            onPressed: () {
                              getIt<AudioCubit>().tap();
                              context.push(
                                AppRoutes.playPath(state.resumeLevelId),
                              );
                            },
                          ),
                          SizedBox(height: 14.h),
                          SecondaryCtaButton(
                            label: 'LEVELS',
                            onPressed: () {
                              getIt<AudioCubit>().tap();
                              context.push(AppRoutes.levels);
                            },
                          ),
                          SizedBox(height: 18.h),
                          Row(
                            children: [
                              Expanded(
                                child: _CandyNavButton(
                                  label: 'Shop',
                                  accent: context.colors.coinGold,
                                  onPressed: () {
                                    getIt<AudioCubit>().tap();
                                    context.push(AppRoutes.shop);
                                  },
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: _CandyNavButton(
                                  label: 'Events',
                                  accent: context.colors.fluffyPink,
                                  onPressed: () {
                                    getIt<AudioCubit>().tap();
                                    context.push(AppRoutes.events);
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 28.h),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CandyNavButton extends StatelessWidget {
  const _CandyNavButton({
    required this.label,
    required this.accent,
    required this.onPressed,
  });

  final String label;
  final Color accent;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 88.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF3F8FF)],
          ),
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(color: accent, width: 3.5),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.35),
              blurRadius: 0,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
            fontSize: 34.sp,
            color: context.colors.bgLabDeep,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
