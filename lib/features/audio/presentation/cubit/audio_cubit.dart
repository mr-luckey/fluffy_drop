import 'package:equatable/equatable.dart';
import 'package:fluffy_drop/features/audio/data/audio_service.dart';
import 'package:fluffy_drop/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AudioState extends Equatable {
  const AudioState({this.bgmPlaying = false});

  final bool bgmPlaying;

  @override
  List<Object?> get props => [bgmPlaying];
}

class AudioCubit extends Cubit<AudioState> {
  AudioCubit(this._service, this._settingsCubit) : super(const AudioState());

  final AudioService _service;
  final SettingsCubit _settingsCubit;

  Future<void> startBgm() async {
    if (!_settingsCubit.state.music) return;
    await _service.playBgm();
    // playBgm is fail-soft; mark playing only if service thinks it started
    emit(AudioState(bgmPlaying: _settingsCubit.state.music));
  }

  Future<void> stopBgm() async {
    await _service.stopBgm();
    emit(const AudioState(bgmPlaying: false));
  }

  Future<void> tap() async {
    if (!_settingsCubit.state.sfx) return;
    await _service.playSfx(Assets.audio.sfxTap);
  }

  Future<void> absorb() async {
    if (!_settingsCubit.state.sfx) return;
    await _service.playSfx(Assets.audio.sfxAbsorb);
  }

  Future<void> clear() async {
    if (!_settingsCubit.state.sfx) return;
    await _service.playSfx(Assets.audio.sfxClear);
  }

  Future<void> win() async {
    if (!_settingsCubit.state.sfx) return;
    await _service.playSfx(Assets.audio.sfxWin);
  }
}
