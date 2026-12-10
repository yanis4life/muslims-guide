import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/quran_repository.dart';
import 'quran_reader_screen.dart';

class IndexScreen extends StatefulWidget {
  const IndexScreen({super.key});

  @override
  State<IndexScreen> createState() => _IndexScreenState();
}

class _IndexScreenState extends State<IndexScreen> {
  final QuranRepository repository = QuranRepository();
  final TextEditingController search = TextEditingController();
  List<Map<String, dynamic>> surahs = [];
  List<Map<String, dynamic>> filtered = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    repository.loadIndex().then((value) {
      if (!mounted) return;
      setState(() {
        surahs = value;
        filtered = value;
        loading = false;
      });
    });
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void filter(String value) {
    setState(() {
      filtered = surahs.where((surah) => (surah['name'] as String).contains(value)).toList();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('فهرس السور'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: TextField(
                controller: search,
                onChanged: filter,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  hintText: 'ابحث عن سورة',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
              : ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final surah = filtered[index];
                    return Card(
                      child: ListTile(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => QuranReaderScreen(
                              initialPage: surah['start_page'] as int,
                            ),
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          child: Text('${surah['number']}'),
                        ),
                        title: Text(
                          surah['name'] as String,
                          style: const TextStyle(fontFamily: 'Amiri', fontSize: 22),
                        ),
                        subtitle: Text(
                          '${surah['ayah_count']} آية • ${surah['revelation_type']}',
                        ),
                        trailing: const Icon(Icons.chevron_left),
                      ),
                    );
                  },
                ),
        ),
      );
}
