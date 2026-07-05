import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders an [Icon] for semantics/tests but paints a SVG asset visually.
class IconWithFallback extends StatelessWidget {
  final IconData icon;
  final String assetPath;
  final double size;
  final Color? color;

  const IconWithFallback({
    required this.icon,
    required this.assetPath,
    this.size = 24.0,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Keep an Icon widget for tests and semantics, but make it transparent so
          // missing glyphs (tofu) are not visible.
          Icon(icon, size: size, color: Colors.transparent),
          SvgPicture.asset(
            assetPath,
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(
                (color ?? Theme.of(context).iconTheme.color) ?? Colors.black,
                BlendMode.srcIn),
          ),
        ],
      ),
    );
  }
}
