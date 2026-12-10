// Instellingen: taal, rondelengte, flitsen, volledige versie, privacy.

import 'package:flutter/material.dart';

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
    messenger.showSnackBar(SnackBar(
      content: Text(l.t(p.errorKey ?? 'buy.restoreDone')),
    ));
  }

  Future<void> _reset(BuildContext context) async {
    final app = AppScope.read(context);
    final l = L(app.lang);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.t('settings.reset')),
        content: Text(l.t('settings.reset.body')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.bad),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l.t('settings.reset.yes')),
          ),
        ],
      ),
    );
    if (ok == true) app.resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    const h = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);

    return Scaffold(
      appBar: AppBar(title: Text(l.t('settings.title'))),
      body: SafeArea(
        child: Narrow(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(l.t('settings.language'), style: h),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in L.languages)
                    ChoiceChip(
                      key: ValueKey('lang-$code'),
                      label: Text(L.names[code]!),
                      selected: app.lang == code,
                      onSelected: (_) => app.setLang(code),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(l.t('settings.round'), style: h),
              const SizedBox(height: 8),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final n in roundLengths) ButtonSegment<int>(value: n, label: Text('$n')),
                ],
                selected: {app.roundLength},
                onSelectionChanged: (s) => app.setRoundLength(s.first),
              ),
              const SizedBox(height: 24),
              Text(l.t('settings.flash'), style: h),
              const SizedBox(height: 4),
              Panel(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.t('settings.flashTime', {'n': '${app.flashSeconds}'})),
                    Slider(
                      key: const ValueKey('flash-slider'),
                      value: app.flashSeconds.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: '${app.flashSeconds}',
                      onChanged: (v) => app.setFlashSeconds(v.round()),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.t('settings.showAnswer')),
                      subtitle: Text(l.t('settings.showAnswer.sub')),
                      value: app.showAnswer,
                      onChanged: app.setShowAnswer,
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.t('settings.typing')),
                      subtitle: Text(l.t('settings.typing.sub')),
                      value: app.typing,
                      onChanged: app.setTyping,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(l.t('settings.full'), style: h),
              const SizedBox(height: 8),
              if (app.unlocked)
                Panel(
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: C.good),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l.t('settings.unlocked'))),
                    ],
                  ),
                )
              else
                FilledButton.icon(
                  icon: const Icon(Icons.lock_open_rounded),
                  label: Text(l.t('settings.unlock')),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const UnlockScreen()),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _restore(context),
                child: Text(l.t('settings.restore')),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                icon: const Icon(Icons.star_outline_rounded),
                label: Text(l.t('settings.reset')),
                onPressed: () => _reset(context),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined, color: C.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.t('settings.privacy'), style: const TextStyle(color: C.muted)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
