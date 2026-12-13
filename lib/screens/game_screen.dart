// Het spel: rustig oefenen, meerkeuze en flitsen, met de Flitsuil als coach.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.mode, this.rng});

  final GameMode mode;

  /// Vaste toevalsgenerator voor tests.
  final Random? rng;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// Wat er na een antwoord te zien is.
enum _Fb { none, good, wrong, late, reveal }

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final AppState app;
  late final Random rng;
  late final Round round;
  late final AnimationController clock;
  late final bool lookOnly; // flitsen zonder intikken: kijken en hardop zeggen
  late final bool showAnswer;

  late Question shown;
  String typed = '';
  int? picked;
  List<int> options = const [];
  _Fb fb = _Fb.none;
  int goodText = 0;
  int bounce = 0; // verhoogt bij elk goed antwoord: uil springt
  int shake = 0; // verhoogt bij elke fout: kaart schudt
  int? newSticker;
  Timer? _next;

  bool get isFlash => widget.mode == GameMode.flash;
  bool get isPractice => widget.mode == GameMode.practice;
  bool get isChoice => widget.mode == GameMode.choice;

  @override
  void initState() {
    super.initState();
    app = AppScope.read(context);
    rng = widget.rng ?? Random();
    final k = app.kid;
    lookOnly = isFlash && !k.typing;
    showAnswer = k.showAnswer;
    round = Round(tables: k.selected, length: k.roundLength, repeatMistakes: isPractice, rng: rng);
    clock = AnimationController(vsync: this, duration: Duration(seconds: k.flashSeconds))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _onTimeUp();
      });
    _startQuestion();
  }

  @override
  void dispose() {
    _next?.cancel();
    clock.dispose();
    super.dispose();
  }

  void _startQuestion() {
    shown = round.current;
    typed = '';
    picked = null;
    fb = _Fb.none;
    if (isChoice) options = choiceOptions(shown, rng);
    if (isFlash) clock.forward(from: 0);
  }

  void _advance() {
    _next?.cancel();
    if (!mounted) return;
    if (round.done) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(mode: widget.mode, round: round, lookOnly: lookOnly, newSticker: newSticker),
        ),
      );
      return;
    }
    setState(_startQuestion);
  }

  void _onTimeUp() {
    if (!mounted || fb != _Fb.none || round.done) return;
    if (lookOnly) {
      round.pass();
      if (showAnswer) {
        setState(() {
          fb = _Fb.reveal;
          bounce++;
        });
        _next = Timer(const Duration(milliseconds: 2000), _advance);
      } else {
        _advance();
      }
      return;
    }
    _submit(null);
  }

  void _submit(int? value) {
    if (fb != _Fb.none || round.done) return;
    clock.stop();
    final retry = round.currentIsRetry;
    final ok = round.answer(value);
    if (!retry) {
      final s = app.record(shown.table, ok);
      newSticker ??= s;
    }
    buzz(ok ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact());
    setState(() {
      fb = ok ? _Fb.good : (value == null ? _Fb.late : _Fb.wrong);
      if (ok) {
        goodText = (goodText + 1) % 3;
        bounce++;
      } else {
        shake++;
      }
    });
    if (ok) {
      _next = Timer(const Duration(milliseconds: 800), _advance);
    } else if (isPractice) {
      // Rustig oefenen: het kind tikt zelf op Verder.
    } else {
      final ms = (isChoice || showAnswer) ? 2000 : 1100;
      _next = Timer(Duration(milliseconds: ms), _advance);
    }
  }

  void _digit(int d) {
    if (fb != _Fb.none || typed.length >= 3) return;
    setState(() => typed += '$d');
  }

  void _delete() {
    if (fb != _Fb.none || typed.isEmpty) return;
    setState(() => typed = typed.substring(0, typed.length - 1));
  }

  void _ok() {
    if (fb == _Fb.wrong && isPractice) {
      _advance();
      return;
    }
    if (fb != _Fb.none || typed.isEmpty) return;
    _submit(int.parse(typed));
  }

  void _pick(int v) {
    if (fb != _Fb.none) return;
    picked = v;
    _submit(v);
  }

  Future<void> _quit() async {
    final l = L.read(context);
    final running = isFlash && clock.isAnimating;
    final hadNext = _next?.isActive ?? false;
    _next?.cancel();
    clock.stop();
    final stop = await confirm(
      context,
      title: l.t('game.quit.title'),
      yes: l.t('game.quit'),
      no: l.t('game.quit.no'),
    );
    if (!mounted) return;
    if (stop) {
      Navigator.of(context).pop();
    } else if (hadNext) {
      _advance();
    } else if (running && fb == _Fb.none) {
      clock.forward();
    }
  }

  String _sum(Question q) => '${q.factor} × ${q.table}';

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final pal = Pal.of(context);
    final k = app.kid;
    final step = min(round.position + (fb == _Fb.none ? 1 : 0), round.total);

    // Wat de uil zegt.
    final q = shown;
    final args = {'sum': _sum(q), 'ans': '${q.answer}'};
    final allowAnswer = isPractice || isChoice || showAnswer;
    var say = '';
    var mood = OwlMood.wait;
    var sayColor = pal.ink;
    switch (fb) {
      case _Fb.none:
        say = lookOnly ? l.t('game.sayIt') : (round.position == 0 ? l.t('owl.go') : '');
      case _Fb.good:
        say = l.t('game.good${goodText + 1}');
        mood = OwlMood.happy;
        sayColor = C.good;
      case _Fb.wrong:
        say = allowAnswer ? l.t('game.wrong', args) : l.t('game.wrongPlain');
        mood = OwlMood.help;
        sayColor = C.bad;
      case _Fb.late:
        say = allowAnswer ? l.t('game.late', args) : l.t('game.latePlain');
        mood = OwlMood.help;
        sayColor = C.bad;
      case _Fb.reveal:
        say = '${_sum(q)} = ${q.answer}';
        mood = OwlMood.happy;
        sayColor = C.good;
    }

    final wide = Fit.of(context).landscape;
    final owlRow = SizedBox(
      height: wide ? 124 : 88,
      child: Row(
        children: [
          Motion(
            key: ValueKey('owl-$bounce'),
            kind: bounce == 0 ? MotionKind.none : MotionKind.hop,
            child: Owl(mood: mood, size: wide ? 112 : 72),
          ),
          const SizedBox(width: 6),
          if (say.isNotEmpty)
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Bubble(key: const ValueKey('owl-says'), text: say, color: sayColor, fontSize: wide ? 24 : 20),
              ),
            ),
        ],
      ),
    );
    final card = Motion(
      key: ValueKey('card-$shake'),
      kind: shake == 0 ? MotionKind.none : MotionKind.shake,
      child: _questionCard(l, pal, big: wide),
    );

    // iPad liggend: uil en som links, toetsen of antwoorden groot rechts.
    final List<Widget> body = wide
        ? [
            Expanded(
              child: lookOnly
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [owlRow, const SizedBox(height: 18), card],
                        ),
                      ),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [owlRow, const SizedBox(height: 18), card],
                          ),
                        ),
                        const SizedBox(width: 44),
                        Expanded(
                          // Column geeft de toetsen hun eigen hoogte en zet ze in het midden.
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [_input(l, big: true)],
                          ),
                        ),
                      ],
                    ),
            ),
          ]
        : [
            const SizedBox(height: 6),
            owlRow,
            Expanded(child: Center(child: card)),
            const SizedBox(height: 14),
            _input(l),
          ];

    return SkyScaffold(
      maxWidth: 520,
      split: true,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          children: [
            Row(
              children: [
                IconChunk(key: const ValueKey('quit'), icon: Icons.close_rounded, label: l.t('game.quit'), onTap: _quit),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Semantics(
                        label: l.t('game.progress', {'i': '$step', 'n': '${round.total}'}),
                        child: _Bar(value: round.total == 0 ? 0 : round.position / round.total, color: C.good),
                      ),
                      if (isFlash) ...[
                        const SizedBox(height: 8),
                        AnimatedBuilder(
                          animation: clock,
                          builder: (_, __) => _Bar(
                            value: fb == _Fb.none ? 1 - clock.value : 0,
                            color: clock.value > 0.75 ? C.bad : C.sun,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimalHead(animal: k.animal, color: k.color, size: 48),
              ],
            ),
            ...body,
          ],
        ),
      ),
    );
  }

  Widget _questionCard(L l, Pal pal, {bool big = false}) {
    final q = shown;
    final Color border;
    switch (fb) {
      case _Fb.good:
        border = C.good;
      case _Fb.wrong:
      case _Fb.late:
        border = C.bad;
      case _Fb.reveal:
        border = C.blue;
      case _Fb.none:
        border = pal.card;
    }

    String box;
    Color boxColor = pal.ink;
    if (fb == _Fb.reveal) {
      box = '${q.answer}';
      boxColor = C.blue;
    } else if (isChoice) {
      box = picked == null ? '?' : '$picked';
    } else {
      box = typed.isEmpty ? '?' : typed;
    }
    if (fb == _Fb.good) boxColor = C.good;
    if (fb == _Fb.wrong || fb == _Fb.late) boxColor = C.bad;

    return Chunky(
      padding: EdgeInsets.symmetric(horizontal: big ? 20 : 16, vertical: big ? 44 : 24),
      border: Border.all(color: border, width: 5),
      child: Semantics(
        label: '${q.factor} ${l.t('times.word')} ${q.table}',
        child: ExcludeSemantics(
          child: SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_sum(q)} =',
                    key: const ValueKey('question'),
                    style: TextStyle(fontSize: big ? 80 : 64, fontWeight: FontWeight.w700, color: pal.ink),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    constraints: const BoxConstraints(minWidth: 120),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(color: pal.sky2, borderRadius: BorderRadius.circular(18)),
                    alignment: Alignment.center,
                    child: Text(
                      box,
                      key: const ValueKey('answer-box'),
                      style: TextStyle(fontSize: big ? 80 : 64, fontWeight: FontWeight.w700, color: boxColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(L l, {bool big = false}) {
    if (lookOnly) return const SizedBox(height: 30);
    final screenH = MediaQuery.sizeOf(context).height;
    final optionH = big ? (screenH * 0.24).clamp(96.0, 170.0).toDouble() : 88.0;
    if (isChoice) {
      const order = [0, 3, 5, 7];
      Widget option(int i) {
        final v = options[i];
        var c = C.keys[order[i % 4]];
        if (fb != _Fb.none && v == shown.answer) {
          c = C.good;
        } else if (fb == _Fb.wrong && v == picked) {
          c = C.bad;
        } else if (fb != _Fb.none) {
          c = const Color(0xFF9AA3BF);
        }
        return Chunky(
          key: ValueKey('option-$v'),
          onTap: () => _pick(v),
          enabled: fb == _Fb.none || v == shown.answer || v == picked,
          color: c,
          edge: C.darker(c),
          label: '$v',
          child: SizedBox(
            height: optionH,
            child: Center(
              child: ExcludeSemantics(
                child: Text('$v', style: TextStyle(fontSize: big ? 56 : 40, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            for (var i = 0; i + 1 < options.length; i += 2)
              Padding(
                padding: EdgeInsets.only(bottom: big ? 18 : 14),
                child: Row(
                  children: [
                    Expanded(child: option(i)),
                    SizedBox(width: big ? 18 : 14),
                    Expanded(child: option(i + 1)),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    final waitingForNext = fb == _Fb.wrong && isPractice;
    return NumPad(
      onDigit: _digit,
      onDelete: _delete,
      onOk: _ok,
      okLabel: waitingForNext ? l.t('game.next') : l.t('key.ok'),
      deleteLabel: l.t('key.delete'),
      digitsEnabled: fb == _Fb.none,
      big: big,
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 14,
          color: Colors.white.withValues(alpha: 0.5),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0).toDouble(),
            child: Container(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
            ),
          ),
        ),
      );
}
