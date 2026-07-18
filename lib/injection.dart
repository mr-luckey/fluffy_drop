import 'package:fluffy_drop/features/audio/data/audio_service.dart';
import 'package:fluffy_drop/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:fluffy_drop/features/boosters/presentation/cubit/booster_cubit.dart';
import 'package:fluffy_drop/features/events/presentation/cubit/events_cubit.dart';
import 'package:fluffy_drop/features/events/presentation/cubit/spin_cubit.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/game_session_datasource.dart';
import 'package:fluffy_drop/features/gameplay/data/datasources/level_local_datasource.dart';
import 'package:fluffy_drop/features/gameplay/data/repositories/level_repository_impl.dart';
import 'package:fluffy_drop/features/gameplay/domain/repositories/level_repository.dart';
import 'package:fluffy_drop/features/gameplay/domain/services/board_rules_engine.dart';
import 'package:fluffy_drop/features/home/presentation/cubit/home_cubit.dart';
import 'package:fluffy_drop/features/level_select/presentation/cubit/level_select_cubit.dart';
import 'package:fluffy_drop/features/progress/data/datasources/progress_local_datasource.dart';
import 'package:fluffy_drop/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:fluffy_drop/features/progress/domain/repositories/progress_repository.dart';
import 'package:fluffy_drop/features/progress/presentation/cubit/progress_cubit.dart';
import 'package:fluffy_drop/features/settings/data/settings_local_datasource.dart';
import 'package:fluffy_drop/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fluffy_drop/features/shop/data/purchase_repository_stub.dart';
import 'package:fluffy_drop/features/shop/domain/repositories/purchase_repository.dart';
import 'package:fluffy_drop/features/shop/presentation/cubit/shop_cubit.dart';
import 'package:fluffy_drop/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await getIt.reset();

  final progressDs = ProgressLocalDatasource();
  final settingsDs = SettingsLocalDatasource();
  final sessionDs = GameSessionDatasource();

  await progressDs.init();
  await settingsDs.init();
  await sessionDs.init();

  getIt
    ..registerSingleton<ProgressLocalDatasource>(progressDs)
    ..registerSingleton<SettingsLocalDatasource>(settingsDs)
    ..registerSingleton<GameSessionDatasource>(sessionDs)
    ..registerSingleton<LevelLocalDatasource>(LevelLocalDatasource())
    ..registerSingleton<LevelRepository>(
      LevelRepositoryImpl(getIt<LevelLocalDatasource>()),
    )
    ..registerSingleton<ProgressRepository>(
      ProgressRepositoryImpl(progressDs),
    )
    ..registerSingleton<PurchaseRepository>(PurchaseRepositoryStub())
    ..registerSingleton<BoardRulesEngine>(const BoardRulesEngine())
    ..registerSingleton<AudioService>(AudioService())
    ..registerLazySingleton<ProgressCubit>(
      () => ProgressCubit(getIt<ProgressRepository>()),
    )
    ..registerLazySingleton<SettingsCubit>(
      () => SettingsCubit(settingsDs)..load(),
    )
    ..registerLazySingleton<AudioCubit>(
      () => AudioCubit(getIt<AudioService>(), getIt<SettingsCubit>()),
    )
    ..registerFactory<SplashCubit>(
      () => SplashCubit(
        progressDatasource: progressDs,
        settingsDatasource: settingsDs,
      ),
    )
    ..registerLazySingleton<HomeCubit>(
      () => HomeCubit(getIt<ProgressCubit>(), getIt<GameSessionDatasource>()),
    )
    ..registerLazySingleton<LevelSelectCubit>(
      () => LevelSelectCubit(getIt<ProgressCubit>()),
    )
    ..registerLazySingleton<BoosterCubit>(
      () => BoosterCubit(getIt<ProgressCubit>()),
    )
    ..registerFactory<ShopCubit>(
      () => ShopCubit(
        getIt<PurchaseRepository>(),
        getIt<ProgressCubit>(),
      ),
    )
    ..registerFactory<EventsCubit>(EventsCubit.new)
    ..registerFactory<SpinCubit>(
      () => SpinCubit(getIt<ProgressCubit>()),
    );
}
