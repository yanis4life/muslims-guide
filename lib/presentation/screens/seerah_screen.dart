import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/seed_data.dart';

class SeerahScreen extends StatefulWidget {
  const SeerahScreen({super.key});

  @override
  State<SeerahScreen> createState() => _SeerahScreenState();
}

class _SeerahScreenState extends State<SeerahScreen> {
  final TextEditingController search = TextEditingController();
  String query = '';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = prophets
        .where((prophet) => (prophet['name'] as String).contains(query))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('السيرة النبوية'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: TextField(
              controller: search,
              onChanged: (value) => setState(() => query = value),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'ابحث عن نبي',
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
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final prophet = list[index];
            return Card(
              child: ExpansionTile(
                title: Text(
                  prophet['name'] as String,
                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 21),
                ),
                subtitle: Text(prophet['period'] as String),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                children: [
                  Text(prophet['events'] as String, style: const TextStyle(height: 1.8)),
                  const SizedBox(height: 8),
                  Text(
                    'آيات مرجعية: ${prophet['verses']}',
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
