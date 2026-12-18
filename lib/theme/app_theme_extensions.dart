import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_themes.dart';

class AppThemeEffects extends ThemeExtension<AppThemeEffects> {
  final List<BoxShadow> Function({required bool pressed}) cardShadows;
  final double glassBlurSigma;
  final double glassOpacity;
  final double glassBorderOpacity;
  final bool useGlassBackdrop;
  final bool useGlassGradientBg;

  const AppThemeEffects({
    required this.cardShadows,
    this.glassBlurSigma = 12,
    this.glassOpacity = 0.12,
    this.glassBorderOpacity = 0.2,
    this.useGlassBackdrop = false,
    this.useGlassGradientBg = false,
  });

  @override
  AppThemeEffects copyWith({
    List<BoxShadow> Function({required bool pressed})? cardShadows,
    double? glassBlurSigma,
    double? glassOpacity,
    double? glassBorderOpacity,
    bool? useGlassBackdrop,
    bool? useGlassGradientBg,
  }) {
    return AppThemeEffects(
      cardShadows: cardShadows ?? this.cardShadows,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      glassBorderOpacity: glassBorderOpacity ?? this.glassBorderOpacity,
      useGlassBackdrop: useGlassBackdrop ?? this.useGlassBackdrop,
      useGlassGradientBg: useGlassGradientBg ?? this.useGlassGradientBg,
    );
  }

  @override
  AppThemeEffects lerp(ThemeExtension<AppThemeEffects>? other, double t) {
    if (other is! AppThemeEffects) return this;
    return t < 0.5 ? this : other;
  }

  static List<BoxShadow> _noShadow({required bool pressed}) => const [];

  /// Neumorphism: double shadow terang/gelap.
  static AppThemeEffects get neu => AppThemeEffects(
    cardShadows: ({required bool pressed}) => pressed
        ? [
            BoxShadow(
              color: const Color(0xFFB8C4D4).withValues(alpha: 0.7),
              offset: const Offset(3, 3),
              blurRadius: 8,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.95),
              offset: const Offset(-3, -3),
              blurRadius: 8,
            ),
          ]
        : [
            BoxShadow(
              color: const Color(0xFFB8C4D4).withValues(alpha: 0.7),
              offset: const Offset(10, 10),
              blurRadius: 20,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.95),
              offset: const Offset(-10, -10),
              blurRadius: 20,
            ),
          ],
  );

  /// Neo-Brutalism: hard shadow tanpa blur.
  static AppThemeEffects get brutal => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: const Color(0xFF111111),
        offset: pressed ? const Offset(2, 2) : const Offset(6, 6),
        blurRadius: 0,
      ),
    ],
  );

  /// Neon: glow magenta.
  static AppThemeEffects get neon => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: const Color(0xFFE040FB).withValues(alpha: pressed ? 0.25 : 0.55),
        offset: Offset.zero,
        blurRadius: pressed ? 8 : 20,
        spreadRadius: pressed ? 0 : 2,
      ),
    ],
  );

  /// Glass: blur kuat + latar gradasi.
  static AppThemeEffects get glass => const AppThemeEffects(
    cardShadows: _noShadow,
    glassBlurSigma: 16,
    glassOpacity: 0.14,
    glassBorderOpacity: 0.28,
    useGlassBackdrop: true,
    useGlassGradientBg: true,
  );

  /// Bento: shadow tipis.
  static AppThemeEffects get bento => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.25),
        offset: const Offset(0, 4),
        blurRadius: 12,
      ),
    ],
  );
}

extension AppThemeEffectsX on BuildContext {
  AppThemeEffects get themeEffects {
    final style = getStyleFromTheme(Theme.of(this));
    return switch (style) {
      AppThemeStyle.neumorphism => AppThemeEffects.neu,
      AppThemeStyle.neoBrutalism => AppThemeEffects.brutal,
      AppThemeStyle.neonDark => AppThemeEffects.neon,
      AppThemeStyle.bentoGrid => AppThemeEffects.bento,
      AppThemeStyle.glassmorphism => AppThemeEffects.glass,
    };
  }
}

// Helper agar tidak circular import di file ini.
AppThemeStyle getStyleFromTheme(ThemeData theme) {
  return switch (theme.colorScheme.primary.toARGB32()) {
    0xFFE040FB => AppThemeStyle.neonDark,
    0xFF5C6BC0 => AppThemeStyle.neumorphism,
    0xFFFBBF24 => AppThemeStyle.bentoGrid,
    0xFF7C3AED => AppThemeStyle.glassmorphism,
    _ => AppThemeStyle.neoBrutalism,
  };
}