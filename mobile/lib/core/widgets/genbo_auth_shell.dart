import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_screen_title.dart';

/// Decorative header + wave + white content area for auth flows.
class GenboAuthShell extends StatelessWidget {
  const GenboAuthShell({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.headerHeight = 200,
    this.scrollable = true,
  });

  final String title;
  final Widget child;
  final Widget? leading;
  final double headerHeight;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final h = math.min(headerHeight, media.height * 0.34);

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading != null) leading!,
          GenboScreenTitle(text: title),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipPath(
          clipper: _BottomWaveClipper(),
          child: SizedBox(
            height: h,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: GenboColors.coral),
                CustomPaint(painter: _TopoLinesPainter()),
              ],
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: Colors.white,
            child: scrollable
                ? SingleChildScrollView(child: content)
                : content,
          ),
        ),
      ],
    );
  }
}

class _BottomWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.72);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 1.05,
      0,
      size.height * 0.72,
    );
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _TopoLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final rnd = math.Random(4);
    for (var i = 0; i < 14; i++) {
      final y = size.height * (0.08 + rnd.nextDouble() * 0.78);
      final path = Path();
      path.moveTo(-8, y);
      for (var x = 0.0; x <= size.width + 16; x += 28) {
        path.quadraticBezierTo(
          x + 14,
          y + (rnd.nextBool() ? 10 : -10),
          x + 28,
          y + (rnd.nextBool() ? 6 : -6),
        );
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
