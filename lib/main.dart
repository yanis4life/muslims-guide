import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_theme.dart';
import 'data/audio_service_handler.dart';
import 'presentation/screens/home_screen.dart';

final quranAudioHandler = QuranAudioHandler();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  currentAudioHandler = quranAudioHandler;
  await AudioService.init(
    builder: () => quranAudioHandler,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.kakarotpy.muslimsguide.audio',
      androidNotificationChannelName: 'تشغيل القرآن',
      androidNotificationOngoing: true,
    ),
  );
  runApp(const ProviderScope(child: DalilAlMuslimApp()));
}

class DalilAlMuslimApp extends StatelessWidget {
  const DalilAlMuslimApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'دليل المسلم',
        theme: AppTheme.light,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const MainShell(),
      );
}
