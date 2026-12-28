import 'package:material_ui/material_ui.dart';

/// Colours of Kuba raffia cloth: camwood dye, bare raffia, plum black, palm and indigo.
abstract final class Tones {
  static const camwood = Color(0xFF7E1B2E);
  static const camwoodDeep = Color(0xFF5C0F20);
  static const raffia = Color(0xFFF2B632);
  static const ink = Color(0xFF2B1020);
  static const palm = Color(0xFF0F5F48);
  static const indigo = Color(0xFF2C2B63);
  static const pale = Color(0xFFFBE9E3);
  static const ground = Color(0xFFF8F1F4);
  static const quiet = Color(0xFF6E5260);
  static const line = Color(0xFFE2D2DA);
}

const display = 'Ojuju';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Tones.camwood).copyWith(
    primary: Tones.camwood,
    onPrimary: Colors.white,
    primaryContainer: Tones.raffia,
    onPrimaryContainer: Tones.ink,
    secondary: Tones.palm,
    onSecondary: Colors.white,
    secondaryContainer: Tones.raffia,
    onSecondaryContainer: Tones.ink,
    surface: Tones.ground,
    onSurface: Tones.ink,
    onSurfaceVariant: Tones.quiet,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: Colors.white,
    surfaceContainerHighest: const Color(0xFFF0E4EA),
    outline: const Color(0xFF8D7480),
    outlineVariant: Tones.line,
    surfaceTint: Colors.transparent,
  );
  final base = ThemeData(colorScheme: scheme, fontFamily: 'HankenGrotesk');
  TextStyle head(double size, [double height = 1.05]) => TextStyle(
    fontFamily: display,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: height,
    letterSpacing: -0.4,
    color: Tones.ink,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
  const label = TextStyle(fontFamily: 'HankenGrotesk', fontSize: 16, fontWeight: FontWeight.w700);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      // Material's wide tracking is meant for Roboto.
      titleMedium: base.textTheme.titleMedium?.copyWith(letterSpacing: 0),
      titleSmall: base.textTheme.titleSmall?.copyWith(letterSpacing: 0),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(letterSpacing: 0),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(letterSpacing: 0),
      bodySmall: base.textTheme.bodySmall?.copyWith(letterSpacing: 0),
      labelLarge: base.textTheme.labelLarge?.copyWith(letterSpacing: 0),
      labelMedium: base.textTheme.labelMedium?.copyWith(letterSpacing: 0),

      displaySmall: head(38, 1),
      headlineMedium: head(30),
      headlineSmall: head(24),
      titleLarge: head(21).copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Tones.ground,
      foregroundColor: Tones.ink,
      scrolledUnderElevation: 0,
      titleTextStyle: head(24),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: shape, textStyle: label),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: shape,
        textStyle: label.copyWith(fontSize: 15),
        side: const BorderSide(color: Tones.camwood),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(minimumSize: const Size(48, 48), shape: shape),
    ),
    chipTheme: ChipThemeData(
      shape: shape,
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: Tones.ink,
      side: const BorderSide(color: Tones.line),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFF8D7480)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFF8D7480)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Tones.raffia,
      indicatorShape: shape,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Tones.raffia,
      indicatorShape: shape,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Tones.camwood,
      foregroundColor: Colors.white,
      shape: shape,
    ),
    snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating, backgroundColor: Tones.ink, shape: shape),
  );
}
