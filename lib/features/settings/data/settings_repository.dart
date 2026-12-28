import 'dart:convert';
import 'dart:io';

/// Data pengaturan aplikasi yang disimpan secara lokal.
class AppSettingsData {
  const AppSettingsData({
    this.hapticsEnabled = true,
    this.soundEnabled = true,
    this.reduceMotion = false,
    this.languageCode,
  });

  factory AppSettingsData.fromJson(Map<String, dynamic> json) {
    final rawLang = json['languageCode'];
    return AppSettingsData(
      hapticsEnabled: json['hapticsEnabled'] is bool
          ? json['hapticsEnabled'] as bool
          : true,
      soundEnabled: json['soundEnabled'] is bool
          ? json['soundEnabled'] as bool
          : true,
      reduceMotion: json['reduceMotion'] is bool
          ? json['reduceMotion'] as bool
          : false,
      languageCode: rawLang is String && rawLang.trim().isNotEmpty
          ? rawLang.trim()
          : null,
    );
  }

  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool reduceMotion;

  /// Kode bahasa pilihan pengguna (`'id'` atau `'en'`).
  /// Bernilai `null` jika mengikuti bahasa sistem perangkat secara otomatis.
  final String? languageCode;

  AppSettingsData copyWith({
    bool? hapticsEnabled,
    bool? soundEnabled,
    bool? reduceMotion,
    String? languageCode,
    bool clearLanguageCode = false,
  }) {
    return AppSettingsData(
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      languageCode: clearLanguageCode
          ? null
          : (languageCode ?? this.languageCode),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'hapticsEnabled': hapticsEnabled,
    'soundEnabled': soundEnabled,
    'reduceMotion': reduceMotion,
    if (languageCode != null) 'languageCode': languageCode,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettingsData &&
        other.hapticsEnabled == hapticsEnabled &&
        other.soundEnabled == soundEnabled &&
        other.reduceMotion == reduceMotion &&
        other.languageCode == languageCode;
  }

  @override
  int get hashCode => Object.hash(
    hapticsEnabled,
    soundEnabled,
    reduceMotion,
    languageCode,
  );
}

/// Repositori lokal untuk memuat dan menyimpan pengaturan aplikasi.
class SettingsRepository {
  SettingsRepository({this.customFile});

  static const String fileName = 'play_it_settings.json';

  static Map<String, String>? _mockStorage;

  /// Mengaktifkan penyimpanan mock di memori untuk pengujian unit/widget.
  static void setMockInitialValues([Map<String, String>? values]) {
    _mockStorage = values != null ? Map<String, String>.of(values) : null;
  }

  final File? customFile;

  File _resolveFile() {
    if (customFile != null) return customFile!;
    return File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName',
    );
  }

  Future<AppSettingsData> loadSettings() async {
    try {
      final String? raw;
      if (_mockStorage != null) {
        raw = _mockStorage![fileName];
      } else {
        final file = _resolveFile();
        if (!await file.exists()) return const AppSettingsData();
        raw = await file.readAsString();
      }

      if (raw == null || raw.isEmpty) {
        return const AppSettingsData();
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const AppSettingsData();
      }
      return AppSettingsData.fromJson(decoded);
    } catch (_) {
      return const AppSettingsData();
    }
  }

  Future<void> saveSettings(AppSettingsData settings) async {
    try {
      final encoded = jsonEncode(settings.toJson());
      if (_mockStorage != null) {
        _mockStorage![fileName] = encoded;
        return;
      }
      final file = _resolveFile();
      await file.writeAsString(encoded, flush: true);
    } catch (_) {
      // Abaikan kesalahan I/O pada lingkungan terbatas
    }
  }
}
