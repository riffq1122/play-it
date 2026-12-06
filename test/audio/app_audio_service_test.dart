import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/core/services/app_audio_service.dart';

class _FakeAudioBackend implements AudioBackend {
  final List<String> log = <String>[];
  int preloadCalls = 0;

  @override
  Future<void> preload(List<String> assetPaths) async {
    preloadCalls++;
    log.add('preload:${assetPaths.length}');
  }

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    log.add('sfx:$assetPath');
  }

  @override
  Future<void> dispose() async {
    log.add('dispose');
  }
}

void main() {
  group('AppAudioService (SFX-only)', () {
    test('semua 14 aset SFX tersedia, valid WAV, dan tidak ada file BGM besar', () {
      for (final assetPath in AppAudioService.allAudioAssetPaths) {
        final file = File(assetPath);
        expect(file.existsSync(), isTrue, reason: 'Aset hilang: $assetPath');
        final bytes = file.readAsBytesSync();
        expect(bytes.length, greaterThan(44), reason: 'File terlalu kecil: $assetPath');
        expect(String.fromCharCodes(bytes.sublist(0, 4)), equals('RIFF'));
        expect(String.fromCharCodes(bytes.sublist(8, 12)), equals('WAVE'));
      }

      final audioDir = Directory('assets/audio');
      final bgmFiles = audioDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().contains('bgm_'))
          .toList();
      expect(bgmFiles, isEmpty, reason: 'File BGM seharusnya sudah dihapus');
    });

    test('preloadSfx memuat seluruh aset SFX ke memori sekali saja', () async {
      final backend = _FakeAudioBackend();
      final service = AppAudioService(backend: backend);

      await service.preloadSfx();
      await service.preloadSfx();

      expect(backend.preloadCalls, 1);
      expect(service.isPreloaded, isTrue);
      expect(backend.log, <String>['preload:${SfxType.values.length}']);
    });

    test('setEnabled menahan SFX saat nonaktif dan memutar lagi saat aktif', () {
      final backend = _FakeAudioBackend();
      final service = AppAudioService(backend: backend);

      service.setEnabled(false);
      service.playSfx(SfxType.tap);
      service.playSfx(SfxType.victory);
      expect(backend.log, isEmpty);

      service.setEnabled(true);
      service.playSfx(SfxType.tap);
      expect(backend.log, <String>['sfx:audio/sfx_tap.wav']);
    });

    test('playSfx melakukan throttle pada bunyi sejenis yang terlalu rapat', () {
      final backend = _FakeAudioBackend();
      var now = DateTime(2026, 1, 1, 12, 0, 0);
      final service = AppAudioService(backend: backend, clock: () => now);

      service.playSfx(SfxType.tick);
      now = now.add(const Duration(milliseconds: 10));
      service.playSfx(SfxType.tick); // Diredam (< 36ms)
      service.playSfx(SfxType.tap); // Jenis berbeda tetap diputar
      now = now.add(const Duration(milliseconds: 30));
      service.playSfx(SfxType.tick); // Diputar (>= 36ms)

      expect(backend.log, <String>[
        'sfx:audio/sfx_tick.wav',
        'sfx:audio/sfx_tap.wav',
        'sfx:audio/sfx_tick.wav',
      ]);
    });
  });
}
