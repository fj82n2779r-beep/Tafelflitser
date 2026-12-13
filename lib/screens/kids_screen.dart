// "Wie oefent er?": kinderen kiezen, toevoegen en aanpassen.

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'unlock_screen.dart';

class KidsScreen extends StatelessWidget {
  const KidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final full = app.kids.length >= maxKids;
    const levels = [Color(0x00000000), Color(0x66FFC23D), Color(0xAAFFC23D), Color(0xFFFFC23D)];

    final tiles = <Widget>[
      for (final k in app.kids)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Builder(builder: (context) {
            final ok = app.kidOk(k);
            final name = k.name ?? l.t('kids.default');
            final cur = identical(k, app.kid);
            return Chunky(
              key: ValueKey('kid-${k.id}'),
              onTap: () {
                if (app.selectKid(k.id)) {
                  Navigator.of(context).maybePop();
                } else {
                  pushScreen(context, const UnlockScreen());
                }
              },
              border: Border.all(color: cur ? C.blue : Colors.transparent, width: 3),
              padding: const EdgeInsets.all(8),
              label: name,
              selected: cur,
              child: Row(
                children: [
                  AnimalHead(animal: k.animal, color: k.color, size: 60),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        ExcludeSemantics(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: Row(
                              children: [
                                for (final t in allTables) ...[
                                  if (t > 1) const SizedBox(width: 3),
                                  Expanded(
                                    child: Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: app.starsFor(t, k) == 0 ? pal.line : levels[app.starsFor(t, k)],
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          k.last == null ? l.t('kids.never') : l.t('kids.last', {'d': shortDate(k.last!, app.lang)}),
                          style: TextStyle(fontSize: 14, color: pal.muted),
                        ),
                      ],
                    ),
                  ),
                  if (ok)
                    IconChunk(
                      key: ValueKey('edit-${k.id}'),
                      icon: Icons.edit_rounded,
                      label: '${l.t('kids.edit')}: $name',
                      onTap: () => pushScreen(context, KidEditScreen(kidId: k.id)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(Icons.lock_rounded, color: pal.muted),
                    ),
                ],
              ),
            );
          }),
        ),
      Chunky(
        key: const ValueKey('add-kid'),
        onTap: () {
          if (!app.unlocked) {
            pushScreen(context, const UnlockScreen());
          } else if (!full) {
            pushScreen(context, const KidEditScreen());
          }
        },
        enabled: !full,
        color: Colors.transparent,
        edge: Colors.transparent,
        border: Border.all(color: pal.card, width: 3),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(app.unlocked ? Icons.add_rounded : Icons.lock_rounded, color: pal.ink),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('kids.add'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  if (!app.unlocked)
                    Text(l.t('kids.addLocked'), style: TextStyle(color: pal.muted))
                  else if (full)
                    Text(l.t('kids.max'), style: TextStyle(color: pal.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    ];

    // iPad liggend: kinderen in twee kolommen.
    final wide = Fit.of(context).landscape;
    return SkyScaffold(
      split: true,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          TopBar(title: l.t('kids.who'), backLabel: l.t('result.home')),
          if (!wide)
            ...tiles
          else
            for (var i = 0; i < tiles.length; i += 2)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: tiles[i]),
                  const SizedBox(width: 14),
                  Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox.shrink()),
                ],
              ),
        ],
      ),
    );
  }
}

/// Kind toevoegen (kidId == null) of aanpassen.
class KidEditScreen extends StatefulWidget {
  const KidEditScreen({super.key, this.kidId});

  final String? kidId;

  @override
  State<KidEditScreen> createState() => _KidEditScreenState();
}

class _KidEditScreenState extends State<KidEditScreen> {
  final _name = TextEditingController();
  late int _color;
  late String _animal;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final app = AppScope.read(context);
    Kid? k;
    for (final x in app.kids) {
      if (x.id == widget.kidId) k = x;
    }
    if (k != null) {
      _name.text = k.name ?? '';
      _color = k.color;
      _animal = k.animal;
    } else {
      final i = app.kids.length;
      _color = kidColors[i % kidColors.length];
      _animal = animals[i % animals.length];
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final app = AppScope.read(context);
    final l = L(app.lang);
    final id = widget.kidId;
    final ok = id == null
        ? app.addKid(name: _name.text, color: _color, animal: _animal) != null
        : app.updateKid(id, name: _name.text, color: _color, animal: _animal);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.t('kids.needName'))));
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final app = AppScope.read(context);
    final l = L(app.lang);
    final id = widget.kidId;
    if (id == null) return;
    final name = _name.text.trim().isEmpty ? l.t('kids.default') : _name.text.trim();
    final yes = await confirm(
      context,
      title: l.t('kids.deleteQ', {'name': name}),
      body: l.t('kids.starsBody', {'name': name}),
      yes: l.t('kids.delete'),
      no: l.t('cancel'),
      danger: true,
    );
    if (!yes || !mounted) return;
    app.deleteKid(id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final pal = Pal.of(context);
    final editing = widget.kidId != null;

    return SkyScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          TopBar(title: editing ? l.t('kids.edit') : l.t('kids.new'), backLabel: l.t('result.home')),
          Center(child: AnimalHead(animal: _animal, color: _color, size: 104)),
          const SizedBox(height: 16),
          Text(l.t('kids.name'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('kid-name-field'),
            controller: _name,
            maxLength: maxNameLength,
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: l.t('kids.namePh'),
              counterText: '',
              filled: true,
              fillColor: pal.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: C.blue, width: 3),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(l.t('kids.animal'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (var i = 0; i < animals.length; i++)
                Semantics(
                  button: true,
                  selected: _animal == animals[i],
                  label: '${l.t('kids.animal')} ${i + 1}',
                  child: GestureDetector(
                    key: ValueKey('animal-${animals[i]}'),
                    onTap: () => setState(() => _animal = animals[i]),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _animal == animals[i] ? pal.ink : Colors.transparent, width: 4),
                      ),
                      child: LayoutBuilder(
                        builder: (_, c) => AnimalHead(animal: animals[i], color: _color, size: c.maxWidth),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text(l.t('kids.color'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < kidColors.length; i++)
                Semantics(
                  button: true,
                  selected: _color == kidColors[i],
                  label: '${l.t('kids.color')} ${i + 1}',
                  child: GestureDetector(
                    onTap: () => setState(() => _color = kidColors[i]),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(kidColors[i]),
                        shape: BoxShape.circle,
                        border: Border.all(color: _color == kidColors[i] ? pal.ink : Colors.white, width: 4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          BigButton(key: const ValueKey('save-kid'), label: l.t('kids.save'), onTap: _save),
          if (editing && app.kids.length > 1) ...[
            const SizedBox(height: 14),
            BigButton(
              key: const ValueKey('delete-kid'),
              label: l.t('kids.delete'),
              onTap: _delete,
              primary: false,
              textColor: C.bad,
            ),
          ],
        ],
      ),
    );
  }
}
