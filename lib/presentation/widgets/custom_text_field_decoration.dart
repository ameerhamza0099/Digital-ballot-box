import 'package:flutter/material.dart';


class GradientUnderlineInputBorder extends InputBorder {
  final BorderSide borderSide;
  final Gradient gradient;

  GradientUnderlineInputBorder({
    required this.borderSide,
    required this.gradient,
  });

  @override
  InputBorder copyWith({BorderSide? borderSide}) {
    return GradientUnderlineInputBorder(
      borderSide: borderSide ?? this.borderSide,
      gradient: gradient,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  void paint(Canvas canvas, Rect rect,
      {double? gapStart,
        double? gapExtent,
        double gapPercentage = 0.0,
        TextDirection? textDirection}) {
    final Paint paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = borderSide.width
      ..style = PaintingStyle.stroke;
    final Path path = Path()
      ..moveTo(rect.bottomLeft.dx, rect.bottomLeft.dy)
      ..lineTo(rect.bottomRight.dx, rect.bottomRight.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradientUnderlineInputBorder &&
        other.borderSide == borderSide &&
        other.gradient == gradient;
  }

  @override
  int get hashCode => hashValues(borderSide, gradient);

  @override
  ShapeBorder scale(double t) {
    return GradientUnderlineInputBorder(
      borderSide: borderSide.scale(t),
      gradient: gradient,
    );
  }

  @override
  bool get isOutline => false;
}
