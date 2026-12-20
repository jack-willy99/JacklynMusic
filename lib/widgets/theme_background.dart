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
              Color(0xFFFF80AB),
              Color(0xFFFFE082),
              Color(0xFF80DEEA),
              Color(0xFFB388FF),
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
            center: Alignment(-0.8, -0.8),
            radius: 1.8,
            colors: [
              Color(0xFF3A1066),
              Color(0xFF0B0614),
            ],
          ),
        ),
        child: child,
      );
    }

    if (style == AppThemeStyle.neoBrutalism) {
      return Container(
        color: const Color(0xFFF4F1EA),
        child: CustomPaint(
          painter: _DotGridPainter(),
          child: child,
        ),
      );
    }

    return ColoredBox(
      color: theme.scaffoldBackgroundColor == Colors.transparent
          ? (style == AppThemeStyle.bentoGrid
              ? const Color(0xFF0F172A)
              : const Color(0xFFE4E9F2))
          : theme.scaffoldBackgroundColor,
      child: child,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF111111).withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    const spacing = 18.0;
    for (double x = 6; x < size.width; x += spacing) {
      for (double y = 6; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}