import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/strings/spin_wheel_strings.dart';
import '../data/default_spin_wheel_presets.dart';
import '../data/spin_wheel_repository.dart';
import '../models/spin_wheel_models.dart';

class SpinWheelController extends ChangeNotifier {
  SpinWheelController({
    SpinWheelRepository? repository,
    List<SpinWheelItem>? initialCustomItems,
    SpinWheelSource initialSource = SpinWheelSource.preset,
    String? initialPresetId,
    math.Random? random,
  }) : _repository = repository ?? SpinWheelRepository(),
       _customItems = List<SpinWheelItem>.of(initialCustomItems ?? const []),
       _source = initialSource,
       _selectedPresetId = initialPresetId ?? defaultSpinWheelPresets.first.id,
       _random = random ?? math.Random();

  static const int minItems = 2;
  static const int maxItems = 12;
  static const int maxTextLength = 60;

  final SpinWheelRepository _repository;
  final math.Random _random;

  List<SpinWheelItem> _customItems;
  SpinWheelSource _source;
  String _selectedPresetId;
  int _idCounter = 0;

  List<SpinWheelPreset> get presets => defaultSpinWheelPresets;
  SpinWheelSource get source => _source;
  String get selectedPresetId => _selectedPresetId;
  List<SpinWheelItem> get customItems => List.unmodifiable(_customItems);

  SpinWheelPreset get selectedPreset => presets.firstWhere(
    (preset) => preset.id == _selectedPresetId,
    orElse: () => presets.first,
  );

  List<SpinWheelItem> get activeItems => _source == SpinWheelSource.custom
      ? List.unmodifiable(_customItems)
      : selectedPreset.items;

  String get activeSourceTitle => _source == SpinWheelSource.custom
      ? SpinWheelStrings.customModeTitle
      : selectedPreset.title;

  bool get canSpin => activeItems.length >= minItems;

  Future<void> load() async {
    _customItems = List<SpinWheelItem>.of(await _repository.loadCustomItems());
    notifyListeners();
  }

  void selectPreset(String presetId) {
    final exists = presets.any((preset) => preset.id == presetId);
    if (!exists) return;
    if (_source == SpinWheelSource.preset && _selectedPresetId == presetId) {
      return;
    }
    _source = SpinWheelSource.preset;
    _selectedPresetId = presetId;
    notifyListeners();
  }

  void selectCustomMode() {
    if (_source == SpinWheelSource.custom) return;
    _source = SpinWheelSource.custom;
    notifyListeners();
  }

  String _normalize(String rawText) =>
      rawText.trim().replaceAll(RegExp(r'\s+'), ' ');

  String _nextCustomId() {
    _idCounter += 1;
    return 'custom_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<String?> addCustomItem(String rawText) async {
    final text = _normalize(rawText);
    if (text.isEmpty) {
      return SpinWheelStrings.validationEmpty;
    }
    if (text.length > maxTextLength) {
      return SpinWheelStrings.validationTooLong;
    }
    if (_customItems.length >= maxItems) {
      return SpinWheelStrings.validationMaxItems;
    }
    if (_customItems.any(
      (item) => item.text.toLowerCase() == text.toLowerCase(),
    )) {
      return SpinWheelStrings.validationDuplicate;
    }

    final item = SpinWheelItem(
      id: _nextCustomId(),
      text: text,
      isCustom: true,
    );
    _customItems = [..._customItems, item];
    _source = SpinWheelSource.custom;
    notifyListeners();
    await _repository.saveCustomItems(_customItems);
    return null;
  }

  Future<String?> updateCustomItem(String id, String rawText) async {
    final text = _normalize(rawText);
    if (text.isEmpty) {
      return SpinWheelStrings.validationEmpty;
    }
    if (text.length > maxTextLength) {
      return SpinWheelStrings.validationTooLong;
    }
    if (_customItems.any(
      (item) => item.id != id && item.text.toLowerCase() == text.toLowerCase(),
    )) {
      return SpinWheelStrings.validationDuplicate;
    }

    final index = _customItems.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final updated = List<SpinWheelItem>.of(_customItems);
    updated[index] = updated[index].copyWith(text: text);
    _customItems = updated;
    notifyListeners();
    await _repository.saveCustomItems(_customItems);
    return null;
  }

  Future<void> removeCustomItem(String id) async {
    _customItems = _customItems.where((item) => item.id != id).toList();
    notifyListeners();
    await _repository.saveCustomItems(_customItems);
  }

  Future<void> copyPresetToCustom(String presetId) async {
    final preset = presets.firstWhere(
      (p) => p.id == presetId,
      orElse: () => presets.first,
    );
    _customItems = preset.items
        .take(maxItems)
        .map(
          (item) => SpinWheelItem(
            id: _nextCustomId(),
            text: item.text,
            isCustom: true,
          ),
        )
        .toList();
    _source = SpinWheelSource.custom;
    notifyListeners();
    await _repository.saveCustomItems(_customItems);
  }

  Future<void> clearCustomItems() async {
    _customItems = [];
    notifyListeners();
    await _repository.saveCustomItems(_customItems);
  }

  /// Menghitung indeks segmen yang tepat berada di bawah penunjuk jam 12.
  ///
  /// Konvensi: pada `wheelAngle == 0`, segmen 0 berada tepat di tengah jam 12.
  static int sliceIndexAtAngle(double wheelAngle, int itemCount) {
    if (itemCount <= 0) return 0;
    const twoPi = 2 * math.pi;
    final sweep = twoPi / itemCount;
    final normalized = ((-wheelAngle + sweep / 2) % twoPi + twoPi) % twoPi;
    return (normalized / sweep).floor() % itemCount;
  }

  /// Memilih indeks item secara acak berbobot (weighted random) berdasarkan
  /// total bobot seluruh item.
  int pickWeightedIndex(List<SpinWheelItem> items) {
    assert(items.isNotEmpty);
    var totalWeight = 0;
    for (final item in items) {
      totalWeight += item.weight > 0 ? item.weight : 1;
    }
    var roll = _random.nextInt(totalWeight);
    for (var i = 0; i < items.length; i++) {
      final w = items[i].weight > 0 ? items[i].weight : 1;
      if (roll < w) return i;
      roll -= w;
    }
    return items.length - 1;
  }

  /// Menghitung target sudut putaran baru agar berhenti tepat di tengah
  /// segmen terpilih menggunakan weighted random.
  ({int targetIndex, double targetAngle}) computeNextSpinTarget({
    required double currentAngle,
    required int itemCount,
    List<SpinWheelItem>? items,
    int minFullSpins = 5,
    int maxFullSpins = 7,
  }) {
    assert(itemCount >= minItems);
    const twoPi = 2 * math.pi;
    final sweep = twoPi / itemCount;
    final effectiveItems = items ?? (activeItems.length == itemCount ? activeItems : null);
    final targetIndex = effectiveItems != null && effectiveItems.length == itemCount
        ? pickWeightedIndex(effectiveItems)
        : _random.nextInt(itemCount);
    final desiredMod = ((-targetIndex * sweep) % twoPi + twoPi) % twoPi;
    final currentMod = ((currentAngle % twoPi) + twoPi) % twoPi;
    final forwardDelta = (desiredMod - currentMod + twoPi) % twoPi;
    final extraSpins =
        minFullSpins + _random.nextInt(maxFullSpins - minFullSpins + 1);
    final targetAngle = currentAngle + extraSpins * twoPi + forwardDelta;
    return (targetIndex: targetIndex, targetAngle: targetAngle);
  }
}
