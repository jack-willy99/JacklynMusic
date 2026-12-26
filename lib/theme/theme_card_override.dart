import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_theme_extensions.dart';
import 'package:musify/theme/app_themes.dart';

class ThemeCardOverride extends StatelessWidget {
  final Widget child;

  const ThemeCardOverride({super.key, required this.child});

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

    // Bungkus seluruh aplikasi, lalu override default Card lewat Theme
    return Theme(
      data: theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: theme.cardTheme.shape is RoundedRectangleBorder
                ? (theme.cardTheme.shape as RoundedRectangleBorder).borderRadius
                : BorderRadius.zero,
            side: theme.cardTheme.shape is RoundedRectangleBorder
                ? (theme.cardTheme.shape as RoundedRectangleBorder).side
                : BorderSide.none,
          ),
        ),
      ),
      child: child,
    );
  }
}