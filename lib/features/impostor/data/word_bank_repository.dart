import 'dart:convert';
import 'dart:io';

import '../models/word_pair.dart';

class WordBankRepository {
  WordBankRepository({this.customFile});

  static const String fileName = 'play_it_impostor_custom_words.json';

  static Map<String, String>? _mockStorage;

  /// Mengaktifkan penyimpanan mock di memori untuk pengujian unit/widget.
  static void setMockInitialValues([Map<String, String>? values]) {
    _mockStorage = values != null ? Map<String, String>.of(values) : null;
  }

  final File? customFile;

  File _resolveFile() {
    if (customFile != null) return customFile!;
    return File('${Directory.systemTemp.path}${Platform.pathSeparator}$fileName');
  }

  Future<List<WordPair>> loadCustomPairs() async {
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
          .map(WordPair.fromJson)
          .where((pair) => pair.first.isNotEmpty && pair.second.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCustomPairs(List<WordPair> pairs) async {
    try {
      final encoded = jsonEncode(pairs.map((p) => p.toJson()).toList());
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
