import 'package:material_ui/material_ui.dart';

class EightLeafClover extends StatelessWidget {
  const EightLeafClover({
    required this.size,
    required this.color,
    required this.child,
    this.onTap,
    super.key,
  });

  final double size;
  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: const Color(0xFF4A5560),
            width: 2,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }
}
