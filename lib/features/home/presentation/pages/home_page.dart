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
                      horizontal: 32.w,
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
                          SizedBox(height: 24.h),
                          const LogoComposite(scale: 0.68),
                          SizedBox(height: 4.h),
                          const FluffyMascot(
                            colorName: 'yellow',
                            pose: FluffyPose.wave,
                            size: 110,
                          ),
                          SizedBox(height: 20.h),
                          PrimaryCtaButton(
                            label: state.hasSavedMoves
                                ? 'RESUME Lv.${state.resumeLevelId}'
                                : 'PLAY',
                            height: 108,
                            onPressed: () {
                              getIt<AudioCubit>().tap();
                              context.push(
                                AppRoutes.playPath(state.resumeLevelId),
                              );
                            },
                          ),
                          SizedBox(height: 16.h),
                          _HomeSecondaryButton(
                            label: 'LEVELS',
                            height: 88,
                            onPressed: () {
                              getIt<AudioCubit>().tap();
                              context.push(AppRoutes.levels);
                            },
                          ),
                          SizedBox(height: 20.h),
                          Row(
                            children: [
                              Expanded(
                                child: _HomeNavButton(
                                  label: 'Shop',
                                  onPressed: () {
                                    getIt<AudioCubit>().tap();
                                    context.push(AppRoutes.shop);
                                  },
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: _HomeNavButton(
                                  label: 'Events',
                                  onPressed: () {
                                    getIt<AudioCubit>().tap();
                                    context.push(AppRoutes.events);
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 32.h),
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

class _HomeSecondaryButton extends StatelessWidget {
  const _HomeSecondaryButton({
    required this.label,
    required this.height,
    required this.onPressed,
  });

  final String label;
  final double height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: height.h,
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

class _HomeNavButton extends StatelessWidget {
  const _HomeNavButton({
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
        height: 84.h,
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
            fontSize: 36.sp,
            color: colors.bannerBlue,
            decoration: TextDecoration.none,
            decorationThickness: 0,
          ),
        ),
      ),
    );
  }
}
