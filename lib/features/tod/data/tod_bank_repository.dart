import 'dart:convert';
import 'dart:io';

import '../models/tod_card.dart';

class TodBankRepository {
  TodBankRepository({this.customFile});

  static const String fileName = 'play_it_tod_custom_cards.json';

  static Map<String, String>? _mockStorage;

  /// Mengaktifkan penyimpanan mock di memori untuk pengujian unit/widget.
  static void setMockInitialValues([Map<String, String>? values]) {
    _mockStorage = values != null ? Map<String, String>.of(values) : null;
  }

  final File? customFile;

  // ponytail: simpan di Directory.systemTemp tanpa dependency baru; upgrade ke path_provider saat rilis produksi butuh penyimpanan permanen lintas pembersihan OS.
  File _resolveFile() {
    if (customFile != null) return customFile!;
    return File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName',
    );
  }

  Future<List<TodPrompt>> loadCustomPrompts() async {
    try {
      final String? raw;
      if (_mockStorage != null) {
        raw = _mockStorage![fileName];
      } else {
        final file = _resolveFile();
        if (!await file.exists()) return const [];
        raw = await file.readAsString();
      }

      if (raw == null || raw.isEmpty) {
        return const [];
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TodPrompt.fromJson)
          .where((item) => item.text.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCustomPrompts(List<TodPrompt> prompts) async {
    try {
      final encoded = jsonEncode(prompts.map((p) => p.toJson()).toList());
      if (_mockStorage != null) {
        _mockStorage![fileName] = encoded;
        return;
      }
      final file = _resolveFile();
      await file.writeAsString(encoded, flush: true);
    } catch (_) {
      // Ignore I/O errors in restricted environments
    }
  }
}
