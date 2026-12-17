import 'package:material_ui/material_ui.dart';

class SevenSidedCookieShape extends StatelessWidget {
  const SevenSidedCookieShape({
    required this.size,
    required this.color,
    required this.child,
    super.key,
  });

  final double size;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}
