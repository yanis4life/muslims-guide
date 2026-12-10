import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_providers.dart';
import '../../core/app_theme.dart';
import '../../data/seed_data.dart';
import '../widgets/feature_tile.dart';
import '../widgets/section_header.dart';
import 'athkar_screen.dart';
import 'audio_player_screen.dart';
import 'hadith_screen.dart';
import 'index_screen.dart';
import 'prayer_guide_screen.dart';
import 'quran_reader_screen.dart';
import 'seerah_screen.dart';
import 'tasbih_screen.dart';
import 'tajweed_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onOpenIndex});
  final VoidCallback onOpenIndex;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(lastPageProvider);
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 26), children: [
      Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('السلام عليكم', style: TextStyle(color: AppColors.muted, fontSize: 14)), SizedBox(height: 3), Text('دليل المسلم', style: TextStyle(color: AppColors.green, fontSize: 28, fontWeight: FontWeight.w800))])), IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none, color: AppColors.green))]),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('وردك اليومي', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)), const SizedBox(height: 8), const Text('اقرأ بتدبر، وابدأ يومك بآية', style: TextStyle(color: Colors.white, fontFamily: 'Amiri', fontSize: 24)), const SizedBox(height: 16), Row(children: [FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuranReaderScreen(initialPage: page))), style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.green), child: const Text('متابعة القراءة')), const Spacer(), Text('صفحة $page', style: const TextStyle(color: Colors.white70))])])),
      const SizedBox(height: 28),
      SectionHeader(title: 'الوصول السريع', action: 'الفهرس', onAction: onOpenIndex),
      const SizedBox(height: 10),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.45, children: [FeatureTile(title: 'القرآن الكريم', subtitle: 'قراءة وتدبر', icon: Icons.menu_book_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuranReaderScreen(initialPage: page)))), FeatureTile(title: 'الأذكار', subtitle: 'حصن المسلم', icon: Icons.wb_sunny_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AthkarScreen()))), FeatureTile(title: 'التسبيح', subtitle: 'عداد إلكتروني', icon: Icons.touch_app_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasbihScreen()))), FeatureTile(title: 'الصلاة', subtitle: 'دليل عملي', icon: Icons.self_improvement_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrayerGuideScreen()))) ]),
      const SizedBox(height: 24),
      const SectionHeader(title: 'محتوى إيماني'),
      const SizedBox(height: 10),
      FeatureTile(title: 'السيرة النبوية', subtitle: 'قصص الأنبياء من آدم إلى محمد', icon: Icons.history_edu_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SeerahScreen()))),
      const SizedBox(height: 10),
      FeatureTile(title: 'أحاديث الرسول', subtitle: 'أحاديث صحيحة مع الشرح', icon: Icons.format_quote_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HadithScreen()))),
      const SizedBox(height: 10),
      FeatureTile(title: 'تعليم التجويد', subtitle: 'قواعد وأمثلة تطبيقية', icon: Icons.record_voice_over_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TajweedScreen()))),
      const SizedBox(height: 10),
      FeatureTile(title: 'الاستماع للقرآن', subtitle: 'خمسة قراء مع تشغيل مستمر', icon: Icons.headphones_outlined, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AudioPlayerScreen()))),
    ]));
  }
}

class MainShell extends StatefulWidget { const MainShell({super.key}); @override State<MainShell> createState() => _MainShellState(); }
class _MainShellState extends State<MainShell> { int selected = 0; @override Widget build(BuildContext context) { final pages = [HomeScreen(onOpenIndex: () => setState(() => selected = 1)), const IndexScreen(), const AthkarScreen(), const TasbihScreen()]; return Scaffold(body: IndexedStack(index: selected, children: pages), bottomNavigationBar: NavigationBar(selectedIndex: selected, onDestinationSelected: (value) => setState(() => selected = value), destinations: const [NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'), NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'الفهرس'), NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: 'الأذكار'), NavigationDestination(icon: Icon(Icons.touch_app_outlined), selectedIcon: Icon(Icons.touch_app), label: 'التسبيح') ])); } }
