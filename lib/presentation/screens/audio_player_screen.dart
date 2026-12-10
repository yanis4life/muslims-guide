import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../data/audio_service_handler.dart';
import '../../data/seed_data.dart';

const surahNames = <String>[
  'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال',
  'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء',
  'الكهف', 'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء',
  'النمل', 'القصص', 'العنكبوت', 'الروم', 'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر',
  'يس', 'الصافات', 'ص', 'الزمر', 'غافر', 'فصلت', 'الشورى', 'الزخرف', 'الدخان',
  'الجاثية', 'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم',
  'القمر', 'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة', 'الصف',
  'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة',
  'المعارج', 'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات',
  'النبأ', 'النازعات', 'عبس', 'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج',
  'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد', 'الشمس', 'الليل', 'الضحى', 'الشرح',
  'التين', 'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر',
  'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
  'المسد', 'الإخلاص', 'الفلق', 'الناس',
];

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  String reciter = reciters.first['name'] as String;
  int surahNumber = 1;
  bool playing = false;
  bool loading = false;
  String? error;

  Future<void> _loadSurah({bool autoplay = true}) async {
    final handler = currentAudioHandler;
    if (handler == null) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final selectedReciter = reciters.firstWhere((item) => item['name'] == reciter);
      final paddedNumber = surahNumber.toString().padLeft(3, '0');
      final uri = Uri.parse('${selectedReciter['baseUrl']}$paddedNumber.mp3');
      await handler.setSurah(
        title: 'سورة ${surahNames[surahNumber - 1]} - $reciter',
        uri: uri,
      );
      if (autoplay) await handler.play();
      if (mounted) {
        setState(() {
          playing = autoplay;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          playing = false;
          loading = false;
          error = 'تعذر تشغيل التلاوة. تحقق من اتصال الإنترنت ثم أعد المحاولة.';
        });
      }
    }
  }

  Future<void> _togglePlayback() async {
    final handler = currentAudioHandler;
    if (handler == null || loading) return;
    if (playing) {
      await handler.pause();
      if (mounted) setState(() => playing = false);
    } else {
      await _loadSurah();
    }
  }

  Future<void> _changeSurah(int offset) async {
    final next = (surahNumber + offset).clamp(1, 114).toInt();
    if (next == surahNumber) return;
    setState(() => surahNumber = next);
    await _loadSurah();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الاستماع للقرآن')),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'القارئ',
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: reciter,
                items: [
                  for (final item in reciters)
                    DropdownMenuItem(
                      value: item['name'] as String,
                      child: Text(item['name'] as String),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => reciter = value);
                },
                decoration: const InputDecoration(
                  filled: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'السورة',
                style: TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                value: surahNumber,
                items: [
                  for (var index = 0; index < surahNames.length; index++)
                    DropdownMenuItem(
                      value: index + 1,
                      child: Text('${index + 1}. ${surahNames[index]}'),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => surahNumber = value);
                },
                decoration: const InputDecoration(
                  filled: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'سورة ${surahNames[surahNumber - 1]}',
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 26,
                          color: AppColors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(reciter, style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 18),
                      _buildSeekBar(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: loading ? null : () => _changeSurah(-1),
                            icon: const Icon(Icons.skip_previous_rounded, size: 32),
                          ),
                          const SizedBox(width: 20),
                          FilledButton(
                            onPressed: loading ? null : _togglePlayback,
                            style: FilledButton.styleFrom(
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(18),
                              backgroundColor: AppColors.green,
                            ),
                            child: loading
                                ? const SizedBox.square(
                                    dimension: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(playing ? Icons.pause : Icons.play_arrow, size: 30),
                          ),
                          const SizedBox(width: 20),
                          IconButton(
                            onPressed: loading ? null : () => _changeSurah(1),
                            icon: const Icon(Icons.skip_next_rounded, size: 32),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 16),
                Text(error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 16),
              const Text(
                'يمكن التحكم بالتشغيل من إشعار الوسائط أثناء استخدام تطبيقات أخرى.',
                style: TextStyle(color: AppColors.muted, height: 1.6),
              ),
            ],
          ),
        ),
      );

  Widget _buildSeekBar() {
    final handler = currentAudioHandler;
    if (handler == null) return const SizedBox.shrink();
    return StreamBuilder<Duration?>(
      stream: handler.durationStream,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;
        final max = duration.inMilliseconds.toDouble();
        if (max <= 0) {
          return const Slider(value: 0, onChanged: null, activeColor: AppColors.gold);
        }
        return StreamBuilder<Duration>(
          stream: handler.positionStream,
          initialData: Duration.zero,
          builder: (context, positionSnapshot) {
            final position = (positionSnapshot.data ?? Duration.zero)
                .inMilliseconds
                .toDouble()
                .clamp(0.0, max).toDouble();
            return Slider(
              value: position,
              min: 0,
              max: max,
              activeColor: AppColors.gold,
              onChanged: (value) => handler.seek(Duration(milliseconds: value.toInt())),
            );
          },
        );
      },
    );
  }
}
