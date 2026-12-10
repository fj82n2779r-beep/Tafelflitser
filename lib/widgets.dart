// Gedeelde onderdelen: cijfertoetsen, sterren, kaart, smalle kolom.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Trilling/tik-gevoel; fouten (bijv. in tests) worden genegeerd.
void buzz(Future<void> f) => unawaited(f.catchError((Object _) {}));

/// Houdt de inhoud smal en gecentreerd op een iPad.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child, this.maxWidth = 560});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 16, this.empty = C.line});

  final int stars;
  final double size;
  final Color empty;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < stars ? C.sun : empty,
            ),
        ],
      );
}

/// Witte kaart met ronde hoeken.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: C.line, width: 1.5),
        ),
        child: child,
      );
}

/// Cijfertoetsen 0-9 met wissen en OK.
class NumPad extends StatelessWidget {
  const NumPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.onOk,
    required this.okLabel,
    required this.deleteLabel,
    this.digitsEnabled = true,
    this.okColor = C.blue,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onOk;
  final String okLabel;
  final String deleteLabel;
  final bool digitsEnabled;
  final Color okColor;

  @override
  Widget build(BuildContext context) {
    final h = (MediaQuery.sizeOf(context).height * 0.075).clamp(46.0, 76.0);
    Widget digit(int d) => _Key(
          key: ValueKey('key-$d'),
          height: h,
          onTap: digitsEnabled ? () => onDigit(d) : null,
          child: Text('$d'),
        );
    Widget row(List<Widget> keys) => Row(
          children: [for (final k in keys) Expanded(child: k)],
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row([digit(1), digit(2), digit(3)]),
        row([digit(4), digit(5), digit(6)]),
        row([digit(7), digit(8), digit(9)]),
        row([
          _Key(
            key: const ValueKey('key-del'),
            height: h,
            onTap: digitsEnabled ? onDelete : null,
            semantics: deleteLabel,
            child: const Icon(Icons.backspace_outlined, size: 28),
          ),
          digit(0),
          _Key(
            key: const ValueKey('key-ok'),
            height: h,
            onTap: onOk,
            color: okColor,
            textColor: Colors.white,
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(okLabel)),
          ),
        ]),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.height,
    required this.onTap,
    required this.child,
    this.color = C.card,
    this.textColor = C.ink,
    this.semantics,
  });

  final double height;
  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final Color textColor;
  final String? semantics;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Semantics(
        button: true,
        label: semantics,
        child: Material(
          color: enabled ? color : color.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap == null
                ? null
                : () {
                    buzz(HapticFeedback.selectionClick());
                    onTap!();
                  },
            child: Container(
              height: height,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: C.line, width: 1.5),
              ),
              child: DefaultTextStyle(
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: textColor),
                child: IconTheme(data: IconThemeData(color: textColor), child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
