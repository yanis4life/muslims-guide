import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/seed_data.dart';
import '../../core/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AthkarScreen extends ConsumerStatefulWidget { const AthkarScreen({super.key}); @override ConsumerState<AthkarScreen> createState() => _AthkarScreenState(); }
class _AthkarScreenState extends ConsumerState<AthkarScreen> {
  final counts = <String, int>{};
  @override void initState() { super.initState(); counts.addAll(ref.read(localStoreProvider).athkarCounts); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الأذكار')), body: Directionality(textDirection: TextDirection.rtl, child: ListView(padding: const EdgeInsets.all(18), children: athkarCategories.map((category) => Card(margin: const EdgeInsets.only(bottom: 14), child: ExpansionTile(title: Text(category['title'] as String, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green)), children: (category['items'] as List).asMap().entries.map((entry) { final id = '${category['title']}-${entry.key}'; final item = entry.value as Map; final count = counts[id] ?? 0; final target = item['count'] as int; return Padding(padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item['text'] as String, style: const TextStyle(fontFamily: 'Amiri', fontSize: 20, height: 1.8)), const SizedBox(height: 8), Text('الفضل: ${item['virtue']}', style: const TextStyle(color: AppColors.muted, height: 1.6)), const SizedBox(height: 12), Row(children: [Text('$count / $target', style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w800)), const Spacer(), FilledButton(onPressed: count < target ? () { setState(() => counts[id] = count + 1); ref.read(localStoreProvider).setDhikrCount(id, count + 1); } : null, child: Text(count == target ? 'تم' : 'تسبيح'))]) ])); }).toList()))).toList()))));
}
