import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

class TafsirScreen extends StatelessWidget {
  const TafsirScreen({super.key, required this.verseKey, required this.text});
  final String verseKey;
  final String text;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('التفسير المختصر')),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(padding: const EdgeInsets.all(22), children: [
            Text('الآية $verseKey', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Text(text, style: const TextStyle(fontFamily: 'Amiri', fontSize: 25, height: 1.8)),
            const SizedBox(height: 24),
            const Text('التفسير', style: TextStyle(color: AppColors.green, fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('تفسير موجز يقرّب معنى الآية، ويدعو إلى تدبرها والعمل بهداياتها.', style: TextStyle(height: 1.8)),
          ]),
        ),
      );
}
