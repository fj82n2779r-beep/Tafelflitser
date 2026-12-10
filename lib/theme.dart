// Kleuren en stijl: vrolijk, rustig voor de ogen, grote knoppen.

import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFFFFF7E8); // warm crème
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1E2340); // donker nachtblauw
  static const muted = Color(0xFF5E6382);
  static const line = Color(0xFFEFE2C6);
  static const blue = Color(0xFF3355E0);
  static const sun = Color(0xFFFFC23D);
  static const good = Color(0xFF178A55);
  static const bad = Color(0xFFD9452F);

  /// Eigen kleur per tafel (1 t/m 10), donker genoeg voor witte cijfers.
  static const tables = [
    Color(0xFFD64545),
    Color(0xFFDD6B20),
    Color(0xFFA86B00),
    Color(0xFF2F855A),
    Color(0xFF2C7A7B),
    Color(0xFF2B6CB0),
    Color(0xFF3355E0),
    Color(0xFF6B46C1),
    Color(0xFFB83280),
    Color(0xFF975A16),
  ];

  static Color table(int t) => tables[(t - 1).clamp(0, tables.length - 1)];
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.blue, surface: C.bg)
        .copyWith(primary: C.blue, onPrimary: Colors.white),
    scaffoldBackgroundColor: C.bg,
  );
  final text = base.textTheme.apply(bodyColor: C.ink, displayColor: C.ink);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  return base.copyWith(
    textTheme: text,
    appBarTheme: const AppBarTheme(
      backgroundColor: C.bg,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(color: C.ink, fontSize: 20, fontWeight: FontWeight.w800),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.blue,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 56),
        shape: shape,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.ink,
        minimumSize: const Size(64, 56),
        shape: shape,
        side: const BorderSide(color: C.line, width: 2),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
