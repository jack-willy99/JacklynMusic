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

    final effectiveIconColor = iconColor ?? colorScheme.onSecondaryContainer;
    final radius = style == AppThemeStyle.neoBrutalism
        ? BorderRadius.zero
        : (style == AppThemeStyle.glassmorphism
            ? BorderRadius.circular(18)
            : BorderRadius.circular(12));

    return Material(
      color: backgroundColor ?? theme.cardColor,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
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
                            : FontWeight.w600,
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
        ),
      ),
    );
  }
}