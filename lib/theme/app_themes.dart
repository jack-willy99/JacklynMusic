import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musify/services/settings_manager.dart';

ThemeMode themeMode = getThemeMode(themeModeSetting);
Brightness brightness = getBrightnessFromThemeMode(themeMode);

// Minecraft Deepslate & Block Palette
const _deepslateBg = Color(0xFF14181C);
const _deepslateElevated = Color(0xFF1F252B);
const _deepslateContainer = Color(0xFF283038);
const _deepslateContainerHigh = Color(0xFF323C46);
const _blockBorderDark = Color(0xFF4A5560);
const _blockBorderLight = Color(0xFF5D6A75);
const _emerald = Color(0xFF17DD62);
const _lanternGold = Color(0xFFFFB732);

ColorScheme _withMinecraftDarkSurfaces(ColorScheme scheme) => scheme.copyWith(
  primary: _emerald,
  onPrimary: const Color(0xFF071A0E),
  primaryContainer: const Color(0xFF134726),
  onPrimaryContainer: const Color(0xFFA8FFD0),
  secondary: _lanternGold,
  onSecondary: const Color(0xFF211600),
  secondaryContainer: const Color(0xFF4A3408),
  onSecondaryContainer: const Color(0xFFFFE29A),
  surface: _deepslateBg,
  surfaceDim: _deepslateBg,
  surfaceContainerLowest: const Color(0xFF0E1114),
  surfaceContainerLow: _deepslateElevated,
  surfaceContainer: _deepslateContainer,
  surfaceContainerHigh: _deepslateContainerHigh,
  surfaceContainerHighest: const Color(0xFF3B4652),
  outline: _blockBorderDark,
  outlineVariant: const Color(0xFF36404A),
);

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
  final isLight = colorScheme.brightness == Brightness.light;
  final base = isLight ? ThemeData.light() : ThemeData.dark();

  final isPureBlack = !isLight && usePureBlackColor.value;
  final borderColor = isLight ? _blockBorderLight : _blockBorderDark;

  final effectiveColorScheme = isLight
      ? colorScheme.copyWith(
          primary: const Color(0xFF139E46),
          secondary: const Color(0xFFC98A10),
        )
      : _withMinecraftDarkSurfaces(colorScheme);

  final bgColor = isLight
      ? effectiveColorScheme.surface
      : (isPureBlack ? const Color(0xFF0B0E11) : _deepslateBg);

  final cardBgColor = isLight
      ? effectiveColorScheme.surfaceContainerLow
      : (isPureBlack ? const Color(0xFF14181C) : _deepslateElevated);

  return ThemeData(
    fontFamily: 'Minecraft',
    scaffoldBackgroundColor: bgColor,
    colorScheme: effectiveColorScheme,
    cardColor: cardBgColor,
    cardTheme: base.cardTheme.copyWith(
      elevation: 0,
      color: cardBgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: borderColor, width: 2),
      ),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: isLight ? bgColor : _deepslateElevated,
      foregroundColor: effectiveColorScheme.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 26,
        fontFamily: 'Minecraft',
        fontWeight: FontWeight.w700,
        color: effectiveColorScheme.primary,
        letterSpacing: 1.0,
      ),
      toolbarHeight: 62,
      iconTheme: IconThemeData(
        color: effectiveColorScheme.onSurface,
        size: 24,
      ),
      actionsIconTheme: IconThemeData(
        color: effectiveColorScheme.onSurface,
        size: 24,
      ),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      textColor: effectiveColorScheme.onSurface,
      iconColor: effectiveColorScheme.primary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      year2023: false,
      trackHeight: 10,
      thumbSize: WidgetStateProperty.all(const Size(10, 26)),
      activeTrackColor: effectiveColorScheme.primary,
      inactiveTrackColor: _deepslateContainerHigh,
      thumbColor: _lanternGold,
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: cardBgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: borderColor, width: 2),
      ),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      isDense: true,
      fillColor: isLight
          ? effectiveColorScheme.surfaceContainerHighest
          : _deepslateContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: borderColor, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: borderColor, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: effectiveColorScheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: cardBgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: borderColor, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: borderColor, width: 2),
        ),
        elevation: 0,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: effectiveColorScheme.primary, width: 2),
        ),
        elevation: 0,
      ),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      backgroundColor: isLight ? bgColor : _deepslateElevated,
      elevation: 0,
      height: 68,
      indicatorColor: effectiveColorScheme.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: effectiveColorScheme.primary, width: 2),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(
            color: effectiveColorScheme.primary,
            size: 24,
          );
        }
        return IconThemeData(
          color: effectiveColorScheme.onSurfaceVariant,
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: effectiveColorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          );
        }
        return TextStyle(
          color: effectiveColorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        );
      }),
    ),
    navigationRailTheme: base.navigationRailTheme.copyWith(
      backgroundColor: isLight ? bgColor : _deepslateElevated,
      elevation: 0,
      indicatorColor: effectiveColorScheme.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: effectiveColorScheme.primary, width: 2),
      ),
      selectedIconTheme: IconThemeData(
        color: effectiveColorScheme.primary,
        size: 24,
      ),
      unselectedIconTheme: IconThemeData(
        color: effectiveColorScheme.onSurfaceVariant,
        size: 24,
      ),
      selectedLabelTextStyle: TextStyle(
        color: effectiveColorScheme.primary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: effectiveColorScheme.onSurfaceVariant,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      color: cardBgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: borderColor, width: 2),
      ),
    ),
    dividerTheme: base.dividerTheme.copyWith(
      color: borderColor,
      thickness: 1.5,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _deepslateContainer,
      closeIconColor: _lanternGold,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: effectiveColorScheme.primary, width: 2),
      ),
      elevation: 0,
      actionTextColor: _lanternGold,
    ),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    useMaterial3: true,
  );
}
