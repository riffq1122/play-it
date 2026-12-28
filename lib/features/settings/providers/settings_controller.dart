import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../../core/strings/app_locale.dart';
import '../data/settings_repository.dart';

/// Mengelola preferensi bermain pengguna dan menyimpannya ke repositori lokal.
class SettingsController extends ChangeNotifier {
  SettingsController({
    SettingsRepository? repository,
    AppSettingsData initialSettings = const AppSettingsData(),
    this.systemLocale,
  }) : _repository = repository ?? SettingsRepository(),
       _settings = initialSettings {
    _syncGlobalLocale();
  }

  final SettingsRepository _repository;
  final Locale? systemLocale;
  AppSettingsData _settings;

  bool get hapticsEnabled => _settings.hapticsEnabled;
  bool get soundEnabled => _settings.soundEnabled;
  bool get reduceMotion => _settings.reduceMotion;

  /// Apakah pengguna sudah pernah memilih bahasa secara eksplisit.
  bool get hasExplicitLanguage =>
      AppLanguage.tryParse(_settings.languageCode) != null;

  /// Bahasa aktif saat ini (pilihan tersimpan atau deteksi otomatis perangkat).
  AppLanguage get language =>
      AppLanguage.tryParse(_settings.languageCode) ??
      AppLocale.detectSystemLanguage(systemLocale);

  void _syncGlobalLocale() {
    AppLocale.setLanguage(language);
  }

  Future<void> load() async {
    _settings = await _repository.loadSettings();
    _syncGlobalLocale();
    notifyListeners();
  }

  /// Dipanggil apabila bahasa sistem perangkat berubah dan pengguna belum mengunci pilihan manual.
  void handleSystemLocaleChanged([Locale? newLocale]) {
    if (hasExplicitLanguage) return;
    final detected = AppLocale.detectSystemLanguage(newLocale ?? systemLocale);
    if (AppLocale.current != detected) {
      AppLocale.setLanguage(detected);
      notifyListeners();
    }
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (_settings.languageCode == value.code && AppLocale.current == value) {
      return;
    }
    _settings = _settings.copyWith(languageCode: value.code);
    AppLocale.setLanguage(value);
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> toggleLanguage() {
    final next = language == AppLanguage.id ? AppLanguage.en : AppLanguage.id;
    return setLanguage(next);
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
