import 'dart:math';

import 'package:flutter/foundation.dart';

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

  final List<TodPrompt> _truthBag = <TodPrompt>[];
  final List<TodPrompt> _dareBag = <TodPrompt>[];

  static const int maxPromptLength = 140;

  List<TodPrompt> get defaultPrompts => defaultTodPrompts;
  List<TodPrompt> get customPrompts => List.unmodifiable(_customPrompts);
  List<TodPrompt> get allPrompts =>
      List.unmodifiable([..._customPrompts, ...defaultTodPrompts]);
  int get totalCount => _customPrompts.length + defaultTodPrompts.length;

  List<TodPrompt> promptsByType(TodType type) =>
      allPrompts.where((p) => p.type == type).toList(growable: false);

  Future<void> load() async {
    _customPrompts = List<TodPrompt>.of(await _repository.loadCustomPrompts());
    _resetBags();
    notifyListeners();
  }

  void _resetBags() {
    _truthBag.clear();
    _dareBag.clear();
  }

  /// Memvalidasi dan menambahkan kartu Truth atau Dare baru.
  /// Mengembalikan pesan error (`String`) jika gagal, atau `null` jika berhasil.
  Future<String?> addPrompt(TodType type, String rawText) async {
    final text = rawText.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (text.isEmpty) {
      return TodStrings.validationEmpty;
    }

    if (text.length > maxPromptLength) {
      return TodStrings.validationTooLong;
    }

    final candidate = TodPrompt(type: type, text: text, isCustom: true);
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

  /// Mengambil satu kartu acak sesuai [type] menggunakan deck shuffle
  /// agar kartu tidak berulang sebelum semua kartu dalam dek keluar.
  TodPrompt drawPrompt(TodType type) {
    final bag = type == TodType.truth ? _truthBag : _dareBag;
    if (bag.isEmpty) {
      final pool = promptsByType(type);
      bag.addAll(pool);
      bag.shuffle(_random);
    }
    return bag.removeLast();
  }
}
