import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';

/// How long one rewarded video keeps a sound open.
const unlockFor = Duration(hours: 24);

class SavedMix {
  final String name;
  final Map<String, double> mix;
  SavedMix(this.name, this.mix);
  Map<String, dynamic> toJson() => {'n': name, 'm': mix};
  static SavedMix fromJson(Map<String, dynamic> j) =>
      SavedMix(j['n'] as String, (j['m'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble())));
}

class Store extends ChangeNotifier {
  final SharedPreferences _p;
  final bool locksEnabled;
  final Set<String> _home; // the listener's own country is always free
  final DateTime Function() _now;
  final Map<String, int> _until = {};
  final List<SavedMix> mixes = [];

  Store(this._p, {required this.locksEnabled, String? country, DateTime Function()? now})
      : _now = now ?? DateTime.now,
        _home = {...?sceneByCode[country]?.mix.keys} {
    try {
      (jsonDecode(_p.getString('unlocks') ?? '{}') as Map).forEach((k, v) => _until[k as String] = v as int);
      mixes.addAll((jsonDecode(_p.getString('mixes') ?? '[]') as List).map((e) => SavedMix.fromJson(e)));
    } catch (e) {
      debugPrint('Saved data unreadable: $e');
    }
  }

  String? get language => _p.getString('lang');
  void setLanguage(String? v) {
    v == null ? _p.remove('lang') : _p.setString('lang', v);
    notifyListeners();
  }

  bool isOpen(String id) =>
      !locksEnabled || soundById[id]!.free || _home.contains(id) || (_until[id] ?? 0) > _now().millisecondsSinceEpoch;
  Iterable<String> locked(Iterable<String> ids) => ids.where((i) => !isOpen(i));

  void unlock(Iterable<String> ids) {
    final t = _now().add(unlockFor).millisecondsSinceEpoch;
    for (final i in ids) {
      _until[i] = t;
    }
    _p.setString('unlocks', jsonEncode(_until));
    notifyListeners();
  }

  void _saveMixes() {
    _p.setString('mixes', jsonEncode(mixes));
    notifyListeners();
  }

  void addMix(SavedMix m) {
    mixes.insert(0, m);
    _saveMixes();
  }

  void removeMix(SavedMix m) {
    mixes.remove(m);
    _saveMixes();
  }

  void saveLast(Map<String, double> mix, String? scene) =>
      _p.setString('last', jsonEncode({'m': mix, 's': scene}));
  (Map<String, double>, String?)? get last {
    try {
      final j = jsonDecode(_p.getString('last')!) as Map;
      return ((j['m'] as Map).map((k, v) => MapEntry(k as String, (v as num).toDouble())), j['s'] as String?);
    } catch (_) {
      return null;
    }
  }
}
