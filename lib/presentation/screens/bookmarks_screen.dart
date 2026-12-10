import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_providers.dart';
import '../../core/app_theme.dart';
import 'quran_reader_screen.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(localStoreProvider).bookmarks;
    return Scaffold(
      appBar: AppBar(title: const Text('العلامات المرجعية')),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: bookmarks.isEmpty
            ? const Center(child: Text('لم تحفظ آيات بعد'))
            : ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: bookmarks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, index) {
                  final item = bookmarks[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.bookmark, color: AppColors.gold),
                      title: Text('سورة ${item['surah_number']}، الآية ${item['ayah_number']}'),
                      subtitle: Text('صفحة ${item['page_number']}'),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuranReaderScreen(initialPage: item['page_number'] as int, initialVerseKey: '${item['surah_number']}:${item['ayah_number']}'))),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
