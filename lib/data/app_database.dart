import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'drift_schema.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Bookmarks, AthkarCounters, HadithCache])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  @override
  int get schemaVersion => 1;

  Future<List<Bookmark>> getBookmarks() => select(bookmarks).get();

  Future<void> saveBookmark({required int surahNumber, required int ayahNumber, required int pageNumber, required DateTime createdAt}) async {
    await (delete(bookmarks)..where((row) => row.surahNumber.equals(surahNumber) & row.ayahNumber.equals(ayahNumber))).go();
    await into(bookmarks).insert(BookmarksCompanion.insert(surahNumber: surahNumber, ayahNumber: ayahNumber, pageNumber: pageNumber, createdAt: createdAt));
  }

  Future<void> saveAthkarCount(String id, int value) => into(athkarCounters).insertOnConflictUpdate(AthkarCountersCompanion.insert(dhikrId: id, count: Value(value), updatedAt: DateTime.now()));

  Future<String?> getCachedHadith(String key) async => (await (select(hadithCache)..where((row) => row.cacheKey.equals(key))).getSingleOrNull())?.payload;

  Future<void> cacheHadith(String key, String payload) => into(hadithCache).insertOnConflictUpdate(HadithCacheCompanion.insert(cacheKey: key, payload: payload, cachedAt: DateTime.now()));
}

LazyDatabase _openConnection() => LazyDatabase(() async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File(path.join(directory.path, 'dalil_al_muslim.sqlite'));
  return NativeDatabase.createInBackground(file);
});
