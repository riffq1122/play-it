import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';

/// Mengelola preferensi bermain pengguna dan menyimpannya ke repositori lokal.
class SettingsController extends ChangeNotifier {
  SettingsController({
    SettingsRepository? repository,
    AppSettingsData initialSettings = const AppSettingsData(),
  }) : _repository = repository ?? SettingsRepository(),
       _settings = initialSettings;

  final SettingsRepository _repository;
  AppSettingsData _settings;

  bool get hapticsEnabled => _settings.hapticsEnabled;
  bool get soundEnabled => _settings.soundEnabled;
  bool get reduceMotion => _settings.reduceMotion;

  Future<void> load() async {
    _settings = await _repository.loadSettings();
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool value) async {
    if (_settings.hapticsEnabled == value) return;
    _settings = _settings.copyWith(hapticsEnabled: value);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setSoundEnabled(bool value) async {
    if (_settings.soundEnabled == value) return;
    _settings = _settings.copyWith(soundEnabled: value);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setReduceMotion(bool value) async {
    if (_settings.reduceMotion == value) return;
    _settings = _settings.copyWith(reduceMotion: value);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }
}
