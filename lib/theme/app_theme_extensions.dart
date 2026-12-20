import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_themes.dart';

class AppThemeEffects extends ThemeExtension<AppThemeEffects> {
  final List<BoxShadow> Function({required bool pressed}) cardShadows;
  final double glassBlurSigma;
  final double glassOpacity;
  final double glassBorderOpacity;
  final bool useGlassBackdrop;

  const AppThemeEffects({
    required this.cardShadows,
    this.glassBlurSigma = 16,
    this.glassOpacity = 0.16,
    this.glassBorderOpacity = 0.35,
    this.useGlassBackdrop = false,
  });

  @override
  AppThemeEffects copyWith({
    List<BoxShadow> Function({required bool pressed})? cardShadows,
    double? glassBlurSigma,
    double? glassOpacity,
    double? glassBorderOpacity,
    bool? useGlassBackdrop,
  }) {
    return AppThemeEffects(
      cardShadows: cardShadows ?? this.cardShadows,
      glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      glassBorderOpacity: glassBorderOpacity ?? this.glassBorderOpacity,
      useGlassBackdrop: useGlassBackdrop ?? this.useGlassBackdrop,
    );
  }

  @override
  AppThemeEffects lerp(ThemeExtension<AppThemeEffects>? other, double t) {
    if (other is! AppThemeEffects) return this;
    return t < 0.5 ? this : other;
  }

  static List<BoxShadow> _noShadow({required bool pressed}) => const [];

  static AppThemeEffects get neu => AppThemeEffects(
    cardShadows: ({required bool pressed}) => pressed
        ? [
            BoxShadow(
              color: const Color(0xFFB8C4D4).withValues(alpha: 0.85),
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
              color: const Color(0xFFB8C4D4).withValues(alpha: 0.85),
              offset: const Offset(9, 9),
              blurRadius: 18,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.95),
              offset: const Offset(-9, -9),
              blurRadius: 18,
            ),
          ],
  );

  static AppThemeEffects get brutal => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: const Color(0xFF111111),
        offset: pressed ? const Offset(2, 2) : const Offset(6, 6),
        blurRadius: 0,
      ),
    ],
  );

  static AppThemeEffects get neon => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: const Color(0xFFE040FB).withValues(alpha: pressed ? 0.3 : 0.65),
        offset: Offset.zero,
        blurRadius: pressed ? 10 : 22,
        spreadRadius: pressed ? 0 : 2,
      ),
    ],
  );

  static AppThemeEffects get glass => const AppThemeEffects(
    cardShadows: _noShadow,
    glassBlurSigma: 18,
    glassOpacity: 0.16,
    glassBorderOpacity: 0.35,
    useGlassBackdrop: true,
  );

  static AppThemeEffects get bento => AppThemeEffects(
    cardShadows: ({required bool pressed}) => [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.3),
        offset: const Offset(0, 5),
        blurRadius: 14,
      ),
    ],
  );
}

AppThemeStyle getStyleFromTheme(ThemeData theme) {
  return switch (theme.colorScheme.primary.toARGB32()) {
    0xFFE040FB => AppThemeStyle.neonDark,
    0xFF5C6BC0 => AppThemeStyle.neumorphism,
    0xFFFBBF24 => AppThemeStyle.bentoGrid,
    0xFF7C3AED => AppThemeStyle.glassmorphism,
    _ => AppThemeStyle.neoBrutalism,
  };
}