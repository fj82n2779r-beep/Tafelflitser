// Uitslag van een ronde: sterren, score en sommen om nog te oefenen.

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../logic.dart';
import '../theme.dart';
import '../widgets.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.mode, required this.round, required this.lookOnly});

  final GameMode mode;
  final Round round;
  final bool lookOnly;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final stars = starsFor(round.firstTryCorrect, round.length);
    final mistakes = round.mistakes;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: Text(l.t('result.title'))),
      body: SafeArea(
        child: Narrow(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  children: [
                    if (lookOnly) ...[
                      const Icon(Icons.bolt_rounded, size: 72, color: C.sun),
                      const SizedBox(height: 10),
                      Text(
                        l.t('result.looked', {'n': '${round.position}'}),
                        key: const ValueKey('result-text'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ] else ...[
                      Semantics(
                        label: l.t('stars.label', {'n': '$stars'}),
                        child: StarRow(stars: stars, size: 64),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.t('result.score', {
                          'c': '${round.firstTryCorrect}',
                          'n': '${round.length}',
                        }),
                        key: const ValueKey('result-text'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      if (mistakes.isEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.t('result.perfect'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 17, color: C.good, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (!lookOnly && mistakes.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  l.t('result.mistakes'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in mistakes)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: C.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: C.table(q.table), width: 2),
                        ),
                        child: Text(
                          '${q.factor} × ${q.table} = ${q.answer}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 28),
              FilledButton.icon(
                key: const ValueKey('again'),
                icon: const Icon(Icons.replay_rounded),
                label: Text(l.t('result.again')),
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => GameScreen(mode: mode)),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const ValueKey('home'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.t('result.home')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
