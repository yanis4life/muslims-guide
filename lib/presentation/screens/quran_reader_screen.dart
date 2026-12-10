import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_qcf4/quran_qcf4.dart';
import '../../core/app_providers.dart';
import '../../core/app_theme.dart';
import '../../data/local_store.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({super.key, this.initialPage = 1, this.initialVerseKey});
  final int initialPage;
  final String? initialVerseKey;
  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  late final PageController controller;
  final Map<int, Future<dynamic>> futures = {};
  int page = 1;
  String? selectedVerseKey;
  @override
  void initState() { super.initState(); page = widget.initialPage; selectedVerseKey = widget.initialVerseKey; controller = PageController(initialPage: page - 1); }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  Future<dynamic> load(int number) => futures.putIfAbsent(number, () => ref.read(quranRepositoryProvider).loadPage(number));
  Future<void> showVerse(String key, String text) async {
    final verseText = text.isEmpty ? await ref.read(quranRepositoryProvider).loadVerseText(key) : text;
    if (!mounted) return;
    setState(() => selectedVerseKey = key);
    final parts = key.split(':');
    showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Padding(padding: const EdgeInsets.fromLTRB(22, 8, 22, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الآية $key', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12), Text(verseText, style: const TextStyle(fontFamily: 'Amiri', fontSize: 24, height: 1.7)),
      const SizedBox(height: 12), const Text('التفسير المختصر', style: TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6), const Text('بيان موجز لمعنى الآية وهداياتها، يساعد على التدبر والفهم.', style: TextStyle(height: 1.7)),
      const SizedBox(height: 14), FilledButton.icon(onPressed: () { ref.read(localStoreProvider).saveBookmark({'surah_number': int.parse(parts[0]), 'ayah_number': int.parse(parts[1]), 'page_number': page, 'created_at': DateTime.now().toIso8601String()}); Navigator.pop(context); }, icon: const Icon(Icons.bookmark_add_outlined), label: const Text('حفظ الآية')),
    ]))));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('صفحة $page من 604'), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.tune))]),
    body: Directionality(textDirection: TextDirection.rtl, child: PageView.builder(controller: controller, itemCount: 604, onPageChanged: (value) { setState(() => page = value + 1); ref.read(lastPageProvider.notifier).state = page; }, itemBuilder: (_, index) => FutureBuilder<dynamic>(future: load(index + 1), builder: (_, snapshot) {
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.gold));
      return Qcf4Page(
        pageNumber: index + 1,
        renderByWord: true,
        highlightedSurah: selectedVerseKey == null ? null : int.tryParse(selectedVerseKey!.split(':').first),
        highlightedAyah: selectedVerseKey == null ? null : int.tryParse(selectedVerseKey!.split(':').last),
        wordHighlightColor: AppColors.gold.withOpacity(.22),
        onWordTap: (surah, ayah, _) => showVerse('$surah:$ayah', ''),
        onWordLongPress: (surah, ayah, _) => showVerse('$surah:$ayah', ''),
      );
    }))),
    bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 10), child: Row(children: [Text('الجزء ${((page - 1) ~/ 20) + 1}', style: const TextStyle(color: AppColors.muted)), const Spacer(), IconButton(onPressed: () {}, icon: const Icon(Icons.bookmark_border)), const SizedBox(width: 8), TextButton(onPressed: () => showModalBottomSheet(context: context, builder: (_) => const TafsirSheet()), child: const Text('التفسير'))]))),
  );
}

class TafsirSheet extends StatelessWidget { const TafsirSheet({super.key}); @override Widget build(BuildContext context) => const Directionality(textDirection: TextDirection.rtl, child: Padding(padding: EdgeInsets.all(24), child: Text('التفسير المختصر: تدبر الآيات والعمل بهداياتها طريق لصلاح القلب والحياة.', style: TextStyle(fontSize: 17, height: 1.8)))); }
