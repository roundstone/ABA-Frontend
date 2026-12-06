import 'package:app/core/config/app_brand.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Official Naijahands brand wordmark & Nigeria-map hand mark.
class NaijahandsLogo extends StatelessWidget {
  const NaijahandsLogo({
    super.key,
    this.fontSize = 22,
    this.iconSize = 28,
    this.showMarkOnly = false,
    this.forceDarkBackground,
  });

  final double fontSize;
  final double iconSize;
  final bool showMarkOnly;
  final bool? forceDarkBackground;

  @override
  Widget build(BuildContext context) {
    final isDark =
        forceDarkBackground ?? (Theme.of(context).brightness == Brightness.dark);

    if (showMarkOnly) {
      final markAsset = isDark
          ? AppBrand.logo['markWhite']!
          : AppBrand.logo['mark']!;
      return Image.asset(
        markAsset,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.contain,
      );
    }

    final wordmarkAsset = isDark
        ? AppBrand.logo['dark']!
        : AppBrand.logo['light']!;
    // Preserve aspect ratio (~1.67:1) scaled cleanly from fontSize/iconSize
    final height = (fontSize * 1.45).clamp(24.0, 96.0);
    return Image.asset(
      wordmarkAsset,
      height: height,
      fit: BoxFit.contain,
    );
  }
}

/// Curved underline accent flourish under hero text.
class DecorativeCurve extends StatelessWidget {
  const DecorativeCurve({
    super.key,
    this.width = 44,
    this.height = 10,
    this.color,
  });

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.primary;
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _CurvePainter(color: effectiveColor)),
    );
  }
}

class _CurvePainter extends CustomPainter {
  const _CurvePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.5, 0, size.width, size.height * 0.6);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) => old.color != color;
}
