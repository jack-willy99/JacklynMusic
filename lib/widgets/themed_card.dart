import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_theme_extensions.dart';
import 'package:musify/theme/app_themes.dart';

class ThemedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool pressed;
  final Color? colorOverride;
  final double? radiusOverride;

  const ThemedCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.pressed = false,
    this.colorOverride,
    this.radiusOverride,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = getStyleFromTheme(theme);
    final effects = switch (style) {
      AppThemeStyle.neumorphism => AppThemeEffects.neu,
      AppThemeStyle.neoBrutalism => AppThemeEffects.brutal,
      AppThemeStyle.neonDark => AppThemeEffects.neon,
      AppThemeStyle.bentoGrid => AppThemeEffects.bento,
      AppThemeStyle.glassmorphism => AppThemeEffects.glass,
    };

    final cardColor = colorOverride ?? theme.cardColor;
    final shape = theme.cardTheme.shape as RoundedRectangleBorder?;
    final radius = radiusOverride ??
        (shape?.borderRadius as BorderRadius?)?.topLeft.x ??
        16;
    final borderSide = shape?.side ?? BorderSide.none;

    if (effects.useGlassBackdrop) {
      return GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: effects.glassBlurSigma,
              sigmaY: effects.glassBlurSigma,
            ),
            child: Container(
              padding: padding ?? const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: effects.glassOpacity),
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: effects.glassBorderOpacity,
                  ),
                  width: 1.5,
                ),
              ),
              child: child,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(radius),
          border: borderSide != BorderSide.none
              ? Border.fromBorderSide(borderSide)
              : null,
          boxShadow: effects.cardShadows(pressed: pressed),
        ),
        child: child,
      ),
    );
  }
}