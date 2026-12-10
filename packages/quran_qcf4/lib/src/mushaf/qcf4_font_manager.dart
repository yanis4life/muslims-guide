import 'dart:async';

import 'package:flutter/services.dart';

class Qcf4FontManager {
  Qcf4FontManager._();

  static final Qcf4FontManager instance = Qcf4FontManager._();

  final Set<String> _loaded = <String>{};
  final Map<String, Future<void>> _inflight = <String, Future<void>>{};

  Future<void> ensureFontsLoaded(Iterable<String> fontFamilies) async {
    final unique = fontFamilies.toSet();
    await Future.wait(unique.map(loadFont));
  }

  Future<void> loadFont(String fontFamily) async {
    if (_loaded.contains(fontFamily)) return;

    final existing = _inflight[fontFamily];
    if (existing != null) return existing;

    final future = _loadFont(fontFamily);
    _inflight[fontFamily] = future;

    try {
      await future;
      _loaded.add(fontFamily);
    } finally {
      _inflight.remove(fontFamily);
    }
  }

  Future<void> _loadFont(String fontFamily) async {
    final assetPath = _fontAssetPath(fontFamily);

    final loader = FontLoader(fontFamily);
    loader.addFont(rootBundle.load(assetPath));
    await loader.load();
  }

  String _fontAssetPath(String fontFamily) {
    if (fontFamily == 'QCF4_QBSML') {
      return 'packages/quran_qcf4/assets/fonts/$fontFamily.ttf';
    }
    return 'packages/quran_qcf4/assets/fonts/${fontFamily}_W.ttf';
  }
}
