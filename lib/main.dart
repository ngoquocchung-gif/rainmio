import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ads.dart';
import 'data.dart';
import 'engine.dart';
import 'handler.dart';
import 'home.dart';
import 'l10n.dart';
import 'store.dart';

String mixTitle(Mixer m, L l) => m.sceneCode != null ? l('n_${m.sceneCode}') : l('my_mix');

L currentL(Store s) => L(s.language ?? PlatformDispatcher.instance.locale.languageCode);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store(await SharedPreferences.getInstance(), 
      locksEnabled: Ads.hasRewarded || kIsWeb, country: PlatformDispatcher.instance.locale.countryCode);
  final mixer = Mixer();
  final last = store.last;
  if (last != null) {
    mixer.restore({for (final e in last.$1.entries) if (soundById.containsKey(e.key) && store.isOpen(e.key)) e.key: e.value},
        scene: last.$2);
  }
  if (!kIsWeb) {
    await AudioService.init(
      builder: () => MixHandler(mixer, () => mixTitle(mixer, currentL(store))),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.kythuatso.rainmio.playback',
        androidNotificationChannelName: 'Rainmio',
        androidNotificationIcon: 'drawable/ic_notification',
        androidStopForegroundOnPause: true,
      ),
    );
  }
  final ads = Ads();
  runApp(RainmioApp(store: store, mixer: mixer, ads: ads));
  unawaited(ads.init());
}

class RainmioApp extends StatelessWidget {
  final Store store;
  final Mixer mixer;
  final Ads ads;
  const RainmioApp({super.key, required this.store, required this.mixer, required this.ads});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFFC98B);
    return MaterialApp(
      title: 'Rainmio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark)
            .copyWith(primary: accent, onPrimary: const Color(0xFF2A1B0A), surface: const Color(0xFF151B33)),
        scaffoldBackgroundColor: const Color(0xFF0B1022),
        bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Color(0xFF1B2240)),
        dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF1B2240)),
        useMaterial3: true,
      ),
      home: ListenableBuilder(
        listenable: store,
        builder: (_, _) => Home(store: store, mixer: mixer, ads: ads, l: currentL(store)),
      ),
    );
  }
}
