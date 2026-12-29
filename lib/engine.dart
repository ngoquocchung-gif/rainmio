import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'data.dart';

/// Seconds of fade baked into both ends of every audio file.
const fadeSeconds = 4;
const maxSounds = 5;
const timerFade = Duration(seconds: 30);

abstract class SoundClip {
  Future<void> load(String asset);
  Future<void> startAt(Duration position);
  Future<void> resume();
  Future<void> pause();
  Future<void> setVolume(double v);
  Future<void> dispose();
}

class JustAudioClip implements SoundClip {
  // Audio focus is handled once for the whole mix (see handler.dart).
  final _p = AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false);
  @override
  Future<void> load(String asset) => _p.setAsset(asset);
  @override
  Future<void> startAt(Duration position) async {
    await _p.pause();
    await _p.seek(position);
    unawaited(_p.play());
  }

  @override
  Future<void> resume() async {
    if (_p.processingState != ProcessingState.completed) unawaited(_p.play());
  }

  @override
  Future<void> pause() => _p.pause();
  @override
  Future<void> setVolume(double v) => _p.setVolume(v);
  @override
  Future<void> dispose() => _p.dispose();
}

/// Plays one sound forever by overlapping two copies of the same file.
/// The files fade in and out themselves, so there is no gap and no click.
class Voice {
  final Sound sound;
  final List<SoundClip> _clips;
  double volume;
  double _gain = 0;
  int _current = 0;
  bool _overlapping = false, _ready = false, _wanted = false, _dead = false;
  Timer? _next;
  final _since = Stopwatch();
  Duration _left = Duration.zero;

  Voice(this.sound, this.volume, SoundClip Function() make) : _clips = [make(), make()];

  Duration get _step => Duration(seconds: sound.seconds - fadeSeconds);

  Future<void> load() async {
    await Future.wait(_clips.map((c) => c.load(sound.asset)));
    if (_dead) return;
    _ready = true;
    if (_wanted) await _begin();
  }

  Future<void> _begin() async {
    _wanted = true;
    _left = _step - const Duration(seconds: fadeSeconds);
    _arm();
    await _start(const Duration(seconds: fadeSeconds)); // skip the file's slow fade-in
  }

  Future<void> _start(Duration at) async {
    final c = _clips[_current];
    try {
      await c.startAt(at);
      if (!_wanted && !_dead) await c.pause(); // paused while starting
    } catch (e) {
      if (!_dead) debugPrint('${sound.id}: $e');
    }
  }

  void _arm() {
    _next?.cancel();
    _since
      ..reset()
      ..start();
    _next = Timer(_left, _swap);
  }

  void _swap() {
    _current = 1 - _current;
    _overlapping = true;
    _left = _step;
    _arm();
    unawaited(_start(Duration.zero));
  }

  Future<void> play() async {
    if (_wanted) return;
    _wanted = true;
    if (!_ready) return;
    if (_left == Duration.zero) return _begin();
    _arm();
    await Future.wait([_clips[_current].resume(), if (_overlapping) _clips[1 - _current].resume()]);
  }

  Future<void> pause() async {
    if (!_wanted) return;
    _wanted = false;
    _next?.cancel();
    if (_since.isRunning) {
      _since.stop();
      _left -= _since.elapsed;
      if (_left <= Duration.zero) _left = const Duration(milliseconds: 1);
    }
    await Future.wait(_clips.map((c) => c.pause()));
  }

  Future<void> applyGain(double gain) async {
    _gain = gain;
    final v = (volume * volume * _gain).clamp(0.0, 1.0);
    await Future.wait(_clips.map((c) => c.setVolume(v)));
  }

  Future<void> dispose() async {
    _dead = true;
    _wanted = false;
    _next?.cancel();
    await Future.wait(_clips.map((c) => c.dispose()));
  }
}

enum ToggleResult { added, removed, full }

