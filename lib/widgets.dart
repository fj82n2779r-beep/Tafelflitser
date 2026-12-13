// Gedeelde onderdelen (stijl B): dikke knoppen, kaarten, tekstballon,
// sterren, wolkjes-achtergrond en de cijfertoetsen (variant B).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

/// Trilling/tik-gevoel; fouten (bijv. in tests) worden genegeerd.
void buzz(Future<void> f) => unawaited(f.catchError((Object _) {}));

/// Opent een scherm.
Future<void> pushScreen(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Vraag om bevestiging (bijv. stoppen of wissen). Geeft true bij "ja".
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String body = '',
  required String yes,
  required String no,
  bool danger = false,
}) async {
  final pal = Pal.of(context);
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: pal.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: pal.ink)),
      content: body.isEmpty ? null : Text(body, style: TextStyle(color: pal.muted)),
      actions: [
        TextButton(
          key: const ValueKey('dialog-no'),
          onPressed: () => Navigator.pop(c, false),
          child: Text(no),
        ),
        FilledButton(
          key: const ValueKey('dialog-yes'),
          style: FilledButton.styleFrom(backgroundColor: danger ? C.bad : C.blue, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(c, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return r == true;
}

/// Korte datum ("10 dec" / "Dec 10") zonder extra taalbestanden.
String shortDate(String ymd, String lang) {
  const months = {
    'nl': ['jan', 'feb', 'mrt', 'apr', 'mei', 'jun', 'jul', 'aug', 'sep', 'okt', 'nov', 'dec'],
    'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'de': ['Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', 'Juli', 'Aug.', 'Sept.', 'Okt.', 'Nov.', 'Dez.'],
    'fr': ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'],
    'es': ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sept', 'oct', 'nov', 'dic'],
  };
  final parts = ymd.split('-');
  if (parts.length != 3) return ymd;
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (m == null || d == null || m < 1 || m > 12) return ymd;
  final mon = (months[lang] ?? months['en']!)[m - 1];
  return lang == 'en' ? '$mon $d' : '$d $mon';
}

/// Houdt de inhoud smal en gecentreerd op een iPad.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child, this.maxWidth = 560});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

/// Indeling per venstergrootte (zelfde regels als de webapp):
/// - iPhone en smalle vensters (bijv. Split View): gewone indeling;
/// - iPad staand: zelfde indeling, alles groter ([zoom] > 1);
/// - iPad liggend ([landscape]): twee kolommen op schermen die dat kunnen.
@immutable
class Fit {
  const Fit({required this.zoom, required this.landscape});

  final double zoom;
  final bool landscape;

  static const normal = Fit(zoom: 1, landscape: false);

  static Fit forSize(Size s) {
    final w = s.width, h = s.height;
    if (w <= 0 || h <= 0) return normal;
    final wide = w >= 900 && w / h >= 1.2;
    double c(double v, double lo, double hi) => v.clamp(lo, hi).toDouble();
    final z = wide
        ? c(math.min(w / 1180, h / 820), 1, 1.3)
        : w >= 700
            ? c(math.min(w / 600, h / 900), 1, 1.6)
            : 1.0;
    return Fit(zoom: z, landscape: wide);
  }

  /// Werkt zowel buiten als binnen de vergroting: verhoudingen blijven gelijk.
  static Fit of(BuildContext context) => forSize(MediaQuery.sizeOf(context));
}

/// Vergroot de hele inhoud gelijkmatig (zoals CSS zoom), inclusief aantikken.
class _Zoom extends StatelessWidget {
  const _Zoom({required this.zoom, required this.child});

  final double zoom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (zoom == 1) return child;
    return LayoutBuilder(builder: (context, c) {
      if (!c.hasBoundedWidth || !c.hasBoundedHeight) return child;
      final mq = MediaQuery.of(context);
      final w = c.maxWidth / zoom, h = c.maxHeight / zoom;
      return SizedBox(
        width: c.maxWidth,
        height: c.maxHeight,
        child: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: w,
            height: h,
            child: MediaQuery(
              data: mq.copyWith(
                size: Size(w, h),
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
                viewInsets: mq.viewInsets / zoom,
              ),
              child: child,
            ),
          ),
        ),
      );
    });
  }
}

/// Inhoud van een scherm: onder elkaar (iPhone, iPad staand) of, op iPad
/// liggend, [left] en [right] naast elkaar onder [top].
class TwoCols extends StatelessWidget {
  const TwoCols({
    super.key,
    this.top = const [],
    required this.left,
    required this.right,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 28),
    this.rightTop = 0,
    this.centered = false,
  });

  final List<Widget> top;
  final List<Widget> left;
  final List<Widget> right;
  final EdgeInsets padding;
  final double rightTop;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    if (!Fit.of(context).landscape) {
      return ListView(padding: padding, children: [...top, ...left, ...right]);
    }
    final cols = Row(
      crossAxisAlignment: centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
        const SizedBox(width: 44),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: rightTop),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right),
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0.0, c.maxHeight - padding.vertical)),
          child: Column(
            mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [...top, cols],
          ),
        ),
      ),
    );
  }
}

