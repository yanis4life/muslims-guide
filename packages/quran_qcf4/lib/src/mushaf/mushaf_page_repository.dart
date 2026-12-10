import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'mushaf_models.dart';

class MushafPageRepository {
  MushafPageRepository({
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<int, MushafPage> _cache = <int, MushafPage>{};

  Future<MushafPage> loadPage(int pageNumber) async {
    if (_cache.containsKey(pageNumber)) {
      return _cache[pageNumber]!;
    }

    final padded = pageNumber.toString().padLeft(3, '0');

    final assetPath = 'packages/quran_qcf4/assets/pages/$padded.json';

    final raw = await _bundle.loadString(assetPath);
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid mushaf JSON shape');
    }

    final page = MushafPage.fromJson(decoded);
    _cache[pageNumber] = page;
    return page;
  }
}
