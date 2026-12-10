import 'dart:convert';
import 'package:flutter/services.dart';

class QuranPage {
  const QuranPage({required this.number, required this.words, required this.lines});
  final int number;
  final List<Map<String, dynamic>> words;
  final List<List<Map<String, dynamic>>> lines;
}

class QuranRepository {
  final Map<int, QuranPage> _cache = {};
  final List<int> _recent = [];
  Map<String, String>? _verseTexts;
  Future<QuranPage> loadPage(int pageNumber) async {
    if (_cache.containsKey(pageNumber)) {
      _touch(pageNumber);
      return _cache[pageNumber]!;
    }
    final raw = await rootBundle.loadString('assets/pages/${pageNumber.toString().padLeft(3, '0')}.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final words = <Map<String, dynamic>>[];
    final lines = <List<Map<String, dynamic>>>[];
    for (final line in (json['lines'] as List? ?? const [])) {
      final lineWords = <Map<String, dynamic>>[];
      for (final word in (line['words'] as List? ?? const [])) {
        final item = Map<String, dynamic>.from(word);
        lineWords.add(item);
        if (item['type'] == 'word') words.add(item);
      }
      lines.add(lineWords);
    }
    final page = QuranPage(number: pageNumber, words: words, lines: lines);
    _cache[pageNumber] = page;
    _touch(pageNumber);
    while (_recent.length > 10) {
      _cache.remove(_recent.removeAt(0));
    }
    return page;
  }
  void _touch(int pageNumber) {
    _recent.remove(pageNumber);
    _recent.add(pageNumber);
  }
  Future<List<Map<String, dynamic>>> loadIndex() async {
    final raw = await rootBundle.loadString('assets/index.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final chapters = List<Map<String, dynamic>>.from(json['chapters']);
    return chapters.map((chapter) => <String, dynamic>{'number': chapter['id'], 'name': chapter['name_arabic'], 'ayah_count': chapter['verses_count'], 'revelation_type': chapter['revelation_place'] == 'makkah' ? 'مكية' : 'مدنية', 'start_page': (chapter['pages'] as List).first}).toList();
  }
  Future<Map<String, dynamic>> loadAthkar() async {
    final raw = await rootBundle.loadString('assets/data/athkar.json');
    return jsonDecode(raw);
  }

  Future<String> loadVerseText(String verseKey) async {
    _verseTexts ??= Map<String, String>.from(jsonDecode(await rootBundle.loadString('assets/verse-texts.json')));
    return _verseTexts![verseKey] ?? '';
  }
}
