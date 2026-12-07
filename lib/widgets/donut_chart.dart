import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ring chart with the total sitting in the hole
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.values, required this.colors, required this.center, this.size = 196});

  final List<double> values;
  final List<Color> colors;
  final Widget center;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: DonutPainter(values: values, colors: colors),
        child: Center(child: center),
      ),
    );
  }
}

class DonutPainter extends CustomPainter {
  const DonutPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  // a small angular gap between segments reads cleaner than drawn separators
  static const _gap = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;
    final radius = size.shortestSide / 2;
    // ring thickness is 20% of the radius, matching the 0.8 inner radius in figma
    final thickness = radius * 0.2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius - thickness / 2);
    final gap = values.length > 1 ? _gap : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0, sweep - gap),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness
          ..color = colors[i % colors.length],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values) || !listEquals(oldDelegate.colors, colors);
}
