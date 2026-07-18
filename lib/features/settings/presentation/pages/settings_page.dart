import 'package:fluffy_drop/core/extensions/context_extensions.dart';
import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<SettingsCubit>(),
      child: const _SettingsBody(),
    );
  }
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    // Material is required for Switch / InkWell under AppScaffoldBg (Stack).
    return AppScaffoldBg(
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 16.h),
                child: Row(
                  children: [
                    _BackButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(AppRoutes.home);
                        }
                      },
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 48.sp,
                          color: colors.textWhite,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, state) {
                    return ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 8.h,
                      ),
                      children: [
                        _SettingsSwitchRow(
                          label: 'Music',
                          value: state.music,
                          onChanged: (v) =>
                              context.read<SettingsCubit>().setMusic(v),
                        ),
                        SizedBox(height: 12.h),
                        _SettingsSwitchRow(
                          label: 'SFX',
                          value: state.sfx,
                          onChanged: (v) =>
                              context.read<SettingsCubit>().setSfx(v),
                        ),
                        SizedBox(height: 12.h),
                        _SettingsSwitchRow(
                          label: 'Haptics',
                          value: state.haptics,
                          onChanged: (v) =>
                              context.read<SettingsCubit>().setHaptics(v),
                        ),
                        SizedBox(height: 24.h),
                        Divider(
                          color: colors.panelLight.withValues(alpha: 0.4),
                        ),
                        SizedBox(height: 12.h),
                        _SettingsTile(
                          label: 'Credits',
                          onTap: () => _showCreditsDialog(context),
                        ),
                        SizedBox(height: 12.h),
                        _SettingsTile(
                          label: 'Reset Progress',
                          destructive: true,
                          onTap: () => _showResetDialog(context),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreditsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Credits'),
        content: const Text(
          'Fluffy Drop\n\nBuilt with Flutter.\nArt, design, and puzzle fun by the Fluffy team.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Progress?'),
        content: const Text(
          'This will erase all levels, coins, and boosters. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              getIt<ProgressCubit>().reset();
              Navigator.of(ctx).pop();
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: BoxConstraints(minHeight: 72.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.panelLight.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w600,
                fontSize: 32.sp,
                color: colors.bgLabDeep,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: colors.bannerBlue.withValues(alpha: 0.45),
            activeThumbColor: colors.bannerBlue,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.panelLight.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 72.h),
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w600,
              fontSize: 32.sp,
              color: destructive ? colors.fluffyRed : colors.bgLabDeep,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.panelLight.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 72.w,
          height: 72.w,
          child: Icon(
            Icons.arrow_back_ios_new,
            size: 28.sp,
            color: colors.bgLabDeep,
          ),
        ),
      ),
    );
  }
}
