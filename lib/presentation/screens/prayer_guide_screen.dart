import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/seed_data.dart';

class PrayerGuideScreen extends StatelessWidget {
  const PrayerGuideScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('كيفية الصلاة')),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: prayerSteps.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final step = prayerSteps[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.white,
                            child: Text('${index + 1}'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(step['description'] as String, style: const TextStyle(height: 1.8)),
                      const SizedBox(height: 10),
                      Text(
                        step['hadith'] as String,
                        style: const TextStyle(
                          color: AppColors.muted,
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
}
