import 'dart:io';
import 'package:fake_async/fake_async.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rainmio/ads.dart';
import 'package:rainmio/data.dart';
import 'package:rainmio/engine.dart';
import 'package:rainmio/l10n.dart';
import 'package:rainmio/main.dart';
import 'package:rainmio/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeClip implements SoundClip {
  static final all = <FakeClip>[];
  final starts = <Duration>[];
  bool playing = false, dead = false;
  double volume = 1;
  FakeClip() { all.add(this); }
  @override
  Future<void> load(String a) async {}
  @override
  Future<void> startAt(Duration p) async { starts.add(p); playing = true; }
  @override
  Future<void> resume() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> setVolume(double v) async => volume = v;
  @override
  Future<void> dispose() async { dead = true; playing = false; }
}

void main() {
  setUp(FakeClip.all.clear);

  test('every sound has a file, a name; every scene is valid', () {
    for (final s in sounds) {
      expect(File(s.asset).existsSync(), isTrue, reason: s.id);
      expect(allStrings, contains('s_${s.id}'));
    }
    expect(Directory('assets/audio').listSync().length, sounds.length);
    final py = File('tool/make_sounds.py').readAsStringSync();
    for (final s in sounds) {
      expect(py, contains('(${s.id},${s.seconds},'), reason: 'length of ${s.id}');
    }
    for (final s in scenes) {
      expect(s.mix.length, lessThanOrEqualTo(maxSounds));
      expect(s.mix.keys.every(soundById.containsKey), isTrue);
      expect(allStrings, contains('c_${s.code}'));
      expect(allStrings, contains('n_${s.code}'));
    }
  });

  test('all 8 languages are complete', () {
    allStrings.forEach((k, v) {
      expect(v.length, languages.length, reason: k);
      expect(v.every((s) => s.trim().isNotEmpty), isTrue, reason: k);
      for (final ph in ['{n}', '{name}']) {
        expect(v.map((s) => s.contains(ph)).toSet().length, 1, reason: '$k $ph');
      }
    });
  });

  test('loops overlap for a whole night without a hole', () => fakeAsync((a) {
        final m = Mixer(make: FakeClip.new, now: () => DateTime(2026).add(a.elapsed));
        m.toggle('rain');
        a.flushMicrotasks();
        expect(FakeClip.all[0].starts, [const Duration(seconds: 4)]);
        a.elapse(const Duration(hours: 8));
        final n = FakeClip.all.fold(0, (s, c) => s + c.starts.length);
        expect(n, closeTo(8 * 3600 / 45, 2)); // 49 s file, 4 s overlap
        expect(m.playing, isTrue);
        m.pause();
        a.flushMicrotasks();
      }));

  test('pause freezes the loop position and resume continues it', () => fakeAsync((a) {
        final m = Mixer(make: FakeClip.new);
        m.toggle('rain');
        a.elapse(const Duration(seconds: 10));
        m.pause();
        a.elapse(const Duration(minutes: 30));
        expect(FakeClip.all[1].starts, isEmpty);
        expect(FakeClip.all.any((c) => c.playing), isFalse);
        m.play();
        a.flushMicrotasks();
        expect(FakeClip.all[0].playing, isTrue);
        expect(FakeClip.all[1].playing, isFalse);
        m.pause();
        a.flushMicrotasks();
      }));

  test('sleep timer fades, stops, and restores the volume', () => fakeAsync((a) {
        final m = Mixer(make: FakeClip.new, now: () => DateTime(2026).add(a.elapsed));
        m.toggle('waves');
        a.flushMicrotasks();
        final full = FakeClip.all[0].volume;
        m.setTimer(const Duration(minutes: 15));
        a.elapse(const Duration(minutes: 14, seconds: 45));
        expect(FakeClip.all[0].volume, closeTo(full * .5, .03));
        a.elapse(const Duration(seconds: 16));
        expect(m.playing, isFalse);
        expect(m.timeLeft, isNull);
        expect(FakeClip.all[0].volume, full);
        expect(FakeClip.all.any((c) => c.playing), isFalse);
      }));

  test('at most five sounds, and removed players are released', () => fakeAsync((a) {
        final m = Mixer(make: FakeClip.new);
        for (final s in sounds.take(5)) { m.toggle(s.id); a.flushMicrotasks(); }
        ToggleResult? r;
        m.toggle('fan').then((v) => r = v);
        a.flushMicrotasks();
        expect(r, ToggleResult.full);
        m.playMix(scenes.first.mix, scene: 'VN');
        a.flushMicrotasks();
        expect(FakeClip.all.take(10).every((c) => c.dead), isTrue);
        expect(m.mix.keys, scenes.first.mix.keys);
        m.pause();
        a.flushMicrotasks();
      }));

  test('a video opens a sound for 24 hours', () async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 1, 1);
    final p = await SharedPreferences.getInstance();
    final s = Store(p, locksEnabled: true, now: () => now);
    expect(s.isOpen('rain'), isTrue);
    expect(s.isOpen('coqui'), isFalse);
    s.unlock(['coqui']);
    expect(Store(p, locksEnabled: true, now: () => now).isOpen('coqui'), isTrue);
    now = now.add(const Duration(hours: 25));
    expect(s.isOpen('coqui'), isFalse);
    final jp = Store(p, locksEnabled: true, country: 'JP', now: () => now);
    expect(jp.locked(sceneByCode['JP']!.mix.keys), isEmpty);
    expect(jp.isOpen('coqui'), isFalse);
    expect(Store(p, locksEnabled: false).isOpen('coqui'), isTrue);
  });

  for (final lang in languages) {
    testWidgets('screens fit a small phone in $lang', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'lang': lang});
      final store = Store(await SharedPreferences.getInstance(), locksEnabled: true);
      final m = Mixer(make: FakeClip.new);
      final l = L(lang);
      await t.pumpWidget(RainmioApp(store: store, mixer: m, ads: Ads()));
      m.restore(scenes.first.mix, scene: 'VN');
      await t.pump();
      expect(find.text(l('n_VN')), findsWidgets);
      await t.tap(find.text(l('tab_sounds')));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(l('timer')));
      await t.pumpAndSettle();
      expect(find.text(l('timer_note')), findsOneWidget);
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(l('mixer')).last);
      await t.pumpAndSettle();
      expect(find.byType(Slider), findsNWidgets(3));
      await t.tapAt(const Offset(10, 10));
      await t.pumpAndSettle();
      await t.tap(find.text(l('tab_mixes')));
      await t.pumpAndSettle();
      expect(find.text(l('no_mixes')), findsOneWidget);
    });
  }

  testWidgets('a locked country asks for a video, and opens free when none is available', (t) async {
    SharedPreferences.setMockInitialValues({'lang': 'en'});
    final store = Store(await SharedPreferences.getInstance(), locksEnabled: true);
    final m = Mixer(make: FakeClip.new);
    await t.pumpWidget(RainmioApp(store: store, mixer: m, ads: Ads()));
    await t.tap(find.text('Japan'));
    await t.pumpAndSettle();
    expect(find.text('Open Japan'), findsOneWidget);
    expect(m.isEmpty, isTrue);
    await t.tap(find.text('Watch video'));
    await t.pumpAndSettle();
    expect(m.sceneCode, 'JP');
    expect(m.playing, isTrue);
    await m.pause();
    await t.pumpAndSettle();
  });
}
