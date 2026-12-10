import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_providers.dart';
import '../../core/app_theme.dart';

class HadithScreen extends ConsumerStatefulWidget {
  const HadithScreen({super.key});

  @override
  ConsumerState<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends ConsumerState<HadithScreen> {
  List<dynamic> hadiths = [];
  bool loading = false;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await ref.read(hadithRepositoryProvider).listHadiths();
      if (mounted) setState(() => hadiths = result);
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر تحميل الأحاديث. تحقق من اتصال الإنترنت.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showHadith(Map hadith) {
    final text = (hadith['hadeeth'] ?? hadith['title'] ?? '') as String;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                text,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 22, height: 1.8),
              ),
              if (hadith['grade'] != null) ...[
                const SizedBox(height: 16),
                Text('الدرجة: ${hadith['grade']}'),
              ],
              if (hadith['explanation'] != null) ...[
                const SizedBox(height: 12),
                Text('الشرح: ${hadith['explanation']}'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('أحاديث الرسول'),
          actions: [IconButton(onPressed: loading ? null : load, icon: const Icon(Icons.sync))],
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
              : error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: load, child: const Text('إعادة المحاولة')),
                        ],
                      ),
                    )
                  : hadiths.isEmpty
                      ? const Center(child: Text('لا توجد أحاديث متاحة حالياً'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(18),
                          itemCount: hadiths.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final hadith = hadiths[index] as Map;
                            return Card(
                              child: ListTile(
                                title: Text(
                                  (hadith['title'] ?? hadith['hadeeth'] ?? '') as String,
                                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 19),
                                ),
                                subtitle: Text((hadith['grade'] ?? '') as String),
                                onTap: () => _showHadith(hadith),
                              ),
                            );
                          },
                        ),
        ),
      );
}
