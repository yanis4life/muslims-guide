import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_database.dart';

class LocalStore {
  final database = AppDatabase();
  int sessionCount = 0;
  int lifetimeCount = 0;
  final List<Map<String, dynamic>> bookmarks = [];
  final Map<String, int> athkarCounts = {};
  final Map<String, dynamic> hadithCache = {};
  String get _today => DateTime.now().toIso8601String().substring(0, 10);
  LocalStore() {
    _restore();
  }
  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('dhikr_day') != _today) {
      for (final key in prefs.getKeys().where((key) => key.startsWith('dhikr_'))) {
        await prefs.remove(key);
      }
      await prefs.setString('dhikr_day', _today);
    }
    sessionCount = prefs.getInt('tasbih_session') ?? 0;
    lifetimeCount = prefs.getInt('tasbih_lifetime') ?? 0;
    final raw = prefs.getString('bookmarks');
    if (raw != null) bookmarks.addAll(List<Map<String, dynamic>>.from(jsonDecode(raw)));
    for (final key in prefs.getKeys().where((key) => key.startsWith('dhikr_'))) {
      athkarCounts[key.substring(6)] = prefs.getInt(key) ?? 0;
    }
    final stored = await database.getBookmarks();
    bookmarks
      ..clear()
      ..addAll(stored.map((item) => {'surah_number': item.surahNumber, 'ayah_number': item.ayahNumber, 'page_number': item.pageNumber, 'created_at': item.createdAt.toIso8601String()}));
  }
  Future<void> setSessionCount(int value) async {
    sessionCount = value;
    (await SharedPreferences.getInstance()).setInt('tasbih_session', value);
  }
  Future<void> addLifetimeCount() async {
    lifetimeCount++;
    (await SharedPreferences.getInstance()).setInt('tasbih_lifetime', lifetimeCount);
  }
  Future<void> saveBookmark(Map<String, dynamic> bookmark) async {
    bookmarks.removeWhere((item) => item['surah_number'] == bookmark['surah_number'] && item['ayah_number'] == bookmark['ayah_number']);
    bookmarks.insert(0, bookmark);
    (await SharedPreferences.getInstance()).setString('bookmarks', jsonEncode(bookmarks));
    await database.saveBookmark(surahNumber: bookmark['surah_number'] as int, ayahNumber: bookmark['ayah_number'] as int, pageNumber: bookmark['page_number'] as int, createdAt: DateTime.parse(bookmark['created_at'] as String));
  }
  Future<void> setDhikrCount(String id, int count) async {
    athkarCounts[id] = count;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('dhikr_$id', count);
    await prefs.setString('dhikr_day', _today);
    await database.saveAthkarCount(id, count);
  }
}
