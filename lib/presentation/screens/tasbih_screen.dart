import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_providers.dart';
import '../../core/app_theme.dart';

class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen> {
  String selected = 'سبحان الله';
  final Map<String, int> presets = const {
    'سبحان الله': 33,
    'الحمد لله': 33,
    'الله أكبر': 34,
    'لا إله إلا الله': 100,
  };

  Future<void> _confirmReset() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة التعيين'),
        content: const Text('هل تريد تصفير عدّاد هذه الجلسة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (shouldReset == true) ref.read(tasbihProvider.notifier).reset();
  }

  void _increment() {
    HapticFeedback.lightImpact();
    ref.read(tasbihProvider.notifier).increment();
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(tasbihProvider);
    final total = ref.watch(localStoreProvider).lifetimeCount;
    return Scaffold(
      appBar: AppBar(
        title: const Text('عداد التسبيح'),
        actions: [
          IconButton(onPressed: _confirmReset, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  itemCount: presets.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final name = presets.keys.elementAt(index);
                    return ChoiceChip(
                      label: Text('$name  ${presets[name]}'),
                      selected: selected == name,
                      onSelected: (_) => setState(() => selected = name),
                    );
                  },
                ),
              ),
              const Spacer(),
              Text(
                selected,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 32,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 18),
              Semantics(
                button: true,
                label: 'زيادة العداد',
                child: Material(
                  color: AppColors.green,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _increment,
                    child: Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gold, width: 8),
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 62,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'الهدف المقترح: ${presets[selected]}',
                style: const TextStyle(color: AppColors.muted),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    const Text('المجموع الكلي', style: TextStyle(color: AppColors.muted)),
                    const Spacer(),
                    Text(
                      '$total',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.green,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
