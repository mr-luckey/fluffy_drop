import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/core/constants/app_constants.dart';
import 'package:fluffy_drop/features/progress/data/datasources/progress_local_datasource.dart';
import 'package:fluffy_drop/features/settings/data/settings_local_datasource.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SplashStatus { loading, ready }

class SplashState extends Equatable {
  const SplashState({this.status = SplashStatus.loading});

  final SplashStatus status;

  @override
  List<Object?> get props => [status];
}

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required ProgressLocalDatasource progressDatasource,
    required SettingsLocalDatasource settingsDatasource,
  })  : _progressDatasource = progressDatasource,
        _settingsDatasource = settingsDatasource,
        super(const SplashState());

  final ProgressLocalDatasource _progressDatasource;
  final SettingsLocalDatasource _settingsDatasource;

  Future<void> initialize() async {
    final started = DateTime.now();
    await _progressDatasource.init();
    await _settingsDatasource.init();
    final elapsed = DateTime.now().difference(started);
    final remaining = AppConstants.splashMinDuration - elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    emit(const SplashState(status: SplashStatus.ready));
  }
}
