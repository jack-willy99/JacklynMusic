import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';

ThemeMode themeMode = getThemeMode(themeModeSetting);
Brightness brightness = getBrightnessFromThemeMode(themeMode);

enum AppThemeStyle {
  neoBrutalism,
  glassmorphism,
  bentoGrid,
  neumorphism,
  neonDark,
}

class AppThemeKeys {
  static const neoBrutalism = 0xFF00E676;
  static const glassmorphism = 0xFF38BDF8;
  static const bentoGrid = 0xFFFBBF24;
  static const neumorphism = 0xFF94A3B8;
  static const neonDark = 0xFFD946EF;
}

AppThemeStyle getThemeStyleFromColor(Color color) {
  return switch (color.toARGB32()) {
    AppThemeKeys.glassmorphism => AppThemeStyle.glassmorphism,
    AppThemeKeys.bentoGrid => AppThemeStyle.bentoGrid,
    AppThemeKeys.neumorphism => AppThemeStyle.neumorphism,
    AppThemeKeys.neonDark => AppThemeStyle.neonDark,
    _ => AppThemeStyle.neoBrutalism,
  };
}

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

ThemeData _buildTheme({
  required Brightness brightness,
  required ColorScheme scheme,
  required Color bg,
  required Color card,
  required Color border,
  required double radius,
  required double borderWidth,
  required Color appBarBg,
  required Color appBarFg,
  double elevation = 0,
  Color? shadowColor,
}) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Roboto',
    // Scaffold transparan agar ThemeBackground (gradient/dotgrid/radial) tembus!
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: Colors.transparent,
    colorScheme: scheme,
    cardColor: card,
    appBarTheme: AppBarTheme(
      backgroundColor: appBarBg,
      foregroundColor: appBarFg,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: borderWidth > 0 && radius == 0
          ? Border(
              bottom: BorderSide(color: border, width: borderWidth),
            )
          : null,
      titleTextStyle: TextStyle(
        color: appBarFg,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: elevation,
      shadowColor: shadowColor,
      color: card,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderWidth > 0
            ? BorderSide(color: border, width: borderWidth)
            : BorderSide.none,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderWidth > 0
            ? BorderSide(color: border, width: borderWidth)
            : BorderSide.none,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(radius == 0 ? 0 : radius),
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius == 0 ? 0 : radius),
      ),
      iconColor: scheme.primary,
      textColor: scheme.onSurface,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.onPrimary;
        }
        return scheme.onSurface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return scheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.all(border),
      trackOutlineWidth: WidgetStateProperty.all(borderWidth > 0 ? 2.0 : 0.0),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: brightness == Brightness.dark
          ? const Color(0xFF1F2937)
          : const Color(0xFF111111),
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius == 0 ? 0 : 14),
        side: BorderSide(
          color: scheme.primary,
          width: borderWidth > 0 ? 1.5 : 0,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      elevation: 0,
      indicatorColor: scheme.primary.withValues(
        alpha: brightness == Brightness.dark ? 0.25 : 0.2,
      ),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius == 0 ? 0 : 16),
        side: borderWidth > 0
            ? BorderSide(color: border, width: borderWidth)
            : BorderSide.none,
      ),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius == 0 ? 0 : 14),
          side: borderWidth > 0
              ? BorderSide(color: border, width: borderWidth)
              : BorderSide.none,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius == 0 ? 0 : 14),
          side: borderWidth > 0
              ? BorderSide(color: border, width: borderWidth)
              : BorderSide.none,
        ),
      ),
    ),
    textTheme: TextTheme(
      bodyLarge: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

ThemeData getAppTheme(
  ColorScheme colorScheme, {
  AppThemeStyle? style,
  bool useSystemColor = false,
}) {
  final resolvedStyle = style ?? getThemeStyleFromColor(primaryColorSetting);

  switch (resolvedStyle) {
    case AppThemeStyle.neonDark:
      return _neonDarkTheme();
    case AppThemeStyle.neumorphism:
      return _neumorphismTheme();
    case AppThemeStyle.bentoGrid:
      return _bentoGridTheme();
    case AppThemeStyle.glassmorphism:
      return _glassmorphismTheme();
    case AppThemeStyle.neoBrutalism:
      return _neoBrutalismTheme();
  }
}

ThemeData _neonDarkTheme() {
  const bg = Color(0xFF0B0614);
  const card = Color(0xFF170D28);
  const primary = Color(0xFFE040FB);
  const border = Color(0xFF9C27B0);
  return _buildTheme(
    brightness: Brightness.dark,
    bg: bg,
    card: card,
    border: border,
    radius: 14,
    borderWidth: 1.5,
    appBarBg: bg,
    appBarFg: primary,
    elevation: 0,
    shadowColor: primary,
    scheme: const ColorScheme.dark(
      primary: primary,
      onPrimary: Colors.black,
      secondary: Color(0xFF00E5FF),
      surface: bg,
      onSurface: Colors.white,
      surfaceContainerLow: card,
      surfaceContainer: Color(0xFF21123A),
      surfaceContainerHigh: Color(0xFF2D194E),
      outline: border,
      outlineVariant: Color(0xFF4A148C),
    ),
  );
}

ThemeData _neumorphismTheme() {
  const bg = Color(0xFFE4E9F2);
  const card = Color(0xFFEDF1F7);
  const primary = Color(0xFF5C6BC0);
  const textDark = Color(0xFF2D3748);
  return _buildTheme(
    brightness: Brightness.light,
    bg: bg,
    card: card,
    border: Colors.white,
    radius: 20,
    borderWidth: 0,
    elevation: 0,
    shadowColor: const Color(0xFFB8C4D4),
    appBarBg: bg,
    appBarFg: textDark,
    scheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: Color(0xFF7986CB),
      surface: bg,
      onSurface: textDark,
      surfaceContainerLow: card,
      surfaceContainer: Color(0xFFE9EEF5),
      surfaceContainerHigh: Color(0xFFDCE3EE),
      outline: Color(0xFFC5CEDC),
      outlineVariant: Color(0xFFD6DDE8),
    ),
  );
}

