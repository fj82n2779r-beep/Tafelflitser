// Tests voor opslag per kind, stickers en het opschonen van opgeslagen gegevens.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tafelflitser/l10n.dart';
import 'package:tafelflitser/state.dart';

Future<AppState> _state([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return AppState.load();
}

String _json(Map<String, Object?> m) => jsonEncode(m);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('nieuw: één kind zonder naam, tafel 2, standaardinstellingen', () async {
    final s = await _state();
    expect(s.kids.length, 1);
    expect(s.kid.name, isNull);
    expect(s.kid.selected, {2});
    expect(s.kid.roundLength, 10);
    expect(s.kid.flashSeconds, 5);
    expect(s.unlocked, isFalse);
    expect(L.languages, contains(s.lang));
  });

  test('instellingen blijven bewaard', () async {
    final s = await _state({'tf.state': _json({'lang': 'nl'})});
    s.setFlashSeconds(3);
    s.setRoundLength(20);
    s.setTyping(false);
    s.setLang('de');
    s.record(2, true, now: DateTime(2026, 12, 10));
    await Future<void>.delayed(Duration.zero);
    final again = await AppState.load();
    expect(again.kid.flashSeconds, 3);
    expect(again.kid.roundLength, 20);
    expect(again.kid.typing, isFalse);
    expect(again.lang, 'de');
    expect(again.kid.history[2], '1');
    expect(again.kid.last, '2026-12-10');
  });

  test('kapotte opslag geeft veilige standaardwaarden', () async {
    final s = await _state({'tf.state': 'geen json'});
    expect(s.kids.length, 1);
    expect(s.kid.selected, {2});
  });

  test('kapotte velden worden opgeschoond', () async {
    final s = await _state({
      'tf.state': _json({
        'lang': 'klingon',
        'unlocked': 'ja',
        'kids': [
          {
            'id': 'FOUT ID!',
            'name': '  Noor  ',
            'color': 123,
            'animal': 'dino',
            'sel': ['x', 3, 99],
            'flash': 99,
            'len': 15,
            'hist': {'2': '1a1', '99': '1', 'x': '1'},
            'last': 'gisteren',
            'stickers': [5, 5, 'x', 42],
          },
          'geen kind',
        ],
      }),
    });
    expect(s.unlocked, isFalse);
    expect(L.languages, contains(s.lang));
    expect(s.kids.length, 2);
    final k = s.kids.first;
    expect(RegExp(r'^[a-z0-9]{1,24}$').hasMatch(k.id), isTrue);
    expect(k.name, 'Noor');
    expect(k.color, kidColors[0]);
    expect(k.animal, animals[0]);
    expect(k.selected, {2}); // 3 zit op slot
    expect(k.flashSeconds, 5);
    expect(k.roundLength, 10);
    expect(k.history, {2: '11'});
    expect(k.last, isNull);
    expect(k.stickers, [5]);
    expect(s.kids[1].id, isNot(k.id));
  });

  test('naam wordt ingekort en opgeschoond', () {
    expect(cleanName('   '), isNull);
    expect(cleanName(42), isNull);
    expect(cleanName(' Zoë '), 'Zoë');
    expect(cleanName('a' * 40)!.length, maxNameLength);
  });

  group('gratis en volledig', () {
    test('gratis: alleen 1, 2, 5 en 10 en één kind', () async {
      final s = await _state();
      expect(s.toggleTable(7), isFalse);
      s.selectAll();
      expect(s.kid.selected, {1, 2, 5, 10});
      expect(s.addKid(name: 'Sam', color: kidColors[1], animal: 'cat'), isNull);
      expect(s.kids.length, 1);
    });

    test('volledig: kinderen toevoegen, kiezen, aanpassen en verwijderen', () async {
      final s = await _state();
      await s.setUnlocked(true);
      final first = s.kid;
      final sam = s.addKid(name: ' Sam ', color: kidColors[1], animal: 'cat');
      expect(sam, isNotNull);
      expect(s.kid.name, 'Sam');
      expect(s.kid.animal, 'cat');
      expect(s.addKid(name: '   ', color: kidColors[1], animal: 'cat'), isNull);

      // Eigen sterren per kind.
      s.record(7, true);
      expect(s.kid.history[7], '1');
      expect(s.selectKid(first.id), isTrue);
      expect(s.kid.history[7], isNull);

      // Naam leeg mag alleen bij het eerste kind.
      expect(s.updateKid(sam!.id, name: '', color: kidColors[2], animal: 'fox'), isFalse);
      expect(s.updateKid(first.id, name: '', color: kidColors[2], animal: 'fox'), isTrue);
      expect(s.kids.first.name, isNull);

      s.deleteKid(sam.id);
      expect(s.kids.length, 1);
      s.deleteKid(first.id); // laatste kind blijft
      expect(s.kids.length, 1);
    });

    test('weer op slot: terug naar het eerste kind en gratis tafels', () async {
      final s = await _state();
      await s.setUnlocked(true);
      s.addKid(name: 'Sam', color: kidColors[1], animal: 'cat');
      s.toggleTable(7);
      await s.setUnlocked(false);
      expect(identical(s.kid, s.kids.first), isTrue);
      expect(s.selectKid(s.kids[1].id), isFalse);
      expect(s.kids[1].selected.every((t) => [1, 2, 5, 10].contains(t)), isTrue);
    });

    test('maximaal $maxKids kinderen', () async {
      final s = await _state();
      await s.setUnlocked(true);
      for (var i = 0; i < 40; i++) {
        s.addKid(name: 'Kind $i', color: kidColors[0], animal: 'owl');
      }
      expect(s.kids.length, maxKids);
      expect(s.canAddKid, isFalse);
    });
  });

  test('sticker bij 3 sterren, maar één keer', () async {
    final s = await _state();
    final got = <int?>[];
    for (var i = 0; i < 8; i++) {
      got.add(s.record(2, true));
    }
    expect(got.whereType<int>().toList(), [2]);
    expect(s.kid.stickers, [2]);
    s.resetProgress();
    expect(s.kid.stickers, isEmpty);
    expect(s.kid.history, isEmpty);
  });

  test('datum als jjjj-mm-dd', () {
    expect(todayString(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
