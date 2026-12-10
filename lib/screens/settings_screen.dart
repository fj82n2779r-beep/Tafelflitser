// Instellingen: taal (hele app), per kind rondelengte en flitsen,
// volledige versie, aankoop herstellen en sterren wissen.

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'unlock_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _restore(BuildContext context) async {
    final app = AppScope.read(context);
    final l = L(app.lang);
    final messenger = ScaffoldMessenger.of(context);
    final p = app.purchases;
    if (p == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.t('buy.unavailable'))));
      return;
    }
    await p.restore();
    messenger.showSnackBar(SnackBar(content: Text(l.t(p.errorKey ?? 'buy.restoreDone'))));
  }

  Future<void> _reset(BuildContext context) async {
    final app = AppScope.read(context);
    final l = L(app.lang);
    final name = app.kid.name ?? l.t('kids.default');
    final ok = await confirm(
      context,
      title: l.t('settings.reset'),
      body: l.t('kids.starsBody', {'name': name}),
      yes: l.t('settings.reset.yes'),
      no: l.t('cancel'),
      danger: true,
    );
    if (ok) app.resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final k = app.kid;
    const h = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

    Widget choice(String label, bool on, VoidCallback onTap, {Key? key}) => Chunky(
          key: key,
          onTap: onTap,
          selected: on,
          color: on ? C.blue : pal.card,
          edge: on ? C.darker(C.blue) : pal.edge,
          radius: 18,
          depth: 4,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, color: on ? Colors.white : pal.ink),
          ),
        );

    return SkyScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          TopBar(title: l.t('settings.title'), backLabel: l.t('result.home')),
          Text(l.t('settings.language'), style: h),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: [
              for (final code in L.languages)
                choice(L.names[code]!, app.lang == code, () => app.setLang(code), key: ValueKey('lang-$code')),
            ],
          ),
          const SizedBox(height: 24),
          Chunky(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AnimalHead(animal: k.animal, color: k.color, size: 44),
                const SizedBox(width: 12),
                Expanded(child: Text(l.t('settings.forKid', {'name': k.name ?? l.t('kids.default')}))),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(l.t('settings.round'), style: h),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < roundLengths.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: choice('${roundLengths[i]}', k.roundLength == roundLengths[i],
                      () => app.setRoundLength(roundLengths[i])),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),
          Text(l.t('settings.flash'), style: h),
          const SizedBox(height: 10),
          Chunky(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('settings.flashTime', {'n': '${k.flashSeconds}'})),
                Slider(
                  key: const ValueKey('flash-slider'),
                  value: k.flashSeconds.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: '${k.flashSeconds}',
                  activeColor: C.blue,
                  onChanged: (v) => app.setFlashSeconds(v.round()),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: C.good,
                  title: Text(l.t('settings.showAnswer'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l.t('settings.showAnswer.sub'), style: TextStyle(color: pal.muted)),
                  value: k.showAnswer,
                  onChanged: app.setShowAnswer,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: C.good,
                  title: Text(l.t('settings.typing'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l.t('settings.typing.sub'), style: TextStyle(color: pal.muted)),
                  value: k.typing,
                  onChanged: app.setTyping,
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 22),
          Text(l.t('settings.full'), style: h),
          const SizedBox(height: 10),
          if (app.unlocked)
            Chunky(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: C.good),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.t('settings.unlocked'))),
                ],
              ),
            )
          else
            BigButton(
              label: l.t('settings.unlock'),
              icon: Icons.lock_open_rounded,
              onTap: () => pushScreen(context, const UnlockScreen()),
            ),
          const SizedBox(height: 14),
          BigButton(label: l.t('settings.restore'), primary: false, onTap: () => _restore(context)),
          const SizedBox(height: 24),
          BigButton(
            label: l.t('settings.reset'),
            icon: Icons.star_outline_rounded,
            primary: false,
            onTap: () => _reset(context),
          ),
        ],
      ),
    );
  }
}
