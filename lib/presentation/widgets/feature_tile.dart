import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class FeatureTile extends StatelessWidget {
  const FeatureTile({super.key, required this.title, required this.subtitle, required this.icon, required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(textDirection: TextDirection.rtl, children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.green.withOpacity(.09), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: AppColors.green)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12))])),
          const Icon(Icons.chevron_left, color: AppColors.gold),
        ]),
      ),
    ),
  );
}
