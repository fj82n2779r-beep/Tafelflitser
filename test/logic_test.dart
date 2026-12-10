// Tests voor de spelregels (zonder schermen).

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tafelflitser/logic.dart';

void main() {
  group('Ronde', () {
    test('heeft de gevraagde lengte en alleen gekozen tafels', () {
      final r = Round(tables: {3, 7}, length: 20, rng: Random(1));
      expect(r.total, 20);
      var n = 0;
      while (!r.done) {
        expect([3, 7], contains(r.current.table));
        expect(r.current.factor, inInclusiveRange(1, 10));
        r.answer(r.current.answer);
        n++;
      }
      expect(n, 20);
      expect(r.firstTryCorrect, 20);
      expect(r.mistakes, isEmpty);
    });

    test('nooit twee keer dezelfde som achter elkaar', () {
      for (var seed = 0; seed < 60; seed++) {
        final r = Round(tables: {4}, length: 30, rng: Random(seed));
        Question? prev;
        while (!r.done) {
          expect(r.current, isNot(equals(prev)), reason: 'seed $seed');
          prev = r.current;
          r.answer(r.current.answer);
        }
      }
    });

    test('ongeldige tafels worden genegeerd, lege keuze geeft fout', () {
      expect(() => Round(tables: {0, 11}, length: 10), throwsArgumentError);
      final r = Round(tables: {0, 5, 11}, length: 10, rng: Random(2));
      expect(r.current.table, 5);
    });

    test('fout of tijd op telt niet als in één keer goed', () {
      final r = Round(tables: {2}, length: 3, rng: Random(3));
      expect(r.answer(r.current.answer + 1), isFalse);
      expect(r.answer(null), isFalse);
      expect(r.answer(r.current.answer), isTrue);
      expect(r.firstTryCorrect, 1);
      expect(r.mistakes.length, 2);
      expect(r.done, isTrue);
      expect(() => r.answer(1), throwsStateError);
    });

    test('rustig oefenen: foute som komt later terug', () {
      final r = Round(tables: {6}, length: 10, repeatMistakes: true, rng: Random(4));
      final missed = r.current;
      r.answer(-1);
      expect(r.total, 11);
      var seenAgain = false;
      while (!r.done) {
        if (r.currentIsRetry) {
          expect(r.current, missed);
          seenAgain = true;
        }
        r.answer(r.current.answer);
      }
      expect(seenAgain, isTrue);
      expect(r.firstTryCorrect, 9);
      expect(r.mistakes, [missed]);
    });

    test('steeds fout: ronde eindigt toch (maximaal $maxRetries herhalingen)', () {
      final r = Round(tables: {9}, length: 5, repeatMistakes: true, rng: Random(5));
      var turns = 0;
      while (!r.done) {
        r.answer(-1);
        turns++;
        expect(turns, lessThan(100));
      }
      expect(turns, 5 * (1 + maxRetries));
      expect(r.firstTryCorrect, 0);
    });

    test('pass gaat door zonder score', () {
      final r = Round(tables: {1}, length: 2, rng: Random(6));
      r.pass();
      r.pass();
      expect(r.done, isTrue);
      expect(r.position, 2);
      expect(r.attempts, isEmpty);
    });
  });

  test('sterren per ronde', () {
    expect(starsFor(10, 10), 3);
    expect(starsFor(8, 10), 2);
    expect(starsFor(5, 10), 1);
    expect(starsFor(4, 10), 0);
    expect(starsFor(0, 0), 0);
  });

  test('meerkeuze: 4 verschillende, positieve opties met het goede antwoord', () {
    final rng = Random(7);
    for (var t = 1; t <= 10; t++) {
      for (var f = 1; f <= 10; f++) {
        final q = Question(f, t);
        final o = choiceOptions(q, rng);
        expect(o.length, 4, reason: '$q');
        expect(o.toSet().length, 4, reason: '$q');
        expect(o, contains(q.answer));
        expect(o.every((v) => v > 0), isTrue, reason: '$q');
      }
    }
  });

  group('voortgang', () {
    test('reeks wordt maximaal $historySize lang', () {
      var h = '';
      for (var i = 0; i < 50; i++) {
        h = addHistory(h, i.isEven);
      }
      expect(h.length, historySize);
      expect(h.endsWith('10'), isTrue); // i = 48 goed, i = 49 fout
    });

    test('kapotte opslag wordt opgeschoond', () {
      expect(cleanHistory(5), '');
      expect(cleanHistory('1a0x1'), '101');
      expect(cleanHistory('1' * 40).length, historySize);
    });

    test('sterren per tafel', () {
      expect(masteryStars('1111'), 0); // te weinig antwoorden
      expect(masteryStars('1111111111'), 3);
      expect(masteryStars('1111111100'), 2);
      expect(masteryStars('1111100000'), 1);
      expect(masteryStars('1000000000'), 0);
    });
  });

  group('ouder-controle', () {
    test('getal is 21 t/m 69 en geen tiental', () {
      final rng = Random(8);
      for (var i = 0; i < 500; i++) {
        final n = gateNumber(rng);
        expect(n, inInclusiveRange(21, 69));
        expect(n % 10, isNot(0));
      }
    });

    test('getallen in woorden', () {
      expect(numberWords(21, 'nl'), 'eenentwintig');
      expect(numberWords(22, 'nl'), 'tweeëntwintig');
      expect(numberWords(23, 'nl'), 'drieëntwintig');
      expect(numberWords(47, 'nl'), 'zevenenveertig');
      expect(numberWords(30, 'nl'), 'dertig');
      expect(numberWords(47, 'en'), 'forty-seven');
      expect(numberWords(21, 'de'), 'einundzwanzig');
      expect(numberWords(35, 'de'), 'fünfunddreißig');
      expect(numberWords(41, 'fr'), 'quarante et un');
      expect(numberWords(68, 'fr'), 'soixante-huit');
      expect(numberWords(22, 'es'), 'veintidós');
      expect(numberWords(54, 'es'), 'cincuenta y cuatro');
    });

    test('alle talen werken voor alle mogelijke getallen', () {
      for (final lang in ['nl', 'en', 'de', 'fr', 'es']) {
        for (var n = 21; n <= 69; n++) {
          expect(numberWords(n, lang), isNotEmpty);
        }
      }
    });
  });
}
