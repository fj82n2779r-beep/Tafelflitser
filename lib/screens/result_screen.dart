// Uitslag van een ronde: juichende Flitsuil, sterren, score, nieuwe sticker,
// sommen om nog te oefenen en confetti bij een goede ronde.

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.mode,
    required this.round,
    required this.lookOnly,
    this.newSticker,
  });

  final GameMode mode;
  final Round round;
  final bool lookOnly;
  final int? newSticker;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final k = app.kid;
    final stars = starsFor(round.firstTryCorrect, round.length);
    final mistakes = round.mistakes;
    final great = lookOnly || stars >= 2;
    final title = k.name == null ? l.t('result.title') : l.t('result.titleKid', {'name': k.name!});
    final wide = Fit.of(context).landscape;

    return Stack(
      children: [
        SkyScaffold(
          split: true,
          body: TwoCols(
            // iPad liggend: uil en score links, nog oefenen en knoppen rechts.
            centered: true,
            left: [
              Center(
                child: Motion(
                  kind: MotionKind.hop,
                  child: Owl(mood: great ? OwlMood.cheer : OwlMood.happy, size: 120),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                key: const ValueKey('result-title'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.1),
              ),
              const SizedBox(height: 14),
              Chunky(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  children: [
                    if (lookOnly)
                      Text(
                        l.t('result.looked', {'n': '${round.position}'}),
                        key: const ValueKey('result-text'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                      )
                    else ...[
                      Semantics(
                        label: l.t('stars.label', {'n': '$stars'}),
                        child: ExcludeSemantics(child: StarRow(stars: stars, size: 64)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.t('result.score', {'c': '${round.firstTryCorrect}', 'n': '${round.length}'}),
                        key: const ValueKey('result-text'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mistakes.isEmpty ? l.t('result.perfect') : l.t('owl.keepGoing'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: C.good),
                      ),
                    ],
                  ],
                ),
              ),
              if (newSticker != null) ...[
                const SizedBox(height: 16),
                Chunky(
                  key: const ValueKey('new-sticker'),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      Sticker(table: newSticker!, earned: true, size: 64),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(l.t('sticker.new'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            right: [
              if (!lookOnly && mistakes.isNotEmpty) ...[
                if (!wide) const SizedBox(height: 22),
                Text(l.t('result.mistakes'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  children: [
                    for (final q in mistakes)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: pal.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: C.table(q.table), offset: const Offset(0, 4))],
                        ),
                        child: Text(
                          '${q.factor} × ${q.table} = ${q.answer}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
              ] else if (!wide)
                const SizedBox(height: 28),
              BigButton(
                key: const ValueKey('again'),
                label: l.t('result.again'),
                icon: Icons.replay_rounded,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => GameScreen(mode: mode)),
                ),
              ),
              const SizedBox(height: 14),
              BigButton(
                key: const ValueKey('home'),
                label: l.t('result.home'),
                primary: false,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        if (great || newSticker != null) const Positioned.fill(child: Confetti()),
      ],
    );
  }
}
