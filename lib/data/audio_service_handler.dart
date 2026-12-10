import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

QuranAudioHandler? currentAudioHandler;

class QuranAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  QuranAudioHandler() {
    _player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    _player.currentIndexStream.listen((index) {
      if (index != null) mediaItem.add(queue.value[index]);
    });
  }
  final AudioPlayer _player = AudioPlayer();
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;

  Future<void> setSurah({required String title, required Uri uri}) async {
    await _player.setAudioSource(AudioSource.uri(uri, tag: MediaItem(id: uri.toString(), title: title)));
    mediaItem.add(MediaItem(id: uri.toString(), title: title, duration: _player.duration));
  }
  @override Future<void> play() => _player.play();
  @override Future<void> pause() => _player.pause();
  @override Future<void> seek(Duration position) => _player.seek(position);
  @override Future<void> stop() async { await _player.stop(); await super.stop(); }
  PlaybackState _transformEvent(PlaybackEvent event) => PlaybackState(
    controls: [if (_player.playing) MediaControl.pause else MediaControl.play, MediaControl.stop],
    systemActions: const {MediaAction.seek},
    androidCompactActionIndices: const [0, 1],
    processingState: const {ProcessingState.idle: AudioProcessingState.idle, ProcessingState.loading: AudioProcessingState.loading, ProcessingState.buffering: AudioProcessingState.buffering, ProcessingState.ready: AudioProcessingState.ready, ProcessingState.completed: AudioProcessingState.completed}[_player.processingState]!,
    playing: _player.playing,
    updatePosition: _player.position,
    bufferedPosition: _player.bufferedPosition,
    speed: _player.speed,
    queueIndex: event.currentIndex,
  );
}
