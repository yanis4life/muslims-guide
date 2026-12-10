import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.green)),
      const Spacer(),
      if (action != null) TextButton(onPressed: onAction, child: Text(action!, style: const TextStyle(color: AppColors.green))),
    ],
  );
}
