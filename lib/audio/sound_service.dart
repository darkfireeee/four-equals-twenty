import 'package:flutter/services.dart';

enum SoundEffect {
  button('button'),
  pickup('pickup'),
  drop('drop'),
  remove('remove'),
  wrong('wrong'),
  win('win');

  final String key;
  const SoundEffect(this.key);
}

class SoundService {
  static const MethodChannel _channel =
      MethodChannel('app.fourequalstwenty/audio');

  Future<void> configure({
    required bool sfxEnabled,
    required bool musicEnabled,
  }) async {
    try {
      await _channel.invokeMethod<void>('configure', {
        'sfxEnabled': sfxEnabled,
        'musicEnabled': musicEnabled,
      });
    } on MissingPluginException {
      // Gracefully ignored in headless widget tests or non-Android platforms.
    } catch (_) {}
  }

  Future<void> playSfx(SoundEffect effect) async {
    try {
      await _channel.invokeMethod<void>('playSfx', {'name': effect.key});
    } on MissingPluginException {
      // Gracefully ignored in headless widget tests.
    } catch (_) {}
  }

  Future<void> setSfxEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setSfxEnabled', {'enabled': enabled});
    } on MissingPluginException {
      // Ignored in tests.
    } catch (_) {}
  }

  Future<void> setMusicEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setMusicEnabled', {'enabled': enabled});
    } on MissingPluginException {
      // Ignored in tests.
    } catch (_) {}
  }
}