/// Scherm met hemelsblauwe achtergrond en wolkjes bovenaan.
/// [split]: dit scherm heeft een indeling in twee kolommen voor iPad liggend
/// (dan mag de inhoud breed worden); anders blijft het een smalle kolom.
class SkyScaffold extends StatelessWidget {
  const SkyScaffold({super.key, required this.body, this.maxWidth = 560, this.split = false});

  final Widget body;
  final double maxWidth;
  final bool split;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Scaffold(
      backgroundColor: pal.sky,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 230,
            child: IgnorePointer(child: CustomPaint(painter: _Clouds(pal.sky2))),
          ),
          SafeArea(
            child: Builder(builder: (context) {
              final fit = Fit.of(context);
              final width = fit.landscape ? (split ? 1180.0 : 620.0) : maxWidth;
              return _Zoom(zoom: fit.zoom, child: Narrow(maxWidth: width, child: body));
            }),
          ),
        ],
      ),
    );
  }
}

class _Clouds extends CustomPainter {
  _Clouds(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    void cloud(double x, double y, double s, [double alpha = 1]) {
      p.color = color.withValues(alpha: alpha);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 92 * s, height: 36 * s), p);
      canvas.drawOval(Rect.fromCenter(center: Offset(x + 28 * s, y - 10 * s), width: 60 * s, height: 40 * s), p);
      canvas.drawOval(Rect.fromCenter(center: Offset(x - 20 * s, y - 6 * s), width: 44 * s, height: 32 * s), p);
    }

    final k = size.width / 400;
    cloud(60 * k, 40, k);
    cloud(310 * k, 90, k);
    cloud(210 * k, 170, k, 0.7);
  }

  @override
  bool shouldRepaint(_Clouds old) => old.color != color;
}

/// Dikke "plakkerige" knop of kaart met onderrand; zakt iets in bij aantikken.
class Chunky extends StatefulWidget {
  const Chunky({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.edge,
    this.radius = 24,
    this.padding = EdgeInsets.zero,
    this.border,
    this.label,
    this.selected,
    this.enabled = true,
    this.depth = 5,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Color? edge;
  final double radius;
  final EdgeInsetsGeometry padding;
  final BoxBorder? border;
  final String? label;
  final bool? selected;
  final bool enabled;
  final double depth;

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final tappable = widget.onTap != null && widget.enabled;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color ?? pal.card,
        borderRadius: BorderRadius.circular(widget.radius),
        border: widget.border,
        boxShadow: [
          BoxShadow(color: widget.edge ?? pal.edge, offset: Offset(0, _down ? widget.depth - 3 : widget.depth)),
        ],
      ),
      child: widget.child,
    );
    final shown = widget.enabled ? box : Opacity(opacity: 0.45, child: box);
    if (widget.onTap == null) return shown;
    return Semantics(
      button: true,
      enabled: tappable,
      selected: widget.selected,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: tappable ? (_) => _set(true) : null,
        onTapUp: tappable ? (_) => _set(false) : null,
        onTapCancel: tappable ? () => _set(false) : null,
        onTap: tappable
            ? () {
                buzz(HapticFeedback.selectionClick());
                widget.onTap!();
              }
            : null,
        child: shown,
      ),
    );
  }
}

/// Grote knop met tekst (blauw = hoofdknop, wit = tweede keus).
class BigButton extends StatelessWidget {
  const BigButton({super.key, required this.label, required this.onTap, this.primary = true, this.icon, this.textColor});

  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final IconData? icon;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final fg = textColor ?? (primary ? Colors.white : pal.ink);
    return Chunky(
      onTap: onTap ?? () {},
      enabled: onTap != null,
      color: primary ? C.blue : pal.card,
      edge: primary ? C.darker(C.blue) : pal.edge,
      radius: 20,
      child: SizedBox(
        height: 58,
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, color: fg), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ronde knop met alleen een pictogram (terug, sluiten, instellingen).
class IconChunk extends StatelessWidget {
  const IconChunk({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Chunky(
        onTap: onTap,
        label: label,
        radius: 16,
        depth: 4,
        child: SizedBox(width: 48, height: 48, child: Icon(icon, size: 26, color: Pal.of(context).ink)),
      );
}

/// Bovenbalk met terugknop en titel.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title, required this.backLabel, this.onBack});

  final String title;
  final String backLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            IconChunk(
              icon: Icons.arrow_back_ios_new_rounded,
              label: backLabel,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      );
}

/// Tekstballon (met puntje naar links, naar de uil).
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.text, this.color, this.fontSize = 18});

  final String text;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size(9, 18), painter: _Tail(pal.card)),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: pal.edge, offset: const Offset(0, 4))],
            ),
            child: Text(
              text,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: color ?? pal.ink),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tail extends CustomPainter {
  _Tail(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Tail old) => old.color != color;
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 16, this.empty});

  final int stars;
  final double size;
  final Color? empty;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
              Icons.star_rounded,
              size: size,
              color: i < stars ? C.sun : (empty ?? Pal.of(context).line),
            ),
        ],
      );
}

