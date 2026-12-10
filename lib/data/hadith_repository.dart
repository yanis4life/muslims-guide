import 'dart:convert';
import 'package:dio/dio.dart';
import 'app_database.dart';

class HadithRepository {
  HadithRepository(this.database);
  final AppDatabase database;
  final Dio client = Dio(BaseOptions(baseUrl: 'https://hadeethenc.com/api/v1'));

  Future<List<dynamic>> listHadiths({int categoryId = 1, int page = 1}) async {
    final key = 'hadiths-$categoryId-$page';
    try {
      final result = await client.get('/hadeeths/list/', queryParameters: {'language': 'ar', 'category_id': categoryId, 'page': page, 'per_page': 20});
      final payload = jsonEncode(result.data);
      await database.cacheHadith(key, payload);
      return result.data is Map ? ((result.data['data'] as List?) ?? const []) : const [];
    } catch (_) {
      final cached = await database.getCachedHadith(key);
      if (cached == null) return const [];
      final data = jsonDecode(cached);
      return data is Map ? ((data['data'] as List?) ?? const []) : const [];
    }
  }
}
