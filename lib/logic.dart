// Spelregels van Tafelflitser.
//
// Puur Dart (geen Flutter), zodat alles met gewone tests te controleren is:
// sommen maken, fouten laten terugkomen, meerkeuze-opties, sterren en
// getallen in woorden (voor de ouder-controle).

import 'dart:math';

/// Tafels die gratis zijn. De rest komt vrij met de eenmalige aankoop.
const Set<int> freeTables = {1, 2, 5, 10};

/// Alle tafels in de app.
const List<int> allTables = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

/// Hoogste vermenigvuldiger: 1 × 7 t/m 10 × 7.
const int maxFactor = 10;

/// Toegestane lengtes van een ronde.
const List<int> roundLengths = [10, 20, 30];

/// Hoe vaak een fout beantwoorde som maximaal terugkomt in één ronde.
const int maxRetries = 3;

enum GameMode { practice, choice, flash }

class Question {
  const Question(this.factor, this.table);

  /// 1 t/m 10.
  final int factor;

  /// De tafel van ...
  final int table;

  int get answer => factor * table;

  @override
  bool operator ==(Object other) =>
      other is Question && other.factor == factor && other.table == table;

  @override
  int get hashCode => Object.hash(factor, table);

  @override
  String toString() => '$factor × $table';
}

class Attempt {
  const Attempt(this.question, this.correct, this.given, this.retry);

  final Question question;
  final bool correct;

  /// Gegeven antwoord; null = tijd op.
  final int? given;

  /// True als dit een herhaling van een eerder foute som was.
  final bool retry;
}

class _Item {
  const _Item(this.question, this.retry);

  final Question question;
  final bool retry;
}

/// Eén ronde van [length] sommen uit de gekozen tafels.
///
/// Met [repeatMistakes] komt een foute som een paar sommen later terug
/// (maximaal [maxRetries] keer), zodat het kind hem alsnog goed doet.
class Round {
  Round({
    required Iterable<int> tables,
    required this.length,
    this.repeatMistakes = false,
    Random? rng,
  }) : _rng = rng ?? Random() {
    final t = tables.where((x) => x >= 1 && x <= 10).toSet().toList()..sort();
    if (t.isEmpty) throw ArgumentError('Geen tafels gekozen');
    if (length < 1 || length > 100) throw ArgumentError('Ongeldige lengte');
    for (final q in _build(t)) {
      _queue.add(_Item(q, false));
    }
  }

  final int length;
  final bool repeatMistakes;
  final Random _rng;

  final List<_Item> _queue = [];
  final List<Attempt> attempts = [];
  final List<Question> _missed = [];
  final Map<Question, int> _retries = {};
  int _pos = 0;
  int _firstTryCorrect = 0;

  List<Question> _build(List<int> tables) {
    final pool = [
      for (final t in tables)
        for (var f = 1; f <= maxFactor; f++) Question(f, t),
    ];
    final out = <Question>[];
    while (out.length < length) {
      final batch = List.of(pool)..shuffle(_rng);
      // Niet twee keer dezelfde som direct achter elkaar.
      if (out.isNotEmpty && batch.length > 1 && batch.first == out.last) {
        batch.add(batch.removeAt(0));
      }
      out.addAll(batch);
    }
    return out.sublist(0, length);
  }

  bool get done => _pos >= _queue.length;

  /// Huidige som. Alleen geldig als [done] false is.
  Question get current => _queue[_pos].question;

  /// True als de huidige som een herhaling is.
  bool get currentIsRetry => _queue[_pos].retry;

  /// Aantal sommen dat al aan de beurt is geweest.
  int get position => _pos;

  /// Totaal aantal beurten (groeit als fouten terugkomen).
  int get total => _queue.length;

  /// Aantal sommen dat in één keer goed was.
  int get firstTryCorrect => _firstTryCorrect;

  /// Sommen die minstens één keer fout gingen (in volgorde, zonder dubbele).
  List<Question> get mistakes => List.unmodifiable(_missed);

  /// Verwerkt een antwoord (null = tijd op). Geeft true als het goed is.
  bool answer(int? value) {
    if (done) throw StateError('De ronde is al klaar');
    final item = _queue[_pos];
    final ok = value != null && value == item.question.answer;
    attempts.add(Attempt(item.question, ok, value, item.retry));
    if (ok && !item.retry) _firstTryCorrect++;
    if (!ok) {
      if (!_missed.contains(item.question)) _missed.add(item.question);
      final n = _retries[item.question] ?? 0;
      if (repeatMistakes && n < maxRetries) {
        _retries[item.question] = n + 1;
        // Ongeveer drie sommen later nog een keer.
        final at = min(_pos + 4, _queue.length);
        _queue.insert(at, _Item(item.question, true));
      }
    }
    _pos++;
    return ok;
  }

  /// Gaat door zonder antwoord en zonder score (kijken en hardop zeggen).
  void pass() {
    if (done) throw StateError('De ronde is al klaar');
    _pos++;
  }
}

