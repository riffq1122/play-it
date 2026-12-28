import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Bahasa yang didukung oleh aplikasi PLAYiT.
enum AppLanguage {
  id(code: 'id', shortLabel: 'ID', displayName: 'Bahasa Indonesia'),
  en(code: 'en', shortLabel: 'EN', displayName: 'English');

  const AppLanguage({
    required this.code,
    required this.shortLabel,
    required this.displayName,
  });

  final String code;
  final String shortLabel;
  final String displayName;

  Locale get locale => Locale(code);

  /// Mengurai kode bahasa tersimpan (`'id'`, `'in'`, `'en'`) menjadi [AppLanguage].
  /// Mengembalikan `null` jika belum ada pilihan tersimpan.
  static AppLanguage? tryParse(String? rawCode) {
    if (rawCode == null || rawCode.trim().isEmpty) return null;
    final normalized = rawCode.trim().toLowerCase();
    if (normalized == 'id' || normalized == 'in' || normalized.startsWith('id_') || normalized.startsWith('id-')) {
      return AppLanguage.id;
    }
    if (normalized == 'en' || normalized.startsWith('en_') || normalized.startsWith('en-')) {
      return AppLanguage.en;
    }
    return null;
  }

  /// Menentukan bahasa aplikasi berdasarkan [Locale] sistem perangkat:
  /// Bahasa Indonesia (`id` / `in`) -> [AppLanguage.id], selain itu -> [AppLanguage.en].
  static AppLanguage fromSystemLocale(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    if (lang == 'id' || lang == 'in') {
      return AppLanguage.id;
    }
    return AppLanguage.en;
  }
}

/// Pengelola bahasa aktif global secara sinkron dan reaktif untuk seluruh modul string & data.
abstract final class AppLocale {
  static Locale Function()? _systemLocaleOverride;

  /// Mendeteksi bahasa perangkat saat ini (ID untuk Bahasa Indonesia, EN untuk lainnya).
  static AppLanguage detectSystemLanguage([Locale? overrideLocale]) {
    final locale =
        overrideLocale ??
        _systemLocaleOverride?.call() ??
        PlatformDispatcher.instance.locale;
    return AppLanguage.fromSystemLocale(locale);
  }

  /// Notifier reaktif bahasa aktif saat ini.
  static final ValueNotifier<AppLanguage> notifier = ValueNotifier<AppLanguage>(
    detectSystemLanguage(),
  );

  static AppLanguage get current => notifier.value;

  static bool get isEnglish => notifier.value == AppLanguage.en;

  static bool get isIndonesian => notifier.value == AppLanguage.id;

  /// Mengubah bahasa aktif aplikasi secara langsung.
  static void setLanguage(AppLanguage language) {
    if (notifier.value == language) return;
    notifier.value = language;
  }

  /// Menyinkronkan bahasa aktif ke bahasa sistem perangkat jika user belum memilih manual.
  static AppLanguage syncWithSystemLocale([Locale? overrideLocale]) {
    final detected = detectSystemLanguage(overrideLocale);
    setLanguage(detected);
    return detected;
  }

  /// Helper pengujian untuk menyimulasikan locale sistem perangkat.
  @visibleForTesting
  static void setSystemLocaleOverrideForTest(Locale Function()? provider) {
    _systemLocaleOverride = provider;
  }

  /// Memilih teks sesuai bahasa aktif saat ini.
  static String tr(String id, String en) =>
      notifier.value == AppLanguage.en ? en : id;
}
