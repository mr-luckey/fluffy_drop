import 'package:fluffy_drop/core/router/app_routes.dart';
import 'package:fluffy_drop/core/widgets/app_scaffold_bg.dart';
import 'package:fluffy_drop/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:fluffy_drop/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:fluffy_drop/features/splash/presentation/widgets/splash_loading_bar.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SplashCubit>()..initialize(),
      child: BlocListener<SplashCubit, SplashState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == SplashStatus.ready) {
            getIt<AudioCubit>().startBgm();
            context.go(AppRoutes.home);
          }
        },
        child: const _SplashBody(),
      ),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody();

  @override
  Widget build(BuildContext context) {
    return AppScaffoldBg(
      child: Stack(
        children: [
          Positioned(
            top: 280.h,
            left: 0,
            right: 0,
            child: const Center(child: LogoComposite(scale: 0.85)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 1700.h,
            child: const Center(child: SplashLoadingBar()),
          ),
        ],
      ),
    );
  }
}
