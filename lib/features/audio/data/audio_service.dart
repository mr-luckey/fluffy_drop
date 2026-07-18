import 'package:audioplayers/audioplayers.dart';
import 'package:fluffy_drop/gen/assets.gen.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  AudioService()
      : _bgm = AudioPlayer(),
        _sfx = AudioPlayer();

  final AudioPlayer _bgm;
  final AudioPlayer _sfx;
  bool _bgmStarted = false;

  String _path(String assetPath) =>
      assetPath.replaceFirst(RegExp(r'^assets/'), '');

  Future<void> playBgm() async {
    if (_bgmStarted) return;
    try {
      await _bgm.setReleaseMode(ReleaseMode.loop);
      await _bgm.setVolume(0.35);
      await _bgm.play(AssetSource(_path(Assets.audio.bgmMain)));
      _bgmStarted = true;
    } catch (e, st) {
      debugPrint('BGM failed (ignored): $e\n$st');
      _bgmStarted = false;
    }
  }

  Future<void> stopBgm() async {
    try {
      await _bgm.stop();
    } catch (_) {}
    _bgmStarted = false;
  }

  Future<void> playSfx(String assetPath) async {
    try {
      await _sfx.stop();
      await _sfx.setVolume(0.85);
      await _sfx.play(AssetSource(_path(assetPath)));
    } catch (e, st) {
      debugPrint('SFX failed (ignored): $e\n$st');
    }
  }

  Future<void> dispose() async {
    await _bgm.dispose();
    await _sfx.dispose();
  }
}
