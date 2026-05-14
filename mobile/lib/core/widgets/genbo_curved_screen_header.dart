import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

/// Coral-style screen heading: fills width, clips a curved bottom edge
/// (rounded bottom-left and bottom-right), optional [padding].
///
/// Use for map flows, full-width headers, etc. Pass safe-area top yourself,
/// e.g. `top: MediaQuery.paddingOf(context).top + 8`.
///
/// For the common back + centered title (+ optional trailing) row, use
/// [GenboCurvedScreenHeadingRow].
class GenboCurvedScreenHeader extends StatelessWidget {
  const GenboCurvedScreenHeader({
    super.key,
    required this.child,
    this.backgroundColor = GenboColors.coral,
    this.padding,
    this.bottomCornerRadius = 28,
  });

  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;
  final double bottomCornerRadius;

  @override
  Widget build(BuildContext context) {
    final resolved = padding ??
        EdgeInsets.fromLTRB(
          8,
          MediaQuery.paddingOf(context).top + 8,
          16,
          20,
        );

    return ClipPath(
      clipper: GenboCurvedHeaderBottomClipper(radius: bottomCornerRadius),
      child: Container(
        color: backgroundColor,
        padding: resolved,
        child: child,
      ),
    );
  }
}

/// Clip path for [GenboCurvedScreenHeader]: rounded bottom-left and
/// bottom-right corners (quarter-circle style).
class GenboCurvedHeaderBottomClipper extends CustomClipper<Path> {
  const GenboCurvedHeaderBottomClipper({this.radius = 28});

  final double radius;

  @override
  Path getClip(Size size) {
    final r = radius.clamp(8.0, size.width * 0.22).toDouble();
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(
        size.width,
        size.height,
        size.width - r,
        size.height,
      )
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant GenboCurvedHeaderBottomClipper oldClipper) {
    return oldClipper.radius != radius;
  }
}
