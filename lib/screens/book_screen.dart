// Stickerboek: per tafel een sticker zodra die tafel 3 sterren heeft.

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class BookScreen extends StatelessWidget {
  const BookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final k = app.kid;

    return SkyScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          TopBar(title: l.t('sticker.book'), backLabel: l.t('result.home')),
          Row(
            children: [
              const Owl(mood: OwlMood.happy, size: 70),
              const SizedBox(width: 6),
              Flexible(child: Bubble(text: l.t('sticker.how'))),
            ],
          ),
          const SizedBox(height: 18),
          Chunky(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                GridView.count(
                  crossAxisCount: 5,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    for (final t in allTables)
                      Semantics(
                        label: '${l.t('table.label', {'n': '$t'})}'
                            '${k.stickers.contains(t) ? '' : ', ${l.t('table.locked')}'}',
                        child: LayoutBuilder(
                          builder: (_, c) => Sticker(table: t, earned: k.stickers.contains(t), size: c.maxWidth),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(l.t('sticker.count', {'n': '${k.stickers.length}'}), style: TextStyle(color: pal.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
