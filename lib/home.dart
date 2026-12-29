import 'dart:math';
import 'dart:ui' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ads.dart';
import 'data.dart';
import 'engine.dart';
import 'l10n.dart';
import 'main.dart';
import 'store.dart';

const _privacyBase =
    String.fromEnvironment('PRIVACY_URL', defaultValue: 'https://ngoquocchung-gif.github.io/rainmio/{lang}/privacy-policy.html');

class Home extends StatefulWidget {
  final Store store;
  final Mixer mixer;
  final Ads ads;
  final L l;
  const Home({super.key, required this.store, required this.mixer, required this.ads, required this.l});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool _busy = false;
  L get l => widget.l;
  Store get store => widget.store;
  Mixer get mixer => widget.mixer;

  @override
  void initState() {
    super.initState();
    mixer.addListener(_remember);
  }

  @override
  void dispose() {
    mixer.removeListener(_remember);
    super.dispose();
  }

  void _remember() {
    if (!mixer.isEmpty && mixer.timeLeft == null) store.saveLast(mixer.mix, mixer.sceneCode);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  /// True when every sound may be used. Offers one video if some are locked.
  Future<bool> _ensureOpen(Iterable<String> ids, String name) async {
    final locked = store.locked(ids).toList();
    if (locked.isEmpty) return true;
    if (_busy) return false;
    final yes = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => _Sheet(children: [
        Text(l('unlock_title', {'name': name}), style: Theme.of(c).textTheme.titleLarge),
        const SizedBox(height: 10),
        Text(l('unlock_body'), style: const TextStyle(color: Colors.white70, height: 1.4)),
        const SizedBox(height: 20),
        FilledButton.icon(
            onPressed: () => Navigator.pop(c, true), icon: const Icon(Icons.play_circle_outline), label: Text(l('watch'))),
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l('not_now'))),
      ]),
    );
    if (yes != true || !mounted) return false;
    setState(() => _busy = true);
    final wasPlaying = mixer.playing;
    await mixer.pause();
    final result = await widget.ads.showRewarded();
    if (!mounted) return false;
    setState(() => _busy = false);
    if (result == RewardResult.skipped) {
      if (wasPlaying) await mixer.play();
      _say(l('skipped'));
      return false;
    }
    if (result == RewardResult.unavailable) _say(l('no_video'));
    store.unlock(locked);
    if (wasPlaying) await mixer.play();
    return true;
  }

  Future<void> _tapScene(Scene s) async {
    if (mixer.sceneCode == s.code) return mixer.playing ? mixer.pause() : mixer.play();
    if (await _ensureOpen(s.mix.keys, l('c_${s.code}'))) await mixer.playMix(s.mix, scene: s.code);
  }

  Future<void> _tapSound(Sound s) async {
    if (!mixer.has(s.id) && !await _ensureOpen([s.id], l('s_${s.id}'))) return;
    if (await mixer.toggle(s.id) == ToggleResult.full) _say(l('full'));
  }

  Future<void> _tapMix(SavedMix m) async {
    if (await _ensureOpen(m.mix.keys.where(soundById.containsKey), m.name)) await mixer.playMix(m.mix);
  }

  Future<void> _saveMix() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l('save_mix')),
        content: TextField(
            controller: c, autofocus: true, maxLength: 30, decoration: InputDecoration(labelText: l('mix_name')),
            onSubmitted: (v) => Navigator.pop(d, v)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l('not_now'))),
          FilledButton(onPressed: () => Navigator.pop(d, c.text), child: Text(l('save'))),
        ],
      ),
    );
    if (name == null || mixer.isEmpty || !mounted) return;
    store.addMix(SavedMix(name.trim().isEmpty ? mixTitle(mixer, l) : name.trim(), mixer.mix));
    _say(l('saved'));
  }

  void _openMixer() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => ListenableBuilder(
          listenable: mixer,
          builder: (_, _) => _Sheet(children: [
            Text(l('mixer'), style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final e in mixer.mix.entries)
              Row(children: [
                Icon(soundById[e.key]!.icon, color: Colors.white70),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(padding: const EdgeInsets.only(left: 12, top: 6), child: Text(l('s_${e.key}'))),
                    Slider(value: e.value, onChanged: (v) => mixer.setVolume(e.key, v), semanticFormatterCallback: (v) => '${(v * 100).round()}%'),
                  ]),
                ),
                IconButton(
                    tooltip: l('delete'), onPressed: () => mixer.toggle(e.key), icon: const Icon(Icons.close, size: 20)),
              ]),
            const SizedBox(height: 12),
            OutlinedButton.icon(
                onPressed: mixer.isEmpty ? null : () { Navigator.pop(c); _saveMix(); },
                icon: const Icon(Icons.bookmark_add_outlined), label: Text(l('save_mix'))),
          ]),
        ),
      );

  void _openTimer() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => _Sheet(children: [
          Text(l('timer'), style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l('timer_note'), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final m in const [15, 30, 45, 60, 120, 240, 480])
              ActionChip(
                  label: Text(l.duration(Duration(minutes: m))),
                  onPressed: () { mixer.setTimer(Duration(minutes: m)); Navigator.pop(c); }),
            ActionChip(label: Text(l('timer_off')), onPressed: () { mixer.setTimer(null); Navigator.pop(c); }),
          ]),
        ]),
      );

  void _openSettings() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => _Sheet(children: [
          Text(l('settings'), style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 12),
          Text(l('language'), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ChoiceChip(
                label: Text(l('system')), selected: store.language == null,
                onSelected: (_) { store.setLanguage(null); Navigator.pop(c); }),
            for (var i = 0; i < languages.length; i++)
              ChoiceChip(
                  label: Text(languageNames[i]), selected: store.language == languages[i],
                  onSelected: (_) { store.setLanguage(languages[i]); Navigator.pop(c); }),
          ]),
          const SizedBox(height: 12),
          ListTile(
              contentPadding: EdgeInsets.zero, leading: const Icon(Icons.shield_outlined), title: Text(l('privacy')),
              onTap: () => launchUrl(Uri.parse(_privacyBase.replaceAll('{lang}', l.code)), mode: LaunchMode.externalApplication)),
          if (widget.ads.privacyOptions.value)
            ListTile(
                contentPadding: EdgeInsets.zero, leading: const Icon(Icons.tune), title: Text(l('ad_choices')),
                onTap: widget.ads.showPrivacyOptions),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _NightPainter()))),
          SafeArea(
            child: ListenableBuilder(
              listenable: mixer,
              builder: (_, _) => Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
                  child: Row(children: [
                    const Text('Rainmio', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: .2)),
                    const Spacer(),
                    IconButton(tooltip: l('settings'), onPressed: _openSettings, icon: const Icon(Icons.settings_outlined)),
                  ]),
                ),
                TabBar(dividerColor: Colors.white12, tabs: [
                  for (final k in const ['tab_world', 'tab_sounds', 'tab_mixes'])
                    Tab(child: FittedBox(child: Text(l(k), style: const TextStyle(fontSize: 15)))),
                ]),
                Expanded(child: TabBarView(children: [_world(), _sounds(), _mixes()])),
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                if (!mixer.isEmpty) _playerBar(),
                BannerStrip(widget.ads),
                const SizedBox(height: 4),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _world() {
    final list = scenesFor(PlatformDispatcher.instance.locale.countryCode);
    return CustomScrollView(key: const PageStorageKey('world'), slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        sliver: SliverToBoxAdapter(child: Text(l('world_hint'), style: const TextStyle(fontSize: 17, color: Colors.white70))),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 230, mainAxisExtent: 156, crossAxisSpacing: 12, mainAxisSpacing: 12),
          delegate: SliverChildBuilderDelegate((_, i) {
            final s = list[i], on = mixer.sceneCode == s.code, locked = store.locked(s.mix.keys).isNotEmpty;
            return Semantics(
              button: true,
              selected: on,
              child: Material(
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: on ? Theme.of(context).colorScheme.primary : Colors.white10, width: on ? 2 : 1)),
                child: Ink(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: s.colors)),
                  child: InkWell(
                    onTap: () => _tapScene(s),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(s.flag, style: const TextStyle(fontSize: 26)),
                          const Spacer(),
                          Icon(on && mixer.playing ? Icons.pause : locked && !on ? Icons.lock_outline : Icons.play_arrow,
                              size: 22, color: Colors.white.withValues(alpha: .85)),
                        ]),
                        const Spacer(),
                        Text(l('c_${s.code}'), maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Colors.white70)),
                        const SizedBox(height: 2),
                        Text(l('n_${s.code}'), maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15.5, height: 1.2, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
              ),
            );
          }, childCount: list.length),
        ),
      ),
    ]);
  }

  Widget _sounds() => CustomScrollView(key: const PageStorageKey('sounds'), slivers: [
        for (final g in Group.values) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
                child: Text(l('g_${g.name}'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120, mainAxisExtent: 118),
              delegate: SliverChildListDelegate([for (final s in sounds.where((s) => s.group == g)) _soundButton(s)]),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ]);

  Widget _soundButton(Sound s) {
    final on = mixer.has(s.id), p = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _tapSound(s),
        child: Column(children: [
          const SizedBox(height: 4),
          Stack(clipBehavior: Clip.none, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 64, height: 64,
              decoration: BoxDecoration(shape: BoxShape.circle, color: on ? p : Colors.white.withValues(alpha: .08)),
              child: Icon(s.icon, size: 28, color: on ? Theme.of(context).colorScheme.onPrimary : Colors.white),
            ),
            if (!store.isOpen(s.id))
              const Positioned(
                  right: -2, bottom: -2,
                  child: CircleAvatar(radius: 11, backgroundColor: Color(0xFF2A3358), child: Icon(Icons.lock, size: 12, color: Colors.white))),
          ]),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(l('s_${s.id}'), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, height: 1.15)),
          ),
        ]),
      ),
    );
  }

  Widget _mixes() => store.mixes.isEmpty
      ? Center(
          child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(l('no_mixes'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.4))))
      : ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
          for (final m in store.mixes)
            ListTile(
              onTap: () => _tapMix(m),
              leading: const CircleAvatar(backgroundColor: Colors.white12, child: Icon(Icons.play_arrow, color: Colors.white)),
              title: Text(m.name),
              subtitle: Text(m.mix.keys.where(soundById.containsKey).map((i) => l('s_$i')).join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: IconButton(tooltip: l('delete'), icon: const Icon(Icons.delete_outline), onPressed: () => store.removeMix(m)),
            ),
        ]);

  Widget _playerBar() {
    final left = mixer.timeLeft;
    final sub = left == null || left.isNegative
        ? mixer.mix.keys.map((i) => l('s_$i')).join(' · ')
        : '${left.inHours > 0 ? '${left.inHours}:' : ''}${'${left.inMinutes % 60}'.padLeft(2, '0')}:${'${left.inSeconds % 60}'.padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      decoration: BoxDecoration(
          color: const Color(0xFF222B4D), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white10)),
      child: Row(children: [
        IconButton.filled(
            tooltip: l(mixer.playing ? 'pause' : 'play'), iconSize: 28,
            onPressed: () => mixer.playing ? mixer.pause() : mixer.play(),
            icon: Icon(mixer.playing ? Icons.pause : Icons.play_arrow)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(mixTitle(mixer, l), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
          ]),
        ),
        IconButton(tooltip: l('timer'), onPressed: _openTimer, icon: Icon(left == null ? Icons.timer_outlined : Icons.timer)),
        IconButton(tooltip: l('mixer'), onPressed: _openMixer, icon: const Icon(Icons.tune)),
      ]),
    );
  }
}

class _Sheet extends StatelessWidget {
  final List<Widget> children;
  const _Sheet({required this.children});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );
}

/// Still night sky: nothing animates, so the screen costs no battery overnight.
class _NightPainter extends CustomPainter {
  const _NightPainter();
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF1A2147), Color(0xFF0D1329), Color(0xFF0A0E1E)]).createShader(Offset.zero & s));
    final r = Random(7);
    for (var i = 0; i < 70; i++) {
      c.drawCircle(Offset(r.nextDouble() * s.width, r.nextDouble() * s.height * .6), .4 + r.nextDouble() * .9,
          Paint()..color = Colors.white.withValues(alpha: .10 + r.nextDouble() * .28));
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
