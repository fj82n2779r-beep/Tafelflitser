// App-toestand en opslag op het toestel (shared_preferences).
// Er gaat niets naar een server en er worden geen gegevens verzameld.

import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'logic.dart';
import 'store.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  final SharedPreferences _prefs;

  static const _kLang = 'tf.lang';
  static const _kTables = 'tf.tables';
  static const _kLength = 'tf.roundLength';
  static const _kFlash = 'tf.flashSeconds';
  static const _kShow = 'tf.showAnswer';
  static const _kTyping = 'tf.typing';
  static const _kUnlocked = 'tf.unlocked';
  static const _kHistory = 'tf.history';

  String lang = 'en';
  Set<int> selected = {2};
  int roundLength = 10;
  int flashSeconds = 5;
  bool showAnswer = true;
  bool typing = true;
  bool unlocked = false;
  Map<int, String> history = {};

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

  T? _get<T>(String key) {
    try {
      final v = _prefs.get(key);
      return v is T ? v : null;
    } catch (_) {
      return null;
    }
  }

  void _read() {
    final l = _get<String>(_kLang);
    lang = (l != null && L.languages.contains(l)) ? l : deviceLanguage();

    unlocked = _get<bool>(_kUnlocked) ?? false;

    final len = _get<int>(_kLength);
    roundLength = (len != null && roundLengths.contains(len)) ? len : 10;

    final f = _get<int>(_kFlash);
    flashSeconds = (f != null && f >= 1 && f <= 10) ? f : 5;

    showAnswer = _get<bool>(_kShow) ?? true;
    typing = _get<bool>(_kTyping) ?? true;

    try {
      final t = _prefs.getStringList(_kTables);
      if (t != null) {
        selected = t
            .map(int.tryParse)
            .whereType<int>()
            .where((x) => x >= 1 && x <= 10)
            .toSet();
      }
    } catch (_) {
      selected = {2};
    }
    _fixSelection();

    history = {};
    final raw = _get<String>(_kHistory);
    if (raw != null) {
      try {
        final j = jsonDecode(raw);
        if (j is Map) {
          for (final e in j.entries) {
            final table = int.tryParse('${e.key}');
            final h = cleanHistory(e.value);
            if (table != null && table >= 1 && table <= 10 && h.isNotEmpty) {
              history[table] = h;
            }
          }
        }
      } catch (_) {
        // Kapotte gegevens negeren.
      }
    }
  }

  /// Alleen beschikbare tafels, en altijd minstens één.
  void _fixSelection() {
    selected = selected.where(isAvailable).toSet();
    if (selected.isEmpty) selected = {2};
  }

  bool isAvailable(int table) => unlocked || freeTables.contains(table);

  int starsFor(int table) => masteryStars(history[table] ?? '');

  // ---------- wijzigen ----------

  void _save(Future<bool> f) => unawaited(f.catchError((Object _) => false));

  void setLang(String l) {
    if (!L.languages.contains(l)) return;
    lang = l;
    _save(_prefs.setString(_kLang, l));
    notifyListeners();
  }

  /// Zet een tafel aan of uit. Geeft false als de tafel op slot zit.
  bool toggleTable(int table) {
    if (!isAvailable(table)) return false;
    if (selected.contains(table)) {
      if (selected.length > 1) selected = {...selected}..remove(table);
    } else {
      selected = {...selected, table};
    }
    _saveSelection();
    return true;
  }

  void selectAll() {
    selected = allTables.where(isAvailable).toSet();
    _saveSelection();
  }

  void _saveSelection() {
    final list = selected.toList()..sort();
    _save(_prefs.setStringList(_kTables, [for (final t in list) '$t']));
    notifyListeners();
  }

  void setRoundLength(int n) {
    if (!roundLengths.contains(n)) return;
    roundLength = n;
    _save(_prefs.setInt(_kLength, n));
    notifyListeners();
  }

  void setFlashSeconds(int s) {
    flashSeconds = s.clamp(1, 10);
    _save(_prefs.setInt(_kFlash, flashSeconds));
    notifyListeners();
  }

  void setShowAnswer(bool v) {
    showAnswer = v;
    _save(_prefs.setBool(_kShow, v));
    notifyListeners();
  }

  void setTyping(bool v) {
    typing = v;
    _save(_prefs.setBool(_kTyping, v));
    notifyListeners();
  }

  Future<void> setUnlocked(bool v) async {
    unlocked = v;
    _fixSelection();
    await _prefs.setBool(_kUnlocked, v);
    notifyListeners();
  }

  /// Bewaart één antwoord voor de sterren van die tafel.
  void record(int table, bool ok) {
    if (table < 1 || table > 10) return;
    history[table] = addHistory(history[table] ?? '', ok);
    _saveHistory();
  }

  void resetProgress() {
    history = {};
    _saveHistory();
  }

  void _saveHistory() {
    _save(_prefs.setString(
      _kHistory,
      jsonEncode({for (final e in history.entries) '${e.key}': e.value}),
    ));
    notifyListeners();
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
