import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'storage_service.dart';

class AudioService {
  bool _sound = true;
  bool _haptics = true;
  bool _hasVibrator = false;

  final StorageService _storage = StorageService();

  Future<void> load() async {
    _sound = await _storage.getSound();
    _haptics = await _storage.getHaptics();
    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (_) {
      _hasVibrator = false;
    }
  }

  bool get sound => _sound;
  bool get haptics => _haptics;

  Future<void> setSound(bool v) async {
    _sound = v;
    await _storage.setSound(v);
  }

  Future<void> setHaptics(bool v) async {
    _haptics = v;
    await _storage.setHaptics(v);
  }

  Future<void> tap() async {
    if (_sound) SystemSound.play(SystemSoundType.click);
    if (_haptics && _hasVibrator) {
      try { await Vibration.vibrate(duration: 15, amplitude: 60); } catch (_) {}
    } else if (_haptics) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> place() async {
    if (_sound) SystemSound.play(SystemSoundType.click);
    if (_haptics && _hasVibrator) {
      try { await Vibration.vibrate(duration: 30, amplitude: 100); } catch (_) {}
    } else if (_haptics) {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> clearLine() async {
    if (_sound) SystemSound.play(SystemSoundType.alert);
    if (_haptics && _hasVibrator) {
      try {
        await Vibration.vibrate(pattern: [0, 40, 30, 60], intensities: [0, 150, 0, 200]);
      } catch (_) {}
    } else if (_haptics) {
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> bigCombo() async {
    if (_sound) {
      SystemSound.play(SystemSoundType.alert);
      Future.delayed(const Duration(milliseconds: 100), () => SystemSound.play(SystemSoundType.alert));
    }
    if (_haptics && _hasVibrator) {
      try {
        await Vibration.vibrate(pattern: [0, 80, 50, 80, 50, 120], intensities: [0, 200, 0, 200, 0, 255]);
      } catch (_) {}
    } else if (_haptics) {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> victory() async {
    if (_sound) {
      SystemSound.play(SystemSoundType.alert);
      Future.delayed(const Duration(milliseconds: 200), () => SystemSound.play(SystemSoundType.alert));
      Future.delayed(const Duration(milliseconds: 400), () => SystemSound.play(SystemSoundType.alert));
    }
    if (_haptics) HapticFeedback.heavyImpact();
  }

  Future<void> gameOver() async {
    if (_sound) SystemSound.play(SystemSoundType.alert);
    if (_haptics && _hasVibrator) {
      try {
        await Vibration.vibrate(pattern: [0, 200, 100, 400], intensities: [0, 255, 0, 200]);
      } catch (_) {}
    } else if (_haptics) {
      HapticFeedback.heavyImpact();
    }
  }
}