/// Cijfertoetsen variant B: 1 2 3 | wissen (hoog); 4 5 6; 7 8 9 | OK (hoog, groen); 0 breed.
class NumPad extends StatelessWidget {
  const NumPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.onOk,
    required this.okLabel,
    required this.deleteLabel,
    this.digitsEnabled = true,
    this.big = false,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onDelete;
  final VoidCallback onOk;
  final String okLabel;
  final String deleteLabel;
  final bool digitsEnabled;

  /// Grote toetsen (iPad liggend: de toetsen hebben een eigen helft).
  final bool big;

  @override
  Widget build(BuildContext context) {
    final pal = Pal.of(context);
    final screenH = MediaQuery.sizeOf(context).height;
    final h = big ? (screenH * 0.15).clamp(64.0, 118.0).toDouble() : (screenH * 0.074).clamp(50.0, 72.0).toDouble();
    final g = big ? 14.0 : 10.0;
    final digitSize = big ? 40.0 : 30.0;

    Widget digit(int d) => Chunky(
          key: ValueKey('key-$d'),
          onTap: () => onDigit(d),
          enabled: digitsEnabled,
          color: C.key(d),
          edge: C.darker(C.key(d)),
          radius: big ? 24 : 20,
          label: '$d',
          child: SizedBox(
            height: h,
            child: Center(
              child: ExcludeSemantics(
                child: Text('$d', style: TextStyle(fontSize: digitSize, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        );

    Widget row(List<int> ds) => Padding(
          padding: EdgeInsets.only(bottom: g),
          child: Row(
            children: [
              for (var i = 0; i < ds.length; i++) ...[
                if (i > 0) SizedBox(width: g),
                Expanded(child: digit(ds[i])),
              ],
            ],
          ),
        );

    final tall = 2 * h + g;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              row([1, 2, 3]),
              row([4, 5, 6]),
              row([7, 8, 9]),
              digit(0),
            ],
          ),
        ),
        SizedBox(width: g),
        Expanded(
          child: Column(
            children: [
              Chunky(
                key: const ValueKey('key-del'),
                onTap: onDelete,
                enabled: digitsEnabled,
                radius: 20,
                label: deleteLabel,
                child: SizedBox(
                  height: tall,
                  child: Center(child: Icon(Icons.backspace_outlined, size: 30, color: pal.ink)),
                ),
              ),
              SizedBox(height: g),
              Chunky(
                key: const ValueKey('key-ok'),
                onTap: onOk,
                color: C.okGreen,
                edge: C.darker(C.okGreen),
                radius: 20,
                border: Border.all(color: Colors.white, width: 3),
                label: okLabel,
                child: SizedBox(
                  height: tall - 6,
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExcludeSemantics(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_rounded, size: 34, color: Colors.white),
                            Text(
                              okLabel,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vrolijke confetti over het scherm (één keer, ±3 seconden).
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
    ..forward();
  final _pieces = List.generate(46, (i) => _Piece(i));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_pieces, _c.value)),
      ),
    );
  }
}

class _Piece {
  _Piece(int i)
      : x = ((i * 37) % 100) / 100,
        delay = ((i * 13) % 20) / 100,
        speed = 0.75 + ((i * 7) % 10) / 20,
        spin = ((i * 5) % 7) - 3.0,
        color = const [
          Color(0xFFFF6B6B), Color(0xFFFFC23D), Color(0xFF3CC07A),
          Color(0xFF3E8BF0), Color(0xFFB064E8), Color(0xFFF065A8),
        ][i % 6];

  final double x, delay, speed, spin;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    for (final piece in pieces) {
      final local = ((t - piece.delay) / (1 - piece.delay)).clamp(0.0, 1.0).toDouble();
      if (local <= 0 || local >= 1) continue;
      final y = -20 + local * piece.speed * (size.height + 40);
      final x = piece.x * size.width;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * piece.spin * 6.28);
      p.color = piece.color;
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -8, 10, 16), const Radius.circular(3)), p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

enum MotionKind { none, hop, shake }

/// Korte beweging bij het verschijnen: springen (goed) of schudden (fout).
class Motion extends StatefulWidget {
  const Motion({super.key, required this.kind, required this.child});

  final MotionKind kind;
  final Widget child;

  @override
  State<Motion> createState() => _MotionState();
}

class _MotionState extends State<Motion> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));

  @override
  void initState() {
    super.initState();
    if (widget.kind != MotionKind.none) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.kind == MotionKind.none || MediaQuery.of(context).disableAnimations) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final t = _c.value;
        final fade = 1 - t;
        if (widget.kind == MotionKind.hop) {
          final y = -14 * math.sin(t * math.pi) * fade;
          return Transform.translate(offset: Offset(0, y), child: child);
        }
        final x = 8 * math.sin(t * math.pi * 4) * fade;
        return Transform.translate(offset: Offset(x, 0), child: child);
      },
    );
  }
}
