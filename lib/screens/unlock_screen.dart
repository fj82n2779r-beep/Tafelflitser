// Volledige versie kopen. Eerst een ouder-controle (verplicht door Apple
// voor aankopen in apps voor kinderen), daarna de eenmalige aankoop.

import 'dart:math';

import 'package:flutter/material.dart';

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
    return Scaffold(
      appBar: AppBar(title: Text(l.t('unlock.title'))),
      body: SafeArea(
        child: Narrow(
          maxWidth: 520,
          child: app.unlocked
              ? _done(l)
              : passed
                  ? _shop(l, app)
                  : _gate(l, app.lang),
        ),
      ),
    );
  }

  Widget _gate(L l, String lang) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Icon(Icons.family_restroom_rounded, size: 56, color: C.blue),
                    const SizedBox(height: 10),
                    Text(
                      l.t('gate.title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(l.t('gate.body'), textAlign: TextAlign.center, style: const TextStyle(color: C.muted)),
                    const SizedBox(height: 6),
                    Text(
                      numberWords(number, lang),
                      key: const ValueKey('gate-words'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: C.blue),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      typed.isEmpty ? '–' : typed,
                      style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900),
                    ),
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
      ),
    );
  }

  Widget _shop(L l, AppState app) {
    final p = app.purchases;
    Widget body(bool busy, String? price, String? errorKey) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 64, color: C.sun),
            const SizedBox(height: 12),
            Text(
              l.t('home.unlock.title'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            Text(l.t('unlock.body'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in allTables.where((t) => !freeTables.contains(t)))
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: C.table(t),
                    child: Text(
                      '$t',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            FilledButton(
              key: const ValueKey('buy'),
              onPressed: busy || p == null ? null : p.buy,
              child: busy
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                    )
                  : Text(price == null ? l.t('settings.unlock') : l.t('unlock.buy', {'price': price})),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: busy || p == null ? null : p.restore,
              child: Text(l.t('settings.restore')),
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

  Widget _done(L l) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.celebration_rounded, size: 72, color: C.sun),
          const SizedBox(height: 14),
          Text(
            l.t('unlock.done'),
            key: const ValueKey('unlock-done'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.t('result.home')),
          ),
        ],
      ),
    );
  }
}
