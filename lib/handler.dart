import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'engine.dart';

/// Keeps the mix alive with the screen off and shows it on the lock screen.
class MixHandler extends BaseAudioHandler {
  final Mixer mixer;
  final String Function() title;
  bool _resumeAfterCall = false;

  MixHandler(this.mixer, this.title) {
    mixer.addListener(_publish);
    _publish();
    _initSession();
  }

  Future<void> _initSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    mixer.onWillPlay = () => session.setActive(true);
    session.interruptionEventStream.listen((e) async {
      if (e.type == AudioInterruptionType.duck) return mixer.duck(e.begin);
      if (e.begin) {
        final was = mixer.playing;
        await mixer.pause();
        _resumeAfterCall = was && e.type == AudioInterruptionType.pause;
      } else if (_resumeAfterCall) {
        _resumeAfterCall = false;
        await mixer.play();
      }
    });
    session.becomingNoisyEventStream.listen((_) => mixer.pause()); // headphones unplugged
  }

  void _publish() {
    if (mixer.isEmpty) {
      playbackState.add(PlaybackState());
      return;
    }
    final t = title();
    if (mediaItem.value?.title != t) mediaItem.add(MediaItem(id: 'mix', title: t, artist: 'Rainmio'));
    final s = playbackState.value;
    if (s.playing == mixer.playing && s.processingState == AudioProcessingState.ready) return;
    playbackState.add(PlaybackState(
      controls: [mixer.playing ? MediaControl.pause : MediaControl.play, MediaControl.stop],
      androidCompactActionIndices: const [0],
      processingState: AudioProcessingState.ready,
      playing: mixer.playing,
    ));
  }

  @override
  Future<void> play() => mixer.play();
  @override
  Future<void> pause() async {
    _resumeAfterCall = false;
    await mixer.pause();
  }

  @override
  Future<void> stop() async {
    _resumeAfterCall = false;
    await mixer.pause();
    playbackState.add(PlaybackState());
    await super.stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    if (!mixer.playing) await stop();
  }
}