/// Sterren voor een ronde: alles goed = 3, 80% = 2, 50% = 1.
int starsFor(int correct, int total) {
  if (total <= 0) return 0;
  final r = correct / total;
  if (r >= 1) return 3;
  if (r >= 0.8) return 2;
  if (r >= 0.5) return 1;
  return 0;
}

/// Meerkeuze: het goede antwoord plus [count] - 1 geloofwaardige foute.
List<int> choiceOptions(Question q, Random rng, {int count = 4}) {
  final c = q.answer;
  final near = <int>{
    q.table * (q.factor - 1),
    q.table * (q.factor + 1),
    (q.table - 1) * q.factor,
    (q.table + 1) * q.factor,
    c + 1,
    c - 1,
    c + 10,
    c - 10,
    c + 2,
  }..removeWhere((v) => v <= 0 || v == c || v > 120);
  final shuffled = near.toList()..shuffle(rng);
  final out = <int>{c, ...shuffled.take(count - 1)};
  var guard = 0;
  while (out.length < count && guard++ < 1000) {
    out.add(1 + rng.nextInt(100));
  }
  return out.toList()..shuffle(rng);
}

// ---------- voortgang per tafel ----------

/// Aantal laatste antwoorden dat per tafel bewaard wordt.
const int historySize = 20;

/// Voegt een antwoord toe aan de reeks ("1" = goed, "0" = fout).
String addHistory(String history, bool ok) {
  final s = history + (ok ? '1' : '0');
  return s.length > historySize ? s.substring(s.length - historySize) : s;
}

/// Alleen geldige tekens en maximaal [historySize] lang.
String cleanHistory(Object? raw) {
  if (raw is! String) return '';
  final s = raw.replaceAll(RegExp(r'[^01]'), '');
  return s.length > historySize ? s.substring(s.length - historySize) : s;
}

/// Sterren per tafel op basis van de laatste antwoorden (minstens 5).
int masteryStars(String history) {
  if (history.length < 5) return 0;
  final good = '1'.allMatches(history).length;
  final r = good / history.length;
  if (r >= 0.9) return 3;
  if (r >= 0.75) return 2;
  if (r >= 0.5) return 1;
  return 0;
}

// ---------- ouder-controle ----------

/// Willekeurig getal voor de ouder-controle: 21 t/m 69, geen tiental.
int gateNumber(Random rng) {
  while (true) {
    final n = 21 + rng.nextInt(49);
    if (n % 10 != 0) return n;
  }
}

/// Getal 21 t/m 99 in woorden. Ondersteunt nl, en, de, fr (t/m 69), es.
String numberWords(int n, String lang) {
  if (n < 21 || n > 99) throw RangeError.range(n, 21, 99);
  final t = n ~/ 10;
  final u = n % 10;
  switch (lang) {
    case 'nl':
      {
      const units = ['', 'een', 'twee', 'drie', 'vier', 'vijf', 'zes', 'zeven', 'acht', 'negen'];
      const tens = ['', '', 'twintig', 'dertig', 'veertig', 'vijftig', 'zestig', 'zeventig', 'tachtig', 'negentig'];
      if (u == 0) return tens[t];
      final link = units[u].endsWith('e') ? 'ën' : 'en';
      return '${units[u]}$link${tens[t]}';
      }
    case 'de':
      {
      const units = ['', 'ein', 'zwei', 'drei', 'vier', 'fünf', 'sechs', 'sieben', 'acht', 'neun'];
      const tens = ['', '', 'zwanzig', 'dreißig', 'vierzig', 'fünfzig', 'sechzig', 'siebzig', 'achtzig', 'neunzig'];
      if (u == 0) return tens[t];
      return '${units[u]}und${tens[t]}';
      }
    case 'fr':
      {
      if (n > 69) throw RangeError.range(n, 21, 69);
      const units = ['', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf'];
      const tens = ['', '', 'vingt', 'trente', 'quarante', 'cinquante', 'soixante'];
      if (u == 0) return tens[t];
      if (u == 1) return '${tens[t]} et un';
      return '${tens[t]}-${units[u]}';
      }
    case 'es':
      {
      const units = ['', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve'];
      const twenties = ['veinte', 'veintiuno', 'veintidós', 'veintitrés', 'veinticuatro', 'veinticinco', 'veintiséis', 'veintisiete', 'veintiocho', 'veintinueve'];
      const tens = ['', '', 'veinte', 'treinta', 'cuarenta', 'cincuenta', 'sesenta', 'setenta', 'ochenta', 'noventa'];
      if (t == 2) return twenties[u];
      if (u == 0) return tens[t];
      return '${tens[t]} y ${units[u]}';
      }
    default:
      {
      const units = ['', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine'];
      const tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];
      if (u == 0) return tens[t];
      return '${tens[t]}-${units[u]}';
      }
  }
}