class Mixer extends ChangeNotifier {
  final SoundClip Function() _make;
  final DateTime Function() _now;
  Mixer({SoundClip Function()? make, DateTime Function()? now})
      : _make = make ?? JustAudioClip.new,
        _now = now ?? DateTime.now;

  final Map<String, Voice> _voices = {};
  bool _playing = false;
  double _duck = 1, _fade = 1;
  DateTime? _endAt;
  Timer? _tick;
  String? sceneCode;

  /// Called when playback starts, so the app can take audio focus.
  Future<bool> Function()? onWillPlay;

  bool get playing => _playing;
  bool get isEmpty => _voices.isEmpty;
  Map<String, double> get mix => {for (final v in _voices.values) v.sound.id: v.volume};
  bool has(String id) => _voices.containsKey(id);
  Duration? get timeLeft => _endAt?.difference(_now());

  void _applyAll() {
    for (final v in _voices.values) {
      unawaited(v.applyGain(_duck * _fade));
    }
  }

  void _add(String id, double volume) {
    final v = Voice(soundById[id]!, volume, _make);
    _voices[id] = v;
    unawaited(v.applyGain(_duck * _fade));
    unawaited(v.load().catchError((Object e) {
      debugPrint('Cannot load $id: $e');
      if (_voices[id] == v) {
        _voices.remove(id);
        unawaited(v.dispose());
        notifyListeners();
      }
    }));
    if (_playing) unawaited(v.play());
  }

  Future<ToggleResult> toggle(String id) async {
    sceneCode = null;
    final old = _voices.remove(id);
    if (old != null) {
      unawaited(old.dispose());
      if (_voices.isEmpty) await pause();
      notifyListeners();
      return ToggleResult.removed;
    }
    if (_voices.length >= maxSounds) return ToggleResult.full;
    _add(id, .6);
    await play();
    return ToggleResult.added;
  }

  void _replace(Map<String, double> mix, String? scene) {
    for (final v in _voices.values) {
      unawaited(v.dispose());
    }
    _voices.clear();
    sceneCode = scene;
    for (final e in mix.entries.where((e) => soundById.containsKey(e.key)).take(maxSounds)) {
      _add(e.key, e.value.clamp(0.0, 1.0));
    }
    notifyListeners();
  }

  Future<void> playMix(Map<String, double> mix, {String? scene}) async {
    _replace(mix, scene);
    await play();
  }

  /// Puts a mix in the player without starting it.
  void restore(Map<String, double> mix, {String? scene}) => _replace(mix, scene);

  void setVolume(String id, double v) {
    final voice = _voices[id];
    if (voice == null) return;
    voice.volume = v;
    unawaited(voice.applyGain(_duck * _fade));
    notifyListeners();
  }

  Future<void> play() async {
    if (_voices.isEmpty) return;
    if (!_playing) {
      if (onWillPlay != null && !await onWillPlay!()) return;
      _playing = true;
    }
    for (final v in _voices.values.toList()) {
      unawaited(v.play());
    }
    notifyListeners();
  }

  Future<void> pause() async {
    if (!_playing) return;
    _playing = false;
    await Future.wait(_voices.values.map((v) => v.pause()).toList());
    notifyListeners();
  }

  void duck(bool on) {
    _duck = on ? .3 : 1;
    _applyAll();
  }

  /// null switches the sleep timer off.
  void setTimer(Duration? d) {
    _tick?.cancel();
    _endAt = d == null ? null : _now().add(d);
    if (_fade != 1) {
      _fade = 1;
      _applyAll();
    }
    if (d != null) _tick = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    notifyListeners();
  }

  Future<void> _onTick() async {
    final left = timeLeft;
    if (left == null) return;
    if (left <= Duration.zero) {
      _tick?.cancel();
      _endAt = null;
      await pause();
      _fade = 1;
      _applyAll();
    } else if (left < timerFade) {
      _fade = left.inMilliseconds / timerFade.inMilliseconds;
      _applyAll();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    for (final v in _voices.values) {
      unawaited(v.dispose());
    }
    super.dispose();
  }
}
