import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';

ThemeMode themeMode = getThemeMode(themeModeSetting);
Brightness brightness = getBrightnessFromThemeMode(themeMode);

Brightness getBrightnessFromThemeMode(ThemeMode mode) => switch (mode) {
  ThemeMode.light => Brightness.light,
  ThemeMode.dark => Brightness.dark,
  ThemeMode.system =>
    SchedulerBinding.instance.platformDispatcher.platformBrightness,
};

ThemeMode getThemeMode(int themeModeIndex) {
  const themeModes = ThemeMode.values;
  if (themeModeIndex >= 0 && themeModeIndex < themeModes.length) {
    return themeModes[themeModeIndex];
  }
  return ThemeMode.system;
}

ThemeData getAppTheme(ColorScheme colorScheme) {
  final themeKey = primaryColorSetting.toARGB32();

  // 1. Dark Mode Neon (0xFFD946EF)
  if (themeKey == 0xFFD946EF) {
    const bg = Color(0xFF0B0614);
    const card = Color(0xFF170D28);
    const primary = Color(0xFFE040FB);
    const border = Color(0xFF9C27B0);
    final scheme = ColorScheme.dark(
      primary: primary,
      onPrimary: Colors.black,
      secondary: const Color(0xFF00E5FF),
      surface: bg,
      onSurface: Colors.white,
      surfaceContainerLow: card,
      surfaceContainer: const Color(0xFF21123A),
      surfaceContainerHigh: const Color(0xFF2D194E),
      outline: border,
      outlineVariant: const Color(0xFF4A148C),
    );
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: scheme,
      cardColor: card,
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: primary,
        elevation: 0,
      ),
    );
  }

  // 2. Neumorphism (0xFF94A3B8)
  if (themeKey == 0xFF94A3B8) {
    const bg = Color(0xFFE4E9F2);
    const card = Color(0xFFEDF1F7);
    const primary = Color(0xFF5C6BC0);
    const textDark = Color(0xFF2D3748);
    final scheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: const Color(0xFF7986CB),
      surface: bg,
      onSurface: textDark,
      surfaceContainerLow: card,
      surfaceContainer: const Color(0xFFE9EEF5),
      surfaceContainerHigh: const Color(0xFFDCE3EE),
      outline: const Color(0xFFC5CEDC),
      outlineVariant: const Color(0xFFD6DDE8),
    );
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: scheme,
      cardColor: card,
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: const Color(0xFFB8C4D4),
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFFFFFF), width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textDark,
        elevation: 0,
      ),
    );
  }

  // 3. Bento Grid (0xFFFBBF24)
  if (themeKey == 0xFFFBBF24) {
    const bg = Color(0xFF0F172A);
    const card = Color(0xFF1E293B);
    const primary = Color(0xFFFBBF24);
    final scheme = ColorScheme.dark(
      primary: primary,
      onPrimary: const Color(0xFF0F172A),
      secondary: const Color(0xFF34D399),
      surface: bg,
      onSurface: const Color(0xFFF8FAFC),
      surfaceContainerLow: card,
      surfaceContainer: const Color(0xFF263348),
      surfaceContainerHigh: const Color(0xFF334155),
      outline: const Color(0xFF475569),
      outlineVariant: const Color(0xFF334155),
    );
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: scheme,
      cardColor: card,
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF334155), width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: primary,
        elevation: 0,
      ),
    );
  }

  // 4. Glassmorphism Style (0xFF38BDF8)
  if (themeKey == 0xFF38BDF8) {
    const bg = Color(0xFFF3E8FF);
    const card = Color(0xCCFFFFFF);
    const primary = Color(0xFF7C3AED);
    const textDark = Color(0xFF1E1B4B);
    final scheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: const Color(0xFF38BDF8),
      surface: bg,
      onSurface: textDark,
      surfaceContainerLow: card,
      surfaceContainer: const Color(0xB3FFFFFF),
      surfaceContainerHigh: const Color(0x99FFFFFF),
      outline: const Color(0xFFD8B4FE),
      outlineVariant: const Color(0xFFE9D5FF),
    );
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: scheme,
      cardColor: card,
      cardTheme: CardThemeData(
        elevation: 0,
        color: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Colors.white, width: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: primary,
        elevation: 0,
      ),
    );
  }

  // 5. DEFAULT: Neo Brutalism (0xFF00E676)
  const bg = Color(0xFFF4F1EA);
  const card = Color(0xFFFFFFFF);
  const primary = Color(0xFF00C896);
  const secondary = Color(0xFFFFD600);
  const ink = Color(0xFF111111);
  final scheme = ColorScheme.light(
    primary: primary,
    onPrimary: ink,
    secondary: secondary,
    onSecondary: ink,
    surface: bg,
    onSurface: ink,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: const Color(0xFFFFF3B0),
    outline: ink,
    outlineVariant: ink,
  );
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: scheme,
    cardColor: card,
    cardTheme: CardThemeData(
      elevation: 0,
      color: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: ink, width: 2.5),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: secondary,
      foregroundColor: ink,
      elevation: 0,
    ),
  );
}
