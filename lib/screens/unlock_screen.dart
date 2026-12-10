// Volledige versie kopen. Eerst een ouder-controle (Apple eist die voor
// aankopen in apps voor kinderen), daarna de eenmalige aankoop.

import 'dart:math';

import 'package:flutter/material.dart';

import '../art.dart';
import '../l10n.dart';
import '../logic.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key, this.rng});

  /// Vaste toevalsgenerator voor tests.
  final Random? rng;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  late final Random rng = widget.rng ?? Random.secure();
  late int number = gateNumber(rng);
  String typed = '';
  bool passed = false;

  void _check() {
    if (typed.isEmpty) return;
    if (int.tryParse(typed) == number) {
      setState(() => passed = true);
      return;
    }
    final l = L.read(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.t('gate.wrong'))));
    setState(() {
      number = gateNumber(rng);
      typed = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = L(app.lang);
    final Widget body;
    if (app.unlocked) {
      body = _done(l);
    } else if (passed) {
      body = _shop(l, app);
    } else {
      body = _gate(l, app.lang);
    }
    return SkyScaffold(
      maxWidth: 520,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          children: [
            TopBar(title: l.t('unlock.title'), backLabel: l.t('result.home')),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _gate(L l, String lang) {
    final pal = Pal.of(context);
    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    l.t('gate.title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(l.t('gate.body'), textAlign: TextAlign.center, style: TextStyle(color: pal.muted)),
                  const SizedBox(height: 6),
                  Text(
                    numberWords(number, lang),
                    key: const ValueKey('gate-words'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: C.blue),
                  ),
                  const SizedBox(height: 10),
                  Text(typed.isEmpty ? '–' : typed, style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
        NumPad(
          onDigit: (d) {
            if (typed.length < 2) setState(() => typed += '$d');
          },
          onDelete: () {
            if (typed.isNotEmpty) setState(() => typed = typed.substring(0, typed.length - 1));
          },
          onOk: _check,
          okLabel: l.t('key.ok'),
          deleteLabel: l.t('key.delete'),
        ),
      ],
    );
  }

  Widget _shop(L l, AppState app) {
    final p = app.purchases;
    Widget body(bool busy, String? price, String? errorKey) => ListView(
          children: [
            const Center(child: Owl(mood: OwlMood.happy, size: 96)),
            const SizedBox(height: 8),
            Text(
              l.t('home.unlock.title'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(l.t('unlock.body'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in allTables.where((t) => !freeTables.contains(t))) Sticker(table: t, earned: true, size: 52),
              ],
            ),
            const SizedBox(height: 26),
            BigButton(
              key: const ValueKey('buy'),
              label: busy
                  ? '…'
                  : (price == null ? l.t('settings.unlock') : l.t('unlock.buy', {'price': price})),
              onTap: busy || p == null ? null : p.buy,
            ),
            const SizedBox(height: 14),
            BigButton(
              label: l.t('settings.restore'),
              primary: false,
              onTap: busy || p == null ? null : p.restore,
            ),
            if (errorKey != null || p == null) ...[
              const SizedBox(height: 14),
              Text(
                l.t(errorKey ?? 'buy.unavailable'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: C.bad, fontWeight: FontWeight.w700),
              ),
            ],
          ],
        );

    if (p == null) return body(false, null, null);
    return ListenableBuilder(
      listenable: p,
      builder: (_, __) => body(p.busy, p.product?.price, p.errorKey),
    );
  }

  Widget _done(L l) => Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Motion(kind: MotionKind.hop, child: Owl(mood: OwlMood.cheer, size: 120)),
              const SizedBox(height: 14),
              Text(
                l.t('unlock.done'),
                key: const ValueKey('unlock-done'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              BigButton(label: l.t('result.home'), onTap: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      );
}
