/// The dashed hairline of a ticket that nobody keeps for the buyer yet.
///
/// Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A dash and the gap after it, in points.
const double _dash = 3;
const double _gap = 2;

/// Draws [path] in dashes. Whole dashes go round it, so that the last one and
/// the first one do not meet in the middle of a dash.
void _paintDashes(Canvas canvas, Path path, Paint paint) {
  for (final metric in path.computeMetrics()) {
    final count = math.max(1, (metric.length / (_dash + _gap)).round());
    final step = metric.length / count;
    for (var index = 0; index < count; index++) {
      final from = index * step;
      canvas.drawPath(
        metric.extractPath(from, from + step * _dash / (_dash + _gap)),
        paint,
      );
    }
  }
}

/// A dashed hairline round a box with round corners.
class PickerDashedOutline extends ShapeBorder {
  /// Draws the hairline in [color], with corners of [radius].
  const PickerDashedOutline({required this.color, required this.radius});

  /// The hairline's colour.
  final Color color;

  /// The corners' radius.
  final double radius;

  RRect _box(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(1);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_box(rect).deflate(1));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_box(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _paintDashes(
        canvas,
        Path()..addRRect(_box(rect).deflate(.5)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

  @override
  ShapeBorder scale(double t) =>
      PickerDashedOutline(color: color, radius: radius * t);

  @override
  bool operator ==(Object other) =>
      other is PickerDashedOutline &&
      other.color == color &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(color, radius);
}

/// A dashed hairline from side to side.
class PickerDashedLine extends StatelessWidget {
  /// Draws the line in [color].
  const PickerDashedLine({super.key, required this.color});

  /// The line's colour.
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _LinePainter(color),
        child: const SizedBox(height: 1),
      );
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => _paintDashes(
        canvas,
        Path()
          ..moveTo(0, size.height / 2)
          ..lineTo(size.width, size.height / 2),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height,
      );

  @override
  bool shouldRepaint(_LinePainter old) => old.color != color;
}
