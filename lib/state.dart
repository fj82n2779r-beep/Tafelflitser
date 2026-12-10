// App-toestand en opslag op het toestel (shared_preferences).
// Taal en aankoop gelden voor de hele app; tafels, sterren, stickers en
// instellingen per kind. Er gaat niets naar een server.

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'logic.dart';
import 'store.dart';

/// Kleuren die een kind kan kiezen (achtergrond van het dierenhoofdje).
const List<int> kidColors = [
  0xFF3355E0, 0xFFE04848, 0xFF2FA35E, 0xFF7B4FD6,
  0xFFF07A1A, 0xFF11999E, 0xFFD83F96, 0xFFC99700,
];

/// Dieren die een kind kan kiezen.
const List<String> animals = ['owl', 'cat', 'dog', 'fox', 'bear', 'bunny', 'panda', 'frog'];

const int maxKids = 30;
const int maxNameLength = 20;

final Random _rng = Random();

String newKidId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36) + _rng.nextInt(1 << 30).toRadixString(36);

/// Datum van vandaag als jjjj-mm-dd (lokale tijd).
String todayString([DateTime? now]) {
  final d = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// Naam opschonen: spaties eromheen weg, maximaal [maxNameLength] tekens.
String? cleanName(Object? raw) {
  if (raw is! String) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final runes = s.runes.toList();
  return runes.length <= maxNameLength ? s : String.fromCharCodes(runes.take(maxNameLength)).trim();
}

class Kid {
  Kid({required this.id, required this.color, required this.animal});

  factory Kid.fresh(int index, {String? id}) => Kid(
        id: id ?? newKidId(),
        color: kidColors[index % kidColors.length],
        animal: animals[index % animals.length],
      );

  /// Leest een opgeslagen kind en zet alles wat niet klopt terug naar veilige waarden.
  factory Kid.fromJson(Object? raw, int index) {
    if (raw is! Map) return Kid.fresh(index);
    final id = raw['id'];
    final k = Kid.fresh(index, id: id is String && RegExp(r'^[a-z0-9]{1,24}$').hasMatch(id) ? id : null);
    k.name = cleanName(raw['name']);
    final c = raw['color'];
    if (c is int && kidColors.contains(c)) k.color = c;
    final a = raw['animal'];
    if (a is String && animals.contains(a)) k.animal = a;
    final sel = raw['sel'];
    if (sel is List) {
      final s = sel.whereType<int>().where((t) => t >= 1 && t <= 10).toSet();
      if (s.isNotEmpty) k.selected = s;
    }
    final len = raw['len'];
    if (len is int && roundLengths.contains(len)) k.roundLength = len;
    final f = raw['flash'];
    if (f is int && f >= 1 && f <= 10) k.flashSeconds = f;
    final show = raw['show'];
    if (show is bool) k.showAnswer = show;
    final typing = raw['typing'];
    if (typing is bool) k.typing = typing;
    final hist = raw['hist'];
    if (hist is Map) {
      for (final e in hist.entries) {
        final t = int.tryParse('${e.key}');
        final h = cleanHistory(e.value);
        if (t != null && t >= 1 && t <= 10 && h.isNotEmpty) k.history[t] = h;
      }
    }
    final last = raw['last'];
    if (last is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(last)) k.last = last;
    final st = raw['stickers'];
    if (st is List) {
      for (final t in st.whereType<int>()) {
        if (t >= 1 && t <= 10 && !k.stickers.contains(t)) k.stickers.add(t);
      }
    }
    for (final t in allTables) {
      if (masteryStars(k.history[t] ?? '') == 3 && !k.stickers.contains(t)) k.stickers.add(t);
    }
    return k;
  }

  String id;
  String? name;
  int color;
  String animal;
  Set<int> selected = {2};
  int roundLength = 10;
  int flashSeconds = 5;
  bool showAnswer = true;
  bool typing = true;
  Map<int, String> history = {};

  /// Laatst geoefend (jjjj-mm-dd) of null.
  String? last;

  /// Verdiende stickers (tafels met 3 sterren), in volgorde van verdienen.
  List<int> stickers = [];

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'animal': animal,
        'sel': (selected.toList()..sort()),
        'len': roundLength,
        'flash': flashSeconds,
        'show': showAnswer,
        'typing': typing,
        'hist': {for (final e in history.entries) '${e.key}': e.value},
        'last': last,
        'stickers': stickers,
      };
}

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  final SharedPreferences _prefs;
  static const _kState = 'tf.state';

  String lang = 'en';
  bool unlocked = false;
  List<Kid> kids = [];
  String? _cur;

  /// Winkelkoppeling; null in tests.
  Purchases? purchases;

  static Future<AppState> load() async {
    final s = AppState._(await SharedPreferences.getInstance());
    s._read();
    return s;
  }

  static String deviceLanguage() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return L.languages.contains(code) ? code : 'en';
  }

  void _read() {
    Object? j;
    try {
      final raw = _prefs.get(_kState);
      if (raw is String) j = jsonDecode(raw);
    } catch (_) {
      j = null; // kapotte gegevens negeren
    }
    lang = deviceLanguage();
    if (j is Map) {
      final l = j['lang'];
      if (l is String && L.languages.contains(l)) lang = l;
      unlocked = j['unlocked'] == true;
      final list = j['kids'];
      if (list is List) {
        for (var i = 0; i < list.length && i < maxKids; i++) {
          kids.add(Kid.fromJson(list[i], i));
        }
      }
      final cur = j['cur'];
      if (cur is String) _cur = cur;
    }
    if (kids.isEmpty) kids.add(Kid.fresh(0));
    final seen = <String>{};
    for (final k in kids) {
      while (seen.contains(k.id)) {
        k.id = newKidId();
      }
      seen.add(k.id);
    }
    _fix();
  }

  /// Alleen beschikbare tafels per kind (minstens één) en een geldig huidig kind.
  void _fix() {
    for (final k in kids) {
      k.selected = k.selected.where(isAvailable).toSet();
      if (k.selected.isEmpty) k.selected = {2};
    }
    final ok = kids.any((k) => k.id == _cur && kidOk(k));
    if (!ok) _cur = kids.first.id;
  }

  void _save() {
    final data = jsonEncode({
      'lang': lang,
      'unlocked': unlocked,
      'cur': _cur,
      'kids': [for (final k in kids) k.toJson()],
    });
    unawaited(_prefs.setString(_kState, data).catchError((Object _) => false));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  // ---------- opvragen ----------

  Kid get kid => kids.firstWhere((k) => k.id == _cur, orElse: () => kids.first);

  bool isAvailable(int table) => unlocked || freeTables.contains(table);

  /// Gratis versie: alleen het eerste kind.
  bool kidOk(Kid k) => unlocked || identical(k, kids.first);

  int starsFor(int table, [Kid? k]) => masteryStars((k ?? kid).history[table] ?? '');

  bool get canAddKid => unlocked && kids.length < maxKids;

  // ---------- hele app ----------

  void setLang(String l) {
    if (!L.languages.contains(l)) return;
    lang = l;
    _changed();
  }

  Future<void> setUnlocked(bool v) async {
    unlocked = v;
    _fix();
    _changed();
  }

  // ---------- huidig kind ----------

  /// Zet een tafel aan of uit. Geeft false als de tafel op slot zit.
  bool toggleTable(int table) {
    if (!isAvailable(table)) return false;
    final k = kid;
    if (k.selected.contains(table)) {
      if (k.selected.length > 1) k.selected = {...k.selected}..remove(table);
    } else {
      k.selected = {...k.selected, table};
    }
    _changed();
    return true;
  }

  void selectAll() {
    kid.selected = allTables.where(isAvailable).toSet();
    _changed();
  }

  void setRoundLength(int n) {
    if (!roundLengths.contains(n)) return;
    kid.roundLength = n;
    _changed();
  }

  void setFlashSeconds(int s) {
    kid.flashSeconds = s < 1 ? 1 : (s > 10 ? 10 : s);
    _changed();
  }

  void setShowAnswer(bool v) {
    kid.showAnswer = v;
    _changed();
  }

  void setTyping(bool v) {
    kid.typing = v;
    _changed();
  }

  /// Bewaart één antwoord. Geeft de tafel terug als daarmee een nieuwe sticker is verdiend.
  int? record(int table, bool ok, {DateTime? now}) {
    if (table < 1 || table > 10) return null;
    final k = kid;
    final h = addHistory(k.history[table] ?? '', ok);
    k.history[table] = h;
    k.last = todayString(now);
    int? sticker;
    if (masteryStars(h) == 3 && !k.stickers.contains(table)) {
      k.stickers.add(table);
      sticker = table;
    }
    _changed();
    return sticker;
  }

  void resetProgress() {
    final k = kid;
    k.history = {};
    k.last = null;
    k.stickers = [];
    _changed();
  }

  // ---------- kinderen ----------

  Kid? _find(String id) {
    for (final k in kids) {
      if (k.id == id) return k;
    }
    return null;
  }

  /// Kiest een kind. Geeft false als dat kind op slot zit (gratis versie).
  bool selectKid(String id) {
    final k = _find(id);
    if (k == null || !kidOk(k)) return false;
    _cur = k.id;
    _changed();
    return true;
  }

  /// Voegt een kind toe en kiest het. Null als het niet mag of de naam leeg is.
  Kid? addKid({required String name, required int color, required String animal}) {
    final n = cleanName(name);
    if (!canAddKid || n == null) return null;
    final k = Kid.fresh(kids.length);
    while (kids.any((x) => x.id == k.id)) {
      k.id = newKidId();
    }
    k.name = n;
    if (kidColors.contains(color)) k.color = color;
    if (animals.contains(animal)) k.animal = animal;
    kids.add(k);
    _cur = k.id;
    _fix();
    _changed();
    return k;
  }

  /// Past naam, kleur en dier aan. Alleen het eerste kind mag zonder naam ("Ik").
  bool updateKid(String id, {required String name, required int color, required String animal}) {
    final k = _find(id);
    if (k == null) return false;
    final n = cleanName(name);
    if (n == null && !identical(k, kids.first)) return false;
    k.name = n;
    if (kidColors.contains(color)) k.color = color;
    if (animals.contains(animal)) k.animal = animal;
    _changed();
    return true;
  }

  void deleteKid(String id) {
    if (kids.length <= 1) return;
    kids.removeWhere((k) => k.id == id);
    _fix();
    _changed();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
