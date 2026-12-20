import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_theme_extensions.dart';
import 'package:musify/theme/app_themes.dart';
import 'package:musify/widgets/shapes/four_sided_cookie_shape.dart';

class CustomBar extends StatelessWidget {
  CustomBar(
    this.tileName,
    this.tileIcon, {
    this.description,
    this.onTap,
    this.onLongPress,
    this.leading,
    this.trailing,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final String tileName;
  final IconData tileIcon;
  final String? description;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? leading;
  final Widget? trailing;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final style = getStyleFromTheme(theme);
    final effects = switch (style) {
      AppThemeStyle.neumorphism => AppThemeEffects.neu,
      AppThemeStyle.neoBrutalism => AppThemeEffects.brutal,
      AppThemeStyle.neonDark => AppThemeEffects.neon,
      AppThemeStyle.bentoGrid => AppThemeEffects.bento,
      AppThemeStyle.glassmorphism => AppThemeEffects.glass,
    };

    final effectiveIconColor = iconColor ?? colorScheme.onSecondaryContainer;
    final shape = theme.cardTheme.shape as RoundedRectangleBorder?;
    final side = shape?.side ?? BorderSide.none;
    final radius = style == AppThemeStyle.neoBrutalism
        ? BorderRadius.zero
        : BorderRadius.circular(style == AppThemeStyle.glassmorphism ? 20 : 14);

    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: Row(
        children: [
          leading ??
              FourSidedCookieShape(
                size: 52,
                color: colorScheme.secondaryContainer,
                child: Icon(tileIcon, size: 26, color: effectiveIconColor),
              ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tileName,
                  style: TextStyle(
                    fontWeight: style == AppThemeStyle.neoBrutalism
                        ? FontWeight.w900
                        : FontWeight.w700,
                    fontSize: 15,
                    color: textColor ?? colorScheme.onSurface,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          textColor?.withValues(alpha: 0.75) ??
                          colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );

    if (effects.useGlassBackdrop) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: effects.glassBlurSigma,
              sigmaY: effects.glassBlurSigma,
            ),
            child: Material(
              color: Colors.white.withValues(alpha: effects.glassOpacity),
              child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: effects.glassBorderOpacity,
                      ),
                      width: 1.5,
                    ),
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? theme.cardColor,
          borderRadius: radius,
          border: side != BorderSide.none
              ? Border.fromBorderSide(side)
              : (style == AppThemeStyle.neoBrutalism
                  ? Border.all(color: const Color(0xFF111111), width: 2.5)
                  : null),
          boxShadow: effects.cardShadows(pressed: false),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: content,
          ),
        ),
      ),
    );
  }
}