import 'package:flutter/material.dart';

bool isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// ParkZone design tokens matching the brand palette from oldfrontend.
class Pz {
  static const blue = Color(0xFF0A36D9);
  static const mapBlue = Color(0xFF1F3FE0);
  static const darkBlue = Color(0xFF0A2DB8);
  static const gold = Color(0xFFF7BC28);
  static const amber = Color(0xFFFFC107);
  static const coral = Color(0xFFFF5A5F);
  static const carRed = Color(0xFFFF5A4F);

  static const navy = Color(0xFF0F172A);
  static const deepNavy = Color(0xFF0B1033);
  static const gray = Color(0xFF64748B);
  static const line = Color(0xFFE2E8F0);
  static const bg = Color(0xFFF8FAFC);
  static const mapBg = Color(0xFFF5F5F8);
  static const err = Color(0xFFD93025);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);

  static const darkBg = Color(0xFF0B0F19);
  static const darkCard = Color(0xFF1E293B);
  static const darkLine = Color(0xFF334155);
  static const darkGray = Color(0xFF94A3B8);
  static const darkAccent = Color(0xFF60A5FA);
  static const darkLink = Color(0xFF6EA0FF);

  static Color bgOf(BuildContext c) => isDark(c) ? darkBg : bg;
  static Color mapBgOf(BuildContext c) => isDark(c) ? darkBg : mapBg;
  static Color cardOf(BuildContext c) => isDark(c) ? darkCard : Colors.white;
  static Color lineOf(BuildContext c) => isDark(c) ? darkLine : line;
  static Color textOf(BuildContext c) => isDark(c) ? Colors.white : navy;
  static Color deepTextOf(BuildContext c) =>
      isDark(c) ? Colors.white : deepNavy;
  static Color subOf(BuildContext c) => isDark(c) ? darkGray : gray;
  static Color accentOf(BuildContext c) => isDark(c) ? darkAccent : blue;
  static Color linkOf(BuildContext c) => isDark(c) ? darkLink : blue;

  static ThemeData buildTheme(bool dark) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      scaffoldBackgroundColor: dark ? darkBg : Colors.white,
    );
  }
}
