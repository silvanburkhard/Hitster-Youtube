import 'dart:math';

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

/// Seitlicher Abstand, der Inhalte in breiten Fenstern auf [maxWidth] begrenzt.
/// Als Innenabstand statt fester Breite scrollt das Mausrad auch am Rand.
double sideInset(BuildContext context, double maxWidth, {double min = 24}) =>
    max(min, (MediaQuery.sizeOf(context).width - maxWidth) / 2);

/// Tippfläche, über der die Maus im Browser zur Hand wird.
class ClickArea extends StatelessWidget {
  const ClickArea({super.key, required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    ),
  );
}

/// Suchfeld in Weiss auf dunklem Grund.
class WhiteSearchField extends StatelessWidget {
  const WhiteSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    style: const TextStyle(color: Colors.white, fontSize: 16),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70),
      prefixIcon: const Icon(Icons.search, color: Colors.white),
      filled: true,
      fillColor: Colors.white12,
      contentPadding: EdgeInsets.zero,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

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
