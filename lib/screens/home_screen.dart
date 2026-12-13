// Startscherm: kind bovenaan, Flitsuil, tafels kiezen, spelvorm starten,
// stickerboek en (gratis versie) de knop naar de volledige versie.

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'book_screen.dart';
import 'game_screen.dart';
import 'kids_screen.dart';
import 'settings_screen.dart';
import 'unlock_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Met meerdere kinderen begint de app bij "Wie oefent er?".
    final app = AppScope.read(context);
    if (app.unlocked && app.kids.length > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) pushScreen(context, const KidsScreen());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final k = app.kid;
    final name = k.name ?? l.t('kids.default');
    final got = k.stickers.length;

    final modes = [
      (GameMode.practice, Icons.spa_rounded, C.good, l.t('mode.practice'), l.t('mode.practice.sub')),
      (GameMode.choice, Icons.grid_view_rounded, const Color(0xFF7B4FD6), l.t('mode.choice'), l.t('mode.choice.sub')),
      (
        GameMode.flash,
        Icons.bolt_rounded,
        C.bad,
        l.t('mode.flash'),
        l.t(k.typing ? 'mode.flash.sub' : 'mode.flash.subLook', {'n': '${k.flashSeconds}'}),
      ),
    ];

    final wide = Fit.of(context).landscape;

    return SkyScaffold(
      split: true,
      body: TwoCols(
        // iPad liggend: kop over de hele breedte, tafels links, spelvormen rechts.
        rightTop: 90,
        top: [
          Row(
            children: [
              Expanded(
                child: Chunky(
                  key: const ValueKey('open-kids'),
                  onTap: () => pushScreen(context, const KidsScreen()),
                  radius: 40,
                  padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                  label: '$name, ${l.t('kids.switch')}',
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        AnimalHead(animal: k.animal, color: k.color, size: 60),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.t('app.title'), style: TextStyle(fontSize: 14, color: pal.muted)),
                              Text(
                                name,
                                key: const ValueKey('kid-name'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 1.1),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.swap_horiz_rounded, color: pal.muted),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconChunk(
                key: const ValueKey('open-settings'),
                icon: Icons.settings_rounded,
                label: l.t('settings.title'),
                onTap: () => pushScreen(context, const SettingsScreen()),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        left: [
          Row(
            children: [
              const Owl(size: 74),
              const SizedBox(width: 6),
              Flexible(child: Bubble(text: '${l.t('owl.hi', {'name': name})} ${l.t('owl.start')}')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(l.t('home.pick'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
              Chunky(
                onTap: app.selectAll,
                radius: 24,
                depth: 4,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text(l.t('home.all'), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 5,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 10,
            childAspectRatio: 0.86,
            children: [
              for (final t in allTables)
                _TableTile(
                  table: t,
                  selected: k.selected.contains(t),
                  locked: !app.isAvailable(t),
                  stars: app.starsFor(t),
                  label: '${l.t('table.label', {'n': '$t'})}, '
                      '${app.isAvailable(t) ? l.t('stars.label', {'n': '${app.starsFor(t)}'}) : l.t('table.locked')}',
                  onTap: () {
                    if (!app.toggleTable(t)) pushScreen(context, const UnlockScreen());
                  },
                ),
            ],
          ),
        ],
        right: [
          if (!wide) const SizedBox(height: 26),
          Text(l.t('home.how'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final m in modes)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Chunky(
                key: ValueKey('mode-${m.$1.name}'),
                onTap: () => pushScreen(context, GameScreen(mode: m.$1)),
                color: m.$3,
                edge: C.darker(m.$3),
                depth: 6,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                label: '${m.$4}. ${m.$5}',
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(m.$2, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.$4, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: Colors.white)),
                            Text(m.$5, style: const TextStyle(fontSize: 15, color: Colors.white)),
                          ],
                        ),
                      ),
                      const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                    ],
                  ),
                ),
              ),
            ),
          Chunky(
            key: const ValueKey('open-book'),
            onTap: () => pushScreen(context, const BookScreen()),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            label: '${l.t('sticker.book')}, ${l.t('sticker.count', {'n': '$got'})}',
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Sticker(table: got > 0 ? k.stickers.last : 1, earned: got > 0, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('sticker.book'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                        Text(l.t('sticker.count', {'n': '$got'}), style: TextStyle(color: pal.muted)),
                      ],
                    ),
                  ),
                  Icon(Icons.play_arrow_rounded, color: pal.ink, size: 28),
                ],
              ),
            ),
          ),
          if (!app.unlocked) ...[
            const SizedBox(height: 16),
            Chunky(
              key: const ValueKey('home-unlock'),
              onTap: () => pushScreen(context, const UnlockScreen()),
              color: C.sun,
              edge: C.banner,
              padding: const EdgeInsets.all(16),
              label: '${l.t('home.unlock.title')}. ${l.t('home.unlock.sub')}',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    const Icon(Icons.lock_open_rounded, color: C.ink, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.t('home.unlock.title'),
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: C.ink),
                          ),
                          Text(l.t('home.unlock.sub'), style: const TextStyle(color: C.ink)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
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
    required this.onTap,
  });

  final int table;
  final bool selected;
  final bool locked;
  final int stars;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final c = C.table(table);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = selected
        ? Colors.white
        : locked
            ? pal.muted
            : (dark ? Color.lerp(c, Colors.white, 0.5)! : c);
    return Chunky(
      key: ValueKey('table-$table'),
      onTap: onTap,
      color: selected ? c : pal.card,
      edge: selected ? C.darker(c) : (locked ? pal.edge : c),
      radius: 20,
      label: label,
      selected: selected,
      child: ExcludeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$table', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: fg, height: 1)),
            ),
            const SizedBox(height: 4),
            if (locked)
              Icon(Icons.lock_rounded, size: 16, color: pal.muted)
            else
              FittedBox(
                fit: BoxFit.scaleDown,
                child: StarRow(stars: stars, size: 14, empty: selected ? Colors.white70 : pal.line),
              ),
          ],
        ),
      ),
    );
  }
}
