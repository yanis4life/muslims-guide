import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/quran_repository.dart';
import 'quran_reader_screen.dart';

class IndexScreen extends StatefulWidget { const IndexScreen({super.key}); @override State<IndexScreen> createState() => _IndexScreenState(); }
class _IndexScreenState extends State<IndexScreen> {
  final repository = QuranRepository();
  List<Map<String, dynamic>> surahs = [];
  List<Map<String, dynamic>> filtered = [];
  final search = TextEditingController();
  @override void initState() { super.initState(); repository.loadIndex().then((value) { if (mounted) setState(() { surahs = value; filtered = value; }); }); }
  void filter(String value) => setState(() => filtered = surahs.where((s) => (s['name'] as String).contains(value)).toList());
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('فهرس السور'), bottom: PreferredSize(preferredSize: const Size.fromHeight(64), child: Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), child: TextField(controller: search, onChanged: filter, textDirection: TextDirection.rtl, decoration: InputDecoration(hintText: 'ابحث عن سورة', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none))))), body: Directionality(textDirection: TextDirection.rtl, child: ListView.separated(padding: const EdgeInsets.all(18), itemCount: filtered.length, separatorBuilder: (_, __) => const SizedBox(height: 8), itemBuilder: (_, index) { final s = filtered[index]; return Card(child: ListTile(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuranReaderScreen(initialPage: s['start_page'] as int))), leading: CircleAvatar(backgroundColor: AppColors.green, foregroundColor: Colors.white, child: Text('${s['number']}')), title: Text(s['name'], style: const TextStyle(fontFamily: 'Amiri', fontSize: 22)), subtitle: Text('${s['ayah_count']} آية • ${s['revelation_type']}'), trailing: const Icon(Icons.chevron_left))); }))); }
}
