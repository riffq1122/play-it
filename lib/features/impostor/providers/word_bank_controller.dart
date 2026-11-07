import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/strings/impostor_strings.dart';
import '../data/default_word_pairs.dart';
import '../data/word_bank_repository.dart';
import '../models/word_pair.dart';

enum WordBankMode {
  defaultOnly,
  customOnly,
  mixed,
}

class WordBankController extends ChangeNotifier {
  WordBankController({
    WordBankRepository? repository,
    List<WordPair>? initialCustomPairs,
    WordBankMode initialMode = WordBankMode.defaultOnly,
  }) : _repository = repository ?? WordBankRepository(),
       _customPairs = List<WordPair>.of(initialCustomPairs ?? const []),
       _mode = initialMode;

  final WordBankRepository _repository;
  List<WordPair> _customPairs;
  WordBankMode _mode;

  static const int maxWordLength = 24;

  List<WordPair> get defaultPairs => defaultWordPairs;
  List<WordPair> get customPairs => List.unmodifiable(_customPairs);
  List<WordPair> get allPairs =>
      List.unmodifiable([..._customPairs, ...defaultWordPairs]);
  int get totalCount => _customPairs.length + defaultWordPairs.length;
  WordBankMode get mode => _mode;

  void setMode(WordBankMode newMode) {
    if ((newMode == WordBankMode.customOnly || newMode == WordBankMode.mixed) &&
        _customPairs.isEmpty) {
      return;
    }
    if (_mode == newMode) return;
    _mode = newMode;
    notifyListeners();
  }

  Future<void> load() async {
    _customPairs = List<WordPair>.of(await _repository.loadCustomPairs());
    if (_customPairs.isEmpty && _mode != WordBankMode.defaultOnly) {
      _mode = WordBankMode.defaultOnly;
    }
    notifyListeners();
  }

  /// Memvalidasi dan menambahkan pasangan kata baru.
  /// Mengembalikan pesan error (`String`) jika gagal, atau `null` jika berhasil.
  Future<String?> addPair(String firstRaw, String secondRaw) async {
    final first = firstRaw.trim().replaceAll(RegExp(r'\s+'), ' ');
    final second = secondRaw.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (first.isEmpty || second.isEmpty) {
      return ImpostorStrings.wordValidationEmpty;
    }

    if (first.length > maxWordLength || second.length > maxWordLength) {
      return ImpostorStrings.wordValidationTooLong;
    }

    if (first.toLowerCase() == second.toLowerCase()) {
      return ImpostorStrings.wordValidationSame;
    }

    final candidate = WordPair(first: first, second: second, isCustom: true);
    if (allPairs.any((existing) => existing == candidate)) {
      return ImpostorStrings.wordValidationDuplicate;
    }

    _customPairs = [candidate, ..._customPairs];
    notifyListeners();
    await _repository.saveCustomPairs(_customPairs);
    return null;
  }

  Future<void> removeCustomPair(WordPair pair) async {
    _customPairs = _customPairs.where((p) => p != pair).toList();
    if (_customPairs.isEmpty && _mode != WordBankMode.defaultOnly) {
      _mode = WordBankMode.defaultOnly;
    }
    notifyListeners();
    await _repository.saveCustomPairs(_customPairs);
  }

  WordPair randomPair([Random? random]) {
    final List<WordPair> pool;
    switch (_mode) {
      case WordBankMode.defaultOnly:
        pool = defaultWordPairs;
        break;
      case WordBankMode.customOnly:
        pool = _customPairs.isNotEmpty ? _customPairs : defaultWordPairs;
        break;
      case WordBankMode.mixed:
        pool = _customPairs.isNotEmpty ? allPairs : defaultWordPairs;
        break;
    }
    final rng = random ?? Random();
    return pool[rng.nextInt(pool.length)];
  }
}
