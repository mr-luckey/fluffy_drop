import 'package:fluffy_drop/core/router/app_router.dart';
import 'package:fluffy_drop/core/theme/app_theme.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fluffy_drop/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FluffyDropApp extends StatelessWidget {
  const FluffyDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter();
    return ScreenUtilInit(
      designSize: const Size(1080, 1920),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<ProgressCubit>()..load()),
            BlocProvider.value(value: getIt<SettingsCubit>()),
          ],
          child: MaterialApp.router(
            title: 'Fluffy Drop',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: router,
          ),
        );
      },
    );
  }
}
