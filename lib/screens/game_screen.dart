// Het spel: rustig oefenen, meerkeuze en flitsen.

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  Timer? _next;

  bool get isFlash => widget.mode == GameMode.flash;
  bool get isPractice => widget.mode == GameMode.practice;
  bool get isChoice => widget.mode == GameMode.choice;

  @override
  void initState() {
    super.initState();
    app = AppScope.read(context);
    rng = widget.rng ?? Random();
    lookOnly = isFlash && !app.typing;
    showAnswer = app.showAnswer;
    round = Round(
      tables: app.selected,
      length: app.roundLength,
      repeatMistakes: isPractice,
      rng: rng,
    );
    clock = AnimationController(vsync: this, duration: Duration(seconds: app.flashSeconds))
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
          builder: (_) => ResultScreen(mode: widget.mode, round: round, lookOnly: lookOnly),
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
        setState(() => fb = _Fb.reveal);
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
    if (!retry) app.record(shown.table, ok);
    buzz(ok ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact());
    setState(() {
      fb = ok ? _Fb.good : (value == null ? _Fb.late : _Fb.wrong);
      if (ok) goodText = (goodText + 1) % 3;
    });
    if (ok) {
      _next = Timer(const Duration(milliseconds: 750), _advance);
    } else if (isPractice) {
      // Rustig oefenen: het kind tikt zelf op Verder.
    } else {
      final ms = (isChoice || showAnswer) ? 1900 : 1000;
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
    final stop = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.t('game.quit.title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.t('game.quit.no'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.t('game.quit'))),
        ],
      ),
    );
    if (!mounted) return;
    if (stop == true) {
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
    final title = l.t(switch (widget.mode) {
      GameMode.practice => 'mode.practice',
      GameMode.choice => 'mode.choice',
      GameMode.flash => 'mode.flash',
    });
    final step = min(round.position + (fb == _Fb.none ? 1 : 0), round.total);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey('quit'),
          tooltip: l.t('game.quit'),
          icon: const Icon(Icons.close_rounded, size: 28),
          onPressed: _quit,
        ),
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(26),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Semantics(
              label: l.t('game.progress', {'i': '$step', 'n': '${round.total}'}),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: round.total == 0 ? 0 : round.position / round.total,
                  minHeight: 10,
                  backgroundColor: C.line,
                  color: C.good,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Narrow(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                if (isFlash) _countdown(),
                Expanded(child: Center(child: _questionCard(l))),
                SizedBox(height: 64, child: Center(child: _feedback(l))),
                const SizedBox(height: 6),
                _input(l),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _countdown() => AnimatedBuilder(
        animation: clock,
        builder: (_, __) => ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fb == _Fb.none ? 1 - clock.value : 0,
            minHeight: 12,
            backgroundColor: C.line,
            color: clock.value > 0.75 ? C.bad : C.sun,
          ),
        ),
      );

  Widget _questionCard(L l) {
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
        border = C.line;
    }

    // Wat er in het antwoordvak staat.
    String box;
    Color boxColor = C.ink;
    if (fb == _Fb.reveal) {
      box = '${q.answer}';
      boxColor = C.blue;
    } else if (isChoice) {
      box = picked == null ? '?' : '$picked';
      if (fb == _Fb.good) boxColor = C.good;
      if (fb == _Fb.wrong) boxColor = C.bad;
    } else {
      box = typed.isEmpty ? '?' : typed;
      if (fb == _Fb.good) boxColor = C.good;
      if (fb == _Fb.wrong || fb == _Fb.late) boxColor = C.bad;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: border, width: 4),
      ),
      child: Semantics(
        liveRegion: true,
        label: '${q.factor} ${l.t('times.word')} ${q.table}',
        child: ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_sum(q)} =',
                  key: const ValueKey('question'),
                  style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: C.ink),
                ),
                const SizedBox(width: 14),
                Container(
                  constraints: const BoxConstraints(minWidth: 110),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  decoration: BoxDecoration(
                    color: C.bg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    box,
                    key: const ValueKey('answer-box'),
                    style: TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: boxColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _feedback(L l) {
    final q = shown;
    final args = {'sum': _sum(q), 'ans': '${q.answer}'};
    final allowAnswer = isPractice || isChoice || showAnswer;
    switch (fb) {
      case _Fb.none:
        return lookOnly
            ? Text(
                l.t('game.sayIt'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: C.muted, fontWeight: FontWeight.w600),
              )
            : const SizedBox.shrink();
      case _Fb.good:
        return _FeedbackText(
          key: const ValueKey('fb-good'),
          text: l.t('game.good${goodText + 1}'),
          color: C.good,
          icon: Icons.check_circle_rounded,
        );
      case _Fb.wrong:
        return _FeedbackText(
          key: const ValueKey('fb-wrong'),
          text: allowAnswer ? l.t('game.wrong', args) : l.t('game.wrongPlain'),
          color: C.bad,
          icon: Icons.cancel_rounded,
        );
      case _Fb.late:
        return _FeedbackText(
          key: const ValueKey('fb-late'),
          text: allowAnswer ? l.t('game.late', args) : l.t('game.latePlain'),
          color: C.bad,
          icon: Icons.timer_off_rounded,
        );
      case _Fb.reveal:
        return const SizedBox.shrink();
    }
  }

  Widget _input(L l) {
    if (lookOnly) return const SizedBox(height: 40);
    if (isChoice) {
      Widget option(int v) {
        Color bg = C.card;
        Color fg = C.ink;
        if (fb != _Fb.none && v == shown.answer) {
          bg = C.good;
          fg = Colors.white;
        } else if (fb == _Fb.wrong && v == picked) {
          bg = C.bad;
          fg = Colors.white;
        }
        return Padding(
          padding: const EdgeInsets.all(6),
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              key: ValueKey('option-$v'),
              borderRadius: BorderRadius.circular(22),
              onTap: fb == _Fb.none ? () => _pick(v) : null,
              child: Container(
                height: 86,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: C.line, width: 1.5),
                ),
                child: Text(
                  '$v',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: fg),
                ),
              ),
            ),
          ),
        );
      }

      final o = options;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i + 1 < o.length; i += 2)
            Row(children: [Expanded(child: option(o[i])), Expanded(child: option(o[i + 1]))]),
          const SizedBox(height: 20),
        ],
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
      okColor: waitingForNext ? C.good : C.blue,
    );
  }
}

class _FeedbackText extends StatelessWidget {
  const _FeedbackText({super.key, required this.text, required this.color, required this.icon});

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      );
}
