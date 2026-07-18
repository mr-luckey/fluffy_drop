import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/settings/data/settings_local_datasource.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.music,
    required this.sfx,
    required this.haptics,
  });

  final bool music;
  final bool sfx;
  final bool haptics;

  SettingsState copyWith({bool? music, bool? sfx, bool? haptics}) {
    return SettingsState(
      music: music ?? this.music,
      sfx: sfx ?? this.sfx,
      haptics: haptics ?? this.haptics,
    );
  }

  @override
  List<Object?> get props => [music, sfx, haptics];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._datasource)
      : super(const SettingsState(music: true, sfx: true, haptics: true));

  final SettingsLocalDatasource _datasource;

  void load() {
    emit(
      SettingsState(
        music: _datasource.musicEnabled,
        sfx: _datasource.sfxEnabled,
        haptics: _datasource.hapticsEnabled,
      ),
    );
  }

  Future<void> setMusic(bool value) async {
    await _datasource.setMusic(value);
    emit(state.copyWith(music: value));
  }

  Future<void> setSfx(bool value) async {
    await _datasource.setSfx(value);
    emit(state.copyWith(sfx: value));
  }

  Future<void> setHaptics(bool value) async {
    await _datasource.setHaptics(value);
    emit(state.copyWith(haptics: value));
  }
}
