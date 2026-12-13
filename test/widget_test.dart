// Tests voor vertalingen en schermen.
// (Bestandsnaam widget_test.dart zodat "flutter create" er geen voorbeeld overheen zet.)

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tafelflitser/l10n.dart';
import 'package:tafelflitser/logic.dart';
import 'package:tafelflitser/main.dart';
import 'package:tafelflitser/screens/game_screen.dart';
import 'package:tafelflitser/state.dart';
import 'package:tafelflitser/theme.dart';
import 'package:tafelflitser/widgets.dart';

/// Begintoestand: Nederlands, één kind (tenzij anders opgegeven).
Future<AppState> _state({Map<String, Object?> kid = const {}, bool unlocked = false, List<Object?>? kids}) async {
  SharedPreferences.setMockInitialValues({
    'tf.state': jsonEncode({
      'lang': 'nl',
      'unlocked': unlocked,
      'kids': kids ?? [{'id': 'a', ...kid}],
    }),
  });
  return AppState.load();
}

/// Schermgrootte van een gewone iPhone (390 × 844 punten).
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Andere schermgrootte in punten (bijv. iPad staand 834 × 1194).
void _screen(WidgetTester tester, double w, double h) {
  tester.view.physicalSize = Size(w * 2, h * 2);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// Speelt een hele ronde meerkeuze (10 sommen, alles goed) en eindigt op de uitslag.
Future<void> _playChoiceRound(WidgetTester tester, AppState s) async {
  await tester.pumpWidget(AppScope(
    state: s,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(
            builder: (_) => GameScreen(mode: GameMode.choice, rng: Random(2)),
          )),
          child: const Text('start'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('start'));
  await tester.pumpAndSettle();
  for (var i = 0; i < 10; i++) {
    final ans = _answerOnScreen(tester);
    await tester.tap(find.byKey(ValueKey('option-$ans')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
}

Future<void> _pumpApp(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(AppScope(state: state, child: const TafelApp()));
  await tester.pumpAndSettle();
}

Future<void> _pumpGame(WidgetTester tester, AppState state, GameMode mode, int seed) async {
  await tester.pumpWidget(AppScope(
    state: state,
    child: MaterialApp(theme: buildTheme(Brightness.light), home: GameScreen(mode: mode, rng: Random(seed))),
  ));
  await tester.pump();
}

/// Leest "7 × 8 =" van het scherm en geeft het goede antwoord.
int _answerOnScreen(WidgetTester tester) {
  final text = tester.widget<Text>(find.byKey(const ValueKey('question'))).data!;
  final m = RegExp(r'(\d+) × (\d+)').firstMatch(text)!;
  return int.parse(m.group(1)!) * int.parse(m.group(2)!);
}

Future<void> _type(WidgetTester tester, int value) async {
  for (final c in '$value'.split('')) {
    await tester.tap(find.byKey(ValueKey('key-$c')));
  }
  await tester.tap(find.byKey(const ValueKey('key-ok')));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('vertalingen', () {
    test('elke tekst heeft alle talen, niets leeg', () {
      for (final k in L.debugKeys) {
        final v = L.debugValues(k);
        expect(v.length, L.languages.length, reason: k);
        expect(v.every((s) => s.trim().isNotEmpty), isTrue, reason: k);
      }
    });

    test('invulwaarden zijn in elke taal hetzelfde', () {
      final re = RegExp(r'\{(\w+)\}');
      for (final k in L.debugKeys) {
        final v = L.debugValues(k);
        final base = re.allMatches(v[0]).map((m) => m.group(1)).toSet();
        for (final s in v) {
          expect(re.allMatches(s).map((m) => m.group(1)).toSet(), base, reason: '$k: $s');
        }
      }
    });

    test('onbekende taal valt terug op Engels', () {
      expect(L('xx').t('result.home'), 'Back to start');
      expect(L('nl').t('result.score', {'c': '8', 'n': '10'}), '8 van 10 in één keer goed');
    });
  });

  group('schermen', () {
    testWidgets('start: kind, uil, tien tafels, drie spelvormen en stickerboek', (tester) async {
      _phone(tester);
      await _pumpApp(tester, await _state());
      expect(find.text('Tafelflitser'), findsOneWidget);
      expect(find.text('Ik'), findsOneWidget);
      for (var t = 1; t <= 10; t++) {
        expect(find.byKey(ValueKey('table-$t')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('mode-practice')), findsOneWidget);
      expect(find.byKey(const ValueKey('mode-choice')), findsOneWidget);
      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.byKey(const ValueKey('mode-flash')), 200, scrollable: list);
      expect(find.byKey(const ValueKey('mode-flash')), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('open-book')), 200, scrollable: list);
      expect(find.byKey(const ValueKey('open-book')), findsOneWidget);
    });

    testWidgets('tafel op slot opent de ouder-controle', (tester) async {
      _phone(tester);
      await _pumpApp(tester, await _state());
      await tester.tap(find.byKey(const ValueKey('table-7')));
      await tester.pumpAndSettle();
      expect(find.text('Vraag het aan een volwassene'), findsOneWidget);
      expect(find.byKey(const ValueKey('gate-words')), findsOneWidget);
    });

    testWidgets('rustig oefenen: goed antwoord geeft compliment, fout komt met uitleg', (tester) async {
      _phone(tester);
      final s = await _state();
      await _pumpGame(tester, s, GameMode.practice, 1);

      await _type(tester, _answerOnScreen(tester));
      expect(find.text('Top!'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final right = _answerOnScreen(tester);
      await _type(tester, right + 1);
      expect(find.textContaining('= $right'), findsOneWidget);
      expect(find.text('Verder'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('key-ok')));
      await tester.pumpAndSettle();
      expect(find.text('Verder'), findsNothing);

      expect(s.kid.history[2], '10');
    });

    testWidgets('hele ronde meerkeuze eindigt met uitslag', (tester) async {
      _phone(tester);
      final s = await _state(kid: {'name': 'Noor'});
      await tester.pumpWidget(AppScope(
        state: s,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(
                builder: (_) => GameScreen(mode: GameMode.choice, rng: Random(2)),
              )),
              child: const Text('start'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('start'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 10; i++) {
        final ans = _answerOnScreen(tester);
        await tester.tap(find.byKey(ValueKey('option-$ans')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
      }
      expect(find.text('Klaar, Noor!'), findsOneWidget);
      expect(find.text('10 van 10 in één keer goed'), findsOneWidget);
      expect(find.byKey(const ValueKey('new-sticker')), findsOneWidget);
    });

    testWidgets('flitsen: tijd op toont het antwoord', (tester) async {
      _phone(tester);
      final s = await _state(kid: {'flash': 2, 'show': true});
      await _pumpGame(tester, s, GameMode.flash, 3);
      final right = _answerOnScreen(tester);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(find.textContaining('= $right'), findsOneWidget);
      expect(find.textContaining('Tijd op!'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Tijd op!'), findsNothing);
    });

    testWidgets('flitsen kijken en hardop zeggen: antwoord verschijnt vanzelf', (tester) async {
      _phone(tester);
      final s = await _state(kid: {'flash': 1, 'typing': false});
      await _pumpGame(tester, s, GameMode.flash, 4);
      expect(find.text('Zeg het antwoord hardop'), findsOneWidget);
      expect(find.byKey(const ValueKey('key-ok')), findsNothing);
      final right = _answerOnScreen(tester);
      await tester.pump(const Duration(milliseconds: 1100));
      final box = tester.widget<Text>(find.byKey(const ValueKey('answer-box'))).data;
      expect(box, '$right');
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('instellingen: taal wisselen', (tester) async {
      _phone(tester);
      final s = await _state();
      await _pumpApp(tester, s);
      await tester.tap(find.byKey(const ValueKey('open-settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lang-en')));
      await tester.pumpAndSettle();
      expect(s.lang, 'en');
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('volledige versie: kind toevoegen en kiezen', (tester) async {
      _phone(tester);
      final s = await _state(unlocked: true);
      await _pumpApp(tester, s);
      await tester.tap(find.byKey(const ValueKey('open-kids')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-kid')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('kid-name-field')), 'Sam');
      await tester.tap(find.byKey(const ValueKey('animal-fox')));
      await tester.pump();
      await tester.scrollUntilVisible(find.byKey(const ValueKey('save-kid')), 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.byKey(const ValueKey('save-kid')));
      await tester.pumpAndSettle();
      expect(s.kids.length, 2);
      expect(s.kid.name, 'Sam');
      expect(s.kid.animal, 'fox');
      expect(find.text('Wie oefent er?'), findsOneWidget);
      expect(find.text('Sam'), findsOneWidget);
    });

    testWidgets('met meerdere kinderen begint de app bij "Wie oefent er?"', (tester) async {
      _phone(tester);
      final s = await _state(unlocked: true, kids: [
        {'id': 'a', 'name': 'Noor'},
        {'id': 'b', 'name': 'Sam'},
      ]);
      await _pumpApp(tester, s);
      expect(find.text('Wie oefent er?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('kid-b')));
      await tester.pumpAndSettle();
      expect(s.kid.name, 'Sam');
      expect(find.byKey(const ValueKey('kid-name')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('kid-name'))).data, 'Sam');
    });

    testWidgets('gratis versie: kind toevoegen opent de ouder-controle', (tester) async {
      _phone(tester);
      await _pumpApp(tester, await _state());
      await tester.tap(find.byKey(const ValueKey('open-kids')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-kid')));
      await tester.pumpAndSettle();
      expect(find.text('Vraag het aan een volwassene'), findsOneWidget);
    });
  });

  group('iPad', () {
    test('indeling per venstergrootte', () {
      final phone = Fit.forSize(const Size(390, 844));
      expect(phone.zoom, 1);
      expect(phone.landscape, isFalse);

      final portrait = Fit.forSize(const Size(834, 1194));
      expect(portrait.landscape, isFalse);
      expect(portrait.zoom, closeTo(1194 / 900, 0.001));

      final mini = Fit.forSize(const Size(744, 1133));
      expect(mini.landscape, isFalse);
      expect(mini.zoom, greaterThan(1.2));

      // iPad 11" liggend: heel licht vergroot (1194 / 1180).
      final landscape = Fit.forSize(const Size(1194, 834));
      expect(landscape.landscape, isTrue);
      expect(landscape.zoom, closeTo(1194 / 1180, 0.001));

      // iPad mini liggend: geen vergroting.
      expect(Fit.forSize(const Size(1133, 744)).zoom, 1);

      final big = Fit.forSize(const Size(1366, 1024));
      expect(big.landscape, isTrue);
      expect(big.zoom, closeTo(1366 / 1180, 0.001));

      // Twee apps naast elkaar: smal venster krijgt de iPhone-indeling.
      final split = Fit.forSize(const Size(597, 834));
      expect(split.zoom, 1);
      expect(split.landscape, isFalse);
      expect(Fit.forSize(const Size(800, 834)).landscape, isFalse);
      expect(Fit.forSize(Size.zero).zoom, 1);
    });

    testWidgets('liggend: tafels links, spelvormen rechts, alles zichtbaar', (tester) async {
      _screen(tester, 1194, 834);
      await _pumpApp(tester, await _state());
      final tile = tester.getCenter(find.byKey(const ValueKey('table-1')));
      final mode = tester.getCenter(find.byKey(const ValueKey('mode-practice')));
      expect(mode.dx, greaterThan(tile.dx + 300));
      for (final k in ['table-10', 'mode-flash', 'open-book']) {
        final r = tester.getRect(find.byKey(ValueKey(k)));
        expect(r.bottom, lessThan(834), reason: k);
      }
      await tester.tap(find.byKey(const ValueKey('mode-choice')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('question')), findsOneWidget);
    });

    testWidgets('liggend: som links, grote toetsen rechts, oefenen werkt', (tester) async {
      _screen(tester, 1194, 834);
      final s = await _state();
      await _pumpGame(tester, s, GameMode.practice, 1);
      final q = tester.getRect(find.byKey(const ValueKey('question')));
      final five = tester.getRect(find.byKey(const ValueKey('key-5')));
      expect(five.left, greaterThan(q.right));
      expect(five.height, greaterThan(72));
      expect(tester.getRect(find.byKey(const ValueKey('key-0'))).bottom, lessThan(834));
      await _type(tester, _answerOnScreen(tester));
      expect(find.text('Top!'), findsOneWidget);
    });

    testWidgets('liggend: meerkeuze tot uitslag, knoppen naast de score', (tester) async {
      _screen(tester, 1194, 834);
      final s = await _state(kid: {'name': 'Noor'});
      await _playChoiceRound(tester, s);
      expect(find.text('Klaar, Noor!'), findsOneWidget);
      final title = tester.getRect(find.byKey(const ValueKey('result-title')));
      final again = tester.getRect(find.byKey(const ValueKey('again')));
      expect(again.left, greaterThan(title.right));
      expect(tester.getRect(find.byKey(const ValueKey('home'))).bottom, lessThan(834));
    });

    testWidgets('liggend: kinderen in twee kolommen', (tester) async {
      _screen(tester, 1194, 834);
      final s = await _state(unlocked: true, kids: [
        {'id': 'a', 'name': 'Noor'},
        {'id': 'b', 'name': 'Sam'},
      ]);
      await _pumpApp(tester, s);
      final a = tester.getRect(find.byKey(const ValueKey('kid-a')));
      final b = tester.getRect(find.byKey(const ValueKey('kid-b')));
      expect(b.left, greaterThan(a.right));
      expect((b.top - a.top).abs(), lessThan(2));
      await tester.tap(find.byKey(const ValueKey('kid-b')));
      await tester.pumpAndSettle();
      expect(s.kid.name, 'Sam');
    });

    testWidgets('staand: zelfde indeling, alles groter', (tester) async {
      _screen(tester, 834, 1194);
      final s = await _state();
      await _pumpGame(tester, s, GameMode.practice, 1);
      final q = tester.getRect(find.byKey(const ValueKey('question')));
      final five = tester.getRect(find.byKey(const ValueKey('key-5')));
      expect(five.top, greaterThan(q.bottom));
      expect(five.height, greaterThan(72));
      expect(tester.getRect(find.byKey(const ValueKey('key-0'))).bottom, lessThan(1194));
      await _type(tester, _answerOnScreen(tester));
      expect(find.text('Top!'), findsOneWidget);
    });

    testWidgets('twee apps naast elkaar: gewone iPhone-indeling', (tester) async {
      _screen(tester, 597, 834);
      final s = await _state();
      await _pumpGame(tester, s, GameMode.practice, 1);
      final q = tester.getRect(find.byKey(const ValueKey('question')));
      final five = tester.getRect(find.byKey(const ValueKey('key-5')));
      expect(five.top, greaterThan(q.bottom));
      expect(five.height, lessThanOrEqualTo(72));
    });

    testWidgets('schermen zonder overloop op iPad mini liggend', (tester) async {
      _screen(tester, 1133, 744);
      final s = await _state(unlocked: true);
      await _pumpApp(tester, s);
      await tester.tap(find.byKey(const ValueKey('open-settings')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-book')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mode-practice')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('key-ok')), findsOneWidget);
      expect(tester.getRect(find.byKey(const ValueKey('key-0'))).bottom, lessThan(744));
    });
  });
}
