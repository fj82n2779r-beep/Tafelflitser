// Startscherm: tafels kiezen en een spelvorm starten.

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'unlock_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _start(BuildContext context, GameMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GameScreen(mode: mode)),
    );
  }

  void _openUnlock(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const UnlockScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final flashSub = l.t(
      app.typing ? 'mode.flash.sub' : 'mode.flash.subLook',
      {'n': '${app.flashSeconds}'},
    );

    return Scaffold(
      body: SafeArea(
        child: Narrow(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: C.sun, shape: BoxShape.circle),
                    child: const Icon(Icons.bolt_rounded, color: C.ink, size: 30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.t('app.title'),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('open-settings'),
                    tooltip: l.t('settings.title'),
                    icon: const Icon(Icons.settings_rounded, size: 28),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.t('home.pick'),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: app.selectAll,
                    child: Text(l.t('home.all')),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.86,
                children: [
                  for (final t in allTables)
                    _TableTile(
                      table: t,
                      selected: app.selected.contains(t),
                      locked: !app.isAvailable(t),
                      stars: app.starsFor(t),
                      label: l.t('table.label', {'n': '$t'}),
                      lockedLabel: l.t('table.locked'),
                      starsLabel: l.t('stars.label', {'n': '${app.starsFor(t)}'}),
                      onTap: () {
                        if (!app.toggleTable(t)) _openUnlock(context);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 26),
              Text(
                l.t('home.how'),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _ModeCard(
                key: const ValueKey('mode-practice'),
                icon: Icons.spa_rounded,
                color: C.good,
                title: l.t('mode.practice'),
                subtitle: l.t('mode.practice.sub'),
                onTap: () => _start(context, GameMode.practice),
              ),
              _ModeCard(
                key: const ValueKey('mode-choice'),
                icon: Icons.grid_view_rounded,
                color: C.table(8),
                title: l.t('mode.choice'),
                subtitle: l.t('mode.choice.sub'),
                onTap: () => _start(context, GameMode.choice),
              ),
              _ModeCard(
                key: const ValueKey('mode-flash'),
                icon: Icons.bolt_rounded,
                color: C.bad,
                title: l.t('mode.flash'),
                subtitle: flashSub,
                onTap: () => _start(context, GameMode.flash),
              ),
              if (!app.unlocked) ...[
                const SizedBox(height: 18),
                Material(
                  color: C.sun.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    key: const ValueKey('home-unlock'),
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _openUnlock(context),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_open_rounded, size: 30, color: C.ink),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.t('home.unlock.title'),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 2),
                                Text(l.t('home.unlock.sub'), style: const TextStyle(color: C.muted)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: C.ink),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TableTile extends StatelessWidget {
  const _TableTile({
    required this.table,
    required this.selected,
    required this.locked,
    required this.stars,
    required this.label,
    required this.lockedLabel,
    required this.starsLabel,
    required this.onTap,
  });

  final int table;
  final bool selected;
  final bool locked;
  final int stars;
  final String label;
  final String lockedLabel;
  final String starsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = C.table(table);
    final bg = selected ? color : C.card;
    final fg = selected ? Colors.white : (locked ? C.muted : color);
    return Semantics(
      button: true,
      selected: selected,
      label: locked ? '$label, $lockedLabel' : '$label, $starsLabel',
      excludeSemantics: true,
      child: Material(
        key: ValueKey('table-$table'),
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: locked ? C.line : color,
                width: selected ? 3 : 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$table',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: fg),
                  ),
                ),
                const SizedBox(height: 2),
                if (locked)
                  const Icon(Icons.lock_rounded, size: 16, color: C.muted)
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: StarRow(
                      stars: stars,
                      size: 14,
                      empty: selected ? Colors.white70 : C.line,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: C.card,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: C.line, width: 1.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
                  child: Icon(icon, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(color: C.muted)),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow_rounded, color: C.ink, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
