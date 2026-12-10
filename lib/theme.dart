// Kleuren en stijl (stijl B): hemelsblauw met wolkjes, witte kaarten met dikke
// onderrand, vrolijke kleuren per tafel. Lettertype Fredoka (in de build opgehaald).

import 'package:flutter/material.dart';

class C {
  static const blue = Color(0xFF3355E0);
  static const sun = Color(0xFFFFC23D);
  static const good = Color(0xFF1E9E63);
  static const okGreen = Color(0xFF158752);
  static const bad = Color(0xFFE5533D);
  static const ink = Color(0xFF1E2340);
  static const owl = Color(0xFF6C5CE7);
  static const banner = Color(0xFFC8901A);

  /// Eigen kleur per tafel (1 t/m 10).
  static const tables = [
    Color(0xFFE04848), Color(0xFFF07A1A), Color(0xFFC99700), Color(0xFF2FA35E), Color(0xFF11999E),
    Color(0xFF2B7CD9), Color(0xFF3355E0), Color(0xFF7B4FD6), Color(0xFFD83F96), Color(0xFFA8642A),
  ];

  /// Cijfertoetsen 1-9 en 0: diepe kleuren, witte cijfers goed leesbaar (contrast ≥ 4,3).
  /// Geen groen: groen is alleen de OK-knop.
  static const keys = [
    Color(0xFFD63B3B), Color(0xFFB85300), Color(0xFFA06A00), Color(0xFF8A5A2E), Color(0xFF0B7F8A),
    Color(0xFF1F6CD6), Color(0xFF4B49D8), Color(0xFF8A3FC9), Color(0xFFC22F7D), Color(0xFF3D4766),
  ];

  static Color table(int t) => tables[t < 1 ? 0 : (t > tables.length ? tables.length - 1 : t - 1)];
  static Color key(int d) => keys[d <= 0 || d > 9 ? 9 : d - 1];
  static Color darker(Color c, [double t = 0.42]) => Color.lerp(c, Colors.black, t)!;
}

/// Kleuren die meeveranderen met licht/donker.
class Pal {
  const Pal({
    required this.sky,
    required this.sky2,
    required this.card,
    required this.ink,
    required this.muted,
    required this.line,
    required this.edge,
  });

  final Color sky, sky2, card, ink, muted, line, edge;

  static const light = Pal(
    sky: Color(0xFF9ED9FF),
    sky2: Color(0xFFC9EBFF),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1E2340),
    muted: Color(0xFF4E5A7A),
    line: Color(0xFFDDEBF5),
    edge: Color(0x261E2340),
  );

  static const dark = Pal(
    sky: Color(0xFF17204A),
    sky2: Color(0xFF222D63),
    card: Color(0xFF24305F),
    ink: Color(0xFFF4F1EA),
    muted: Color(0xFFB4BCDD),
    line: Color(0xFF34417A),
    edge: Color(0x59000000),
  );

  static Pal of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}

const String fontFamily = 'Fredoka';

ThemeData buildTheme(Brightness brightness) {
  final pal = brightness == Brightness.dark ? Pal.dark : Pal.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily,
    colorScheme: ColorScheme.fromSeed(seedColor: C.blue, brightness: brightness, surface: pal.card)
        .copyWith(primary: C.blue, onPrimary: Colors.white),
    scaffoldBackgroundColor: pal.sky,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: pal.ink, displayColor: pal.ink, fontFamily: fontFamily),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: pal.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(color: pal.ink, fontSize: 20, fontWeight: FontWeight.w700, fontFamily: fontFamily),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
