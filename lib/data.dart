import 'package:material_ui/material_ui.dart';

enum Group { nature, noise, world }

class Sound {
  final String id;
  final int seconds; // must match tool/make_sounds.py
  final IconData icon;
  final Group group;
  final bool free;
  const Sound(this.id, this.seconds, this.icon, this.group, {this.free = false});
  String get asset => 'assets/audio/$id.ogg';
}

const sounds = <Sound>[
  Sound('rain', 49, Icons.water_drop_outlined, Group.nature, free: true),
  Sound('heavy_rain', 53, Icons.thunderstorm_outlined, Group.nature, free: true),
  Sound('waves', 58, Icons.waves, Group.nature, free: true),
  Sound('stream', 47, Icons.water, Group.nature, free: true),
  Sound('wind', 55, Icons.air, Group.nature, free: true),
  Sound('campfire', 51, Icons.local_fire_department_outlined, Group.nature, free: true),
  Sound('fan', 43, Icons.wind_power_outlined, Group.noise, free: true),
  Sound('white_noise', 40, Icons.grain, Group.noise, free: true),
  Sound('pink_noise', 42, Icons.blur_on, Group.noise, free: true),
  Sound('brown_noise', 44, Icons.graphic_eq, Group.noise, free: true),
  Sound('tin_roof', 50, Icons.roofing, Group.world, free: true),
  Sound('paddy_frogs', 54, Icons.grass, Group.world),
  Sound('furin', 56, Icons.notifications_none, Group.world, free: true),
  Sound('shishi_odoshi', 54, Icons.spa_outlined, Group.world),
  Sound('higurashi', 57, Icons.wb_twilight, Group.world),
  Sound('temple_wind_bell', 58, Icons.temple_buddhist_outlined, Group.world),
  Sound('gamelan', 60, Icons.album_outlined, Group.world),
  Sound('ceiling_fan', 45, Icons.cyclone, Group.world, free: true),
  Sound('tanpura', 54, Icons.music_note_outlined, Group.world),
  Sound('singing_bowl', 57, Icons.ramen_dining_outlined, Group.world),
  Sound('coqui', 52, Icons.nights_stay_outlined, Group.world),
  Sound('rainforest', 56, Icons.forest_outlined, Group.world),
  Sound('med_cicadas', 53, Icons.wb_sunny_outlined, Group.world),
  Sound('cowbells', 55, Icons.landscape_outlined, Group.world),
  Sound('sauna', 52, Icons.hot_tub_outlined, Group.world),
  Sound('night_train', 48, Icons.train_outlined, Group.world),
  Sound('crickets', 50, Icons.bedtime_outlined, Group.world, free: true),
  Sound('window_rain', 52, Icons.window_outlined, Group.world, free: true),
  Sound('mbira', 58, Icons.piano_outlined, Group.world),
];

final soundById = {for (final s in sounds) s.id: s};

/// A night in one place: a ready-made mix. Volumes are 0..1.
class Scene {
  final String code; // country code, also the translation key
  final Map<String, double> mix;
  final List<Color> colors;
  const Scene(this.code, this.mix, this.colors);
  String get flag => String.fromCharCodes(code.codeUnits.map((c) => 0x1F1E6 + c - 0x41));
}

const scenes = <Scene>[
  Scene('VN', {'tin_roof': .8, 'paddy_frogs': .35, 'fan': .3}, [Color(0xFF1F5B4A), Color(0xFF0F2A33)]),
  Scene('JP', {'furin': .6, 'shishi_odoshi': .6, 'higurashi': .3}, [Color(0xFF5B3A66), Color(0xFF1B1E3F)]),
  Scene('KR', {'temple_wind_bell': .6, 'stream': .4, 'wind': .3}, [Color(0xFF2F5570), Color(0xFF14213D)]),
  Scene('ID', {'gamelan': .6, 'rain': .45}, [Color(0xFF6B4A22), Color(0xFF231B2E)]),
  Scene('IN', {'ceiling_fan': .6, 'tanpura': .45, 'heavy_rain': .3}, [Color(0xFF7A4B2A), Color(0xFF2A1A33)]),
  Scene('NP', {'singing_bowl': .7, 'wind': .4}, [Color(0xFF6A3B3B), Color(0xFF1C1B38)]),
  Scene('PR', {'coqui': .6, 'rain': .4}, [Color(0xFF1E6B5C), Color(0xFF122B40)]),
  Scene('BR', {'rainforest': .75, 'stream': .3}, [Color(0xFF2E6238), Color(0xFF10262B)]),
  Scene('ES', {'med_cicadas': .55, 'waves': .5}, [Color(0xFF7A5A2C), Color(0xFF1B2B4A)]),
  Scene('CH', {'cowbells': .5, 'stream': .4}, [Color(0xFF3D6A5A), Color(0xFF1A2745)]),
  Scene('FI', {'sauna': .75, 'wind': .3}, [Color(0xFF7A3F2A), Color(0xFF1A2036)]),
  Scene('GB', {'window_rain': .8, 'campfire': .35}, [Color(0xFF3B4F66), Color(0xFF161D33)]),
  Scene('US', {'night_train': .7, 'crickets': .35}, [Color(0xFF33456F), Color(0xFF15182F)]),
  Scene('ZW', {'mbira': .65, 'crickets': .25}, [Color(0xFF70502B), Color(0xFF201A30)]),
];

final sceneByCode = {for (final s in scenes) s.code: s};

/// Scenes with the listener's own country first.
List<Scene> scenesFor(String? country) =>
    [...scenes.where((s) => s.code == country), ...scenes.where((s) => s.code != country)];
