// Tests voor opslag, vertalingen en schermen.
// (Bestandsnaam widget_test.dart zodat "flutter create" er geen voorbeeld overheen zet.)

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tafelflitser/l10n.dart';
import 'package:tafelflitser/logic.dart';
import 'package:tafelflitser/main.dart';
import 'package:tafelflitser/screens/game_screen.dart';
import 'package:tafelflitser/state.dart';

Future<AppState> _state([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues({'tf.lang': 'nl', ...values});
  return AppState.load();
}

/// Schermgrootte van een gewone iPhone (390 × 844 punten).
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Future<void> _pumpApp(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(AppScope(state: state, child: const TafelApp()));
  await tester.pumpAndSettle();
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

  group('opslag', () {
    test('instellingen blijven bewaard', () async {
      final s = await _state();
      s.setFlashSeconds(3);
      s.setRoundLength(20);
      s.setTyping(false);
      s.setLang('de');
      s.record(2, true);
      await Future<void>.delayed(Duration.zero);
      final again = await AppState.load();
      expect(again.flashSeconds, 3);
      expect(again.roundLength, 20);
      expect(again.typing, isFalse);
      expect(again.lang, 'de');
      expect(again.history[2], '1');
    });

    test('kapotte opgeslagen gegevens geven veilige waarden', () async {
      final s = await _state({
        'tf.tables': <String>['x', '3', '99'],
        'tf.flashSeconds': 99,
        'tf.roundLength': 'tien',
        'tf.history': 'geen json',
        'tf.lang': 'klingon',
      });
      expect(s.selected, {2}); // 3 zit op slot, rest ongeldig
      expect(s.flashSeconds, 5);
      expect(s.roundLength, 10);
      expect(s.history, isEmpty);
      expect(L.languages, contains(s.lang));
    });

    test('gratis versie: alleen 1, 2, 5 en 10', () async {
      final s = await _state();
      expect(s.toggleTable(7), isFalse);
      expect(s.selected.contains(7), isFalse);
      s.selectAll();
      expect(s.selected, {1, 2, 5, 10});
      await s.setUnlocked(true);
      expect(s.toggleTable(7), isTrue);
      s.selectAll();
      expect(s.selected.length, 10);
    });

    test('laatste tafel kan niet uit', () async {
      final s = await _state();
      expect(s.selected, {2});
      s.toggleTable(2);
      expect(s.selected, {2});
    });
  });

  group('schermen', () {
    testWidgets('start toont titel, tien tafels en drie spelvormen', (tester) async {
      _phone(tester);
      await _pumpApp(tester, await _state());
      expect(find.text('Tafelflitser'), findsOneWidget);
      for (var t = 1; t <= 10; t++) {
        expect(find.byKey(ValueKey('table-$t')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('mode-practice')), findsOneWidget);
      expect(find.byKey(const ValueKey('mode-choice')), findsOneWidget);
      expect(find.byKey(const ValueKey('mode-flash')), findsOneWidget);
    });

    testWidgets('tafel op slot opent de ouder-controle', (tester) async {
      _phone(tester);
      await _pumpApp(tester, await _state());
      await tester.tap(find.byKey(const ValueKey('table-7')));
      await tester.pumpAndSettle();
      expect(find.text('Vraag het aan een volwassene'), findsOneWidget);
      expect(find.byKey(const ValueKey('gate-words')), findsOneWidget);
    });

    testWidgets('rustig oefenen: goed antwoord geeft compliment, fout komt terug', (tester) async {
      _phone(tester);
      final s = await _state({'tf.roundLength': 10});
      await tester.pumpWidget(AppScope(
        state: s,
        child: MaterialApp(home: GameScreen(mode: GameMode.practice, rng: Random(1))),
      ));
      await tester.pump();

      // Eerste som goed.
      await _type(tester, _answerOnScreen(tester));
      expect(find.byKey(const ValueKey('fb-good')), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));

      // Tweede som fout: uitleg en knop Verder.
      final right = _answerOnScreen(tester);
      await _type(tester, right + 1);
      expect(find.byKey(const ValueKey('fb-wrong')), findsOneWidget);
      expect(find.textContaining('= $right'), findsOneWidget);
      expect(find.text('Verder'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('key-ok')));
      await tester.pump();
      expect(find.byKey(const ValueKey('fb-wrong')), findsNothing);

      // Sterren worden bijgehouden.
      expect(s.history[2], '10');
    });

    testWidgets('hele ronde meerkeuze eindigt met uitslag', (tester) async {
      _phone(tester);
      final s = await _state({'tf.roundLength': 10});
      await tester.pumpWidget(AppScope(
        state: s,
        child: MaterialApp(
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
      expect(find.text('10 van 10 in één keer goed'), findsOneWidget);
    });

    testWidgets('flitsen: tijd op toont het antwoord', (tester) async {
      _phone(tester);
      final s = await _state({'tf.flashSeconds': 2, 'tf.showAnswer': true});
      await tester.pumpWidget(AppScope(
        state: s,
        child: MaterialApp(home: GameScreen(mode: GameMode.flash, rng: Random(3))),
      ));
      await tester.pump();
      final right = _answerOnScreen(tester);
      await tester.pump(const Duration(milliseconds: 2100));
      expect(find.byKey(const ValueKey('fb-late')), findsOneWidget);
      expect(find.textContaining('= $right'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const ValueKey('fb-late')), findsNothing);
    });

    testWidgets('flitsen kijken en hardop zeggen: antwoord verschijnt vanzelf', (tester) async {
      _phone(tester);
      final s = await _state({'tf.flashSeconds': 1, 'tf.typing': false});
      await tester.pumpWidget(AppScope(
        state: s,
        child: MaterialApp(home: GameScreen(mode: GameMode.flash, rng: Random(4))),
      ));
      await tester.pump();
      expect(find.text('Zeg het antwoord hardop'), findsOneWidget);
      expect(find.byKey(const ValueKey('key-ok')), findsNothing);
      final right = _answerOnScreen(tester);
      await tester.pump(const Duration(milliseconds: 1100));
      final box = tester.widget<Text>(find.byKey(const ValueKey('answer-box'))).data;
      expect(box, '$right');
      await tester.pump(const Duration(seconds: 2));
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
  });
}
