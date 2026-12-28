import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/strings/app_locale.dart';
import '../../../core/strings/tod_strings.dart';
import '../data/default_tod_prompts.dart';
import '../data/tod_bank_repository.dart';
import '../models/tod_card.dart';

class TodBankController extends ChangeNotifier {
  TodBankController({
    TodBankRepository? repository,
    List<TodPrompt>? initialCustomPrompts,
    Random? random,
  }) : _repository = repository ?? TodBankRepository(),
       _customPrompts = List<TodPrompt>.of(initialCustomPrompts ?? const []),
       _random = random ?? Random();

  final TodBankRepository _repository;
  final Random _random;
  List<TodPrompt> _customPrompts;

  final Map<String, List<TodPrompt>> _bags = <String, List<TodPrompt>>{};
  TodDifficulty? _selectedDifficulty;
  AppLanguage? _bagLanguage;

  static const int maxPromptLength = 140;

  TodDifficulty? get selectedDifficulty => _selectedDifficulty;
  List<TodPrompt> get defaultPrompts => defaultTodPrompts;
  List<TodPrompt> get customPrompts => List.unmodifiable(_customPrompts);
  List<TodPrompt> get allPrompts =>
      List.unmodifiable([..._customPrompts, ...defaultTodPrompts]);
  int get totalCount => _customPrompts.length + defaultTodPrompts.length;

  void setSelectedDifficulty(TodDifficulty? difficulty) {
    if (_selectedDifficulty == difficulty) return;
    _selectedDifficulty = difficulty;
    _resetBags();
    notifyListeners();
  }

  List<TodPrompt> promptsByType(TodType type, [TodDifficulty? difficulty]) {
    final diff = difficulty ?? _selectedDifficulty;
    return allPrompts.where((p) {
      if (p.type != type) return false;
      if (diff != null && p.difficulty != diff) return false;
      return true;
    }).toList(growable: false);
  }

  List<TodPrompt> defaultPromptsByDifficulty(TodDifficulty difficulty) =>
      defaultTodPrompts.where((p) => p.difficulty == difficulty).toList();

  Future<void> load() async {
    _customPrompts = List<TodPrompt>.of(await _repository.loadCustomPrompts());
    _resetBags();
    notifyListeners();
  }

  void _resetBags() {
    _bags.clear();
  }

  /// Memvalidasi dan menambahkan kartu Truth atau Dare baru.
  /// Mengembalikan pesan error (`String`) jika gagal, atau `null` jika berhasil.
  Future<String?> addPrompt(
    TodType type,
    String rawText, {
    TodDifficulty difficulty = TodDifficulty.medium,
  }) async {
    final text = rawText.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (text.isEmpty) {
      return TodStrings.validationEmpty;
    }

    if (text.length > maxPromptLength) {
      return TodStrings.validationTooLong;
    }

    final candidate = TodPrompt(
      type: type,
      text: text,
      difficulty: difficulty,
      isCustom: true,
    );
    if (allPrompts.any((existing) => existing == candidate)) {
      return TodStrings.validationDuplicate;
    }

    _customPrompts = [candidate, ..._customPrompts];
    _resetBags();
    notifyListeners();
    await _repository.saveCustomPrompts(_customPrompts);
    return null;
  }

  Future<void> removeCustomPrompt(TodPrompt prompt) async {
    _customPrompts = _customPrompts.where((p) => p != prompt).toList();
    _resetBags();
    notifyListeners();
    await _repository.saveCustomPrompts(_customPrompts);
  }

  Future<void> clearCustomPrompts() async {
    _customPrompts = [];
    _resetBags();
    notifyListeners();
    await _repository.saveCustomPrompts(_customPrompts);
  }

  /// Mengambil satu kartu acak sesuai [type] dan [difficulty] menggunakan deck shuffle
  /// agar kartu tidak berulang sebelum semua kartu dalam dek keluar.
  TodPrompt drawPrompt(TodType type, [TodDifficulty? difficulty]) {
    if (_bagLanguage != AppLocale.current) {
      _resetBags();
      _bagLanguage = AppLocale.current;
    }
    final diff = difficulty ?? _selectedDifficulty;
    final bagKey = '${type.name}_${diff?.name ?? 'all'}';
    var bag = _bags[bagKey];
    if (bag == null || bag.isEmpty) {
      var pool = promptsByType(type, diff);
      if (pool.isEmpty) {
        pool = promptsByType(type);
      }
      bag = List<TodPrompt>.of(pool)..shuffle(_random);
      _bags[bagKey] = bag;
    }
    return bag.removeLast();
  }
}
