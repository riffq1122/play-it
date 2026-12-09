import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/strings/impostor_strings.dart';
import '../data/default_word_pairs.dart';
import '../data/word_bank_repository.dart';
import '../models/word_pair.dart';

enum WordBankMode { defaultOnly, customOnly }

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
  WordPair? _transientCustomPair;
  WordBankMode _mode;

  static const int maxWordLength = 24;

  List<WordPair> get defaultPairs => defaultWordPairs;
  List<WordPair> get customPairs => List.unmodifiable(_customPairs);
  WordPair? get customPair =>
      _transientCustomPair ??
      (_customPairs.isNotEmpty ? _customPairs.first : null);
  bool get hasCustomWord =>
      _transientCustomPair != null || _customPairs.isNotEmpty;
  List<WordPair> get allPairs =>
      List.unmodifiable([..._customPairs, ...defaultWordPairs]);
  int get totalCount => _customPairs.length + defaultWordPairs.length;
  WordBankMode get mode => _mode;

  void setMode(WordBankMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    notifyListeners();
  }

  Future<void> load() async {
    _customPairs = List<WordPair>.of(await _repository.loadCustomPairs());
    notifyListeners();
  }

  /// Memvalidasi dan menambahkan pasangan kata baru.
  /// Jika `overwrite` bernilai `true` (mode transient sekali pakai), kata akan menimpa
  /// kata sebelumnya. Mengembalikan pesan error (`String`) jika gagal, atau `null` jika berhasil.
  Future<String?> addPair(
    String firstRaw,
    String secondRaw, {
    bool overwrite = false,
  }) async {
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

    if (overwrite) {
      if (defaultWordPairs.any((existing) => existing == candidate)) {
        return ImpostorStrings.wordValidationDuplicate;
      }
      _transientCustomPair = candidate;
      _customPairs = [candidate];
      _mode = WordBankMode.customOnly;
      notifyListeners();
      await _repository.saveCustomPairs(_customPairs);
      return null;
    }

    if (allPairs.any((existing) => existing == candidate)) {
      return ImpostorStrings.wordValidationDuplicate;
    }

    _customPairs = [candidate, ..._customPairs];
    notifyListeners();
    await _repository.saveCustomPairs(_customPairs);
    return null;
  }

  /// Menyimpan pasangan kata sekali pakai (overwrite) untuk ronde permainan saat ini.
  Future<String?> setTransientPair(String firstRaw, String secondRaw) {
    return addPair(firstRaw, secondRaw, overwrite: true);
  }

  Future<void> clearCustomWord() async {
    _transientCustomPair = null;
    _customPairs = [];
    _mode = WordBankMode.defaultOnly;
    notifyListeners();
    await _repository.saveCustomPairs(_customPairs);
  }

  Future<void> removeCustomPair(WordPair pair) async {
    _customPairs = _customPairs.where((p) => p != pair).toList();
    if (_transientCustomPair == pair) {
      _transientCustomPair = null;
    }
    if (_customPairs.isEmpty && _transientCustomPair == null) {
      _mode = WordBankMode.defaultOnly;
    }
    notifyListeners();
    await _repository.saveCustomPairs(_customPairs);
  }

  WordPair randomPair([Random? random]) {
    if (_mode == WordBankMode.customOnly) {
      if (_transientCustomPair != null) {
        return _transientCustomPair!;
      }
      if (_customPairs.isNotEmpty) {
        final rng = random ?? Random();
        return _customPairs[rng.nextInt(_customPairs.length)];
      }
    }
    final rng = random ?? Random();
    return defaultWordPairs[rng.nextInt(defaultWordPairs.length)];
  }
}
