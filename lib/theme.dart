import 'package:material_ui/material_ui.dart';

/// Einzige Akzentfarbe der App.
const accentColor = Color(0xFFFF2B6D);

/// Gemeinsamer Hintergrund aller Seiten ausser dem Scanner.
const appBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E1A47), Color(0xFF6A2673), Color(0xFF3F3B8B)],
  ),
);

const _buttonText = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: accentColor,
    brightness: Brightness.dark,
    primary: accentColor,
    onPrimary: Colors.white,
  ),
  scaffoldBackgroundColor: const Color(0xFF2E1A47),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: accentColor,
      foregroundColor: Colors.white,
      minimumSize: const Size(264, 64),
      shape: const StadiumBorder(),
      elevation: 4,
      shadowColor: const Color(0xFF1A0D2B),
      textStyle: _buttonText,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      minimumSize: const Size(264, 64),
      side: const BorderSide(color: Colors.white70, width: 2),
      shape: const StadiumBorder(),
      textStyle: _buttonText,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Colors.white,
      minimumSize: const Size(48, 48),
      textStyle: const TextStyle(fontSize: 16),
    ),
  ),
);