ThemeData _bentoGridTheme() {
  const bg = Color(0xFF0F172A);
  const card = Color(0xFF1E293B);
  const primary = Color(0xFFFBBF24);
  return _buildTheme(
    brightness: Brightness.dark,
    bg: bg,
    card: card,
    border: const Color(0xFF334155),
    radius: 22,
    borderWidth: 1.5,
    appBarBg: bg,
    appBarFg: primary,
    scheme: const ColorScheme.dark(
      primary: primary,
      onPrimary: Color(0xFF0F172A),
      secondary: Color(0xFF34D399),
      surface: bg,
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerLow: card,
      surfaceContainer: Color(0xFF263348),
      surfaceContainerHigh: Color(0xFF334155),
      outline: Color(0xFF475569),
      outlineVariant: Color(0xFF334155),
    ),
  );
}

ThemeData _glassmorphismTheme() {
  const bg = Color(0xFFF3E8FF);
  const card = Color(0xCCFFFFFF);
  const primary = Color(0xFF7C3AED);
  const textDark = Color(0xFF1E1B4B);
  return _buildTheme(
    brightness: Brightness.light,
    bg: bg,
    card: card,
    border: Colors.white,
    radius: 24,
    borderWidth: 1.5,
    appBarBg: Colors.transparent,
    appBarFg: textDark,
    scheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: Color(0xFF38BDF8),
      surface: bg,
      onSurface: textDark,
      surfaceContainerLow: card,
      surfaceContainer: Color(0xB3FFFFFF),
      surfaceContainerHigh: Color(0x99FFFFFF),
      outline: Color(0xFFD8B4FE),
      outlineVariant: Color(0xFFE9D5FF),
    ),
  );
}

ThemeData _neoBrutalismTheme() {
  const bg = Color(0xFFF4F1EA);
  const card = Color(0xFFFFFFFF);
  const primary = Color(0xFF00C896);
  const secondary = Color(0xFFFFD600);
  const ink = Color(0xFF111111);
  return _buildTheme(
    brightness: Brightness.light,
    bg: bg,
    card: card,
    border: ink,
    radius: 0,
    borderWidth: 3.0,
    appBarBg: secondary,
    appBarFg: ink,
    elevation: 0,
    shadowColor: ink,
    scheme: const ColorScheme.light(
      primary: primary,
      onPrimary: ink,
      secondary: secondary,
      onSecondary: ink,
      surface: bg,
      onSurface: ink,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: Color(0xFFFFF3B0),
      outline: ink,
      outlineVariant: ink,
    ),
  );
}