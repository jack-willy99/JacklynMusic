import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_theme_extensions.dart';
import 'package:musify/theme/app_themes.dart';

class ThemeBackground extends StatelessWidget {
  final Widget child;

  const ThemeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = getStyleFromTheme(theme);

    if (style == AppThemeStyle.glassmorphism) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFF8DC7),
              Color(0xFFFFE29F),
              Color(0xFF9BE7FF),
              Color(0xFFB39DDB),
            ],
          ),
        ),
        child: child,
      );
    }

    if (style == AppThemeStyle.neonDark) {
      return Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.4,
            colors: [
              Color(0xFF2A0A4A),
              Color(0xFF0B0614),
            ],
          ),
        ),
        child: child,
      );
    }

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: child,
    );
  }
}