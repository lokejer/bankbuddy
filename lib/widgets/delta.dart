import 'package:flutter/material.dart';

import '../core/format.dart';
import '../theme/app_colors.dart';

// one visual language for gains and losses across the app
// the triangle carries the direction so the figure never needs a + or a badge
class DeltaAmount extends StatelessWidget {
  const DeltaAmount({
    super.key,
    required this.value,
    required this.style,
    this.triangleSize = 9,
    this.colorAmount = false,
    this.suffix,
  });

  final double value;
  final TextStyle style;
  final double triangleSize;

  // balance tints the figure while summary keeps it neutral, so callers opt in
  final bool colorAmount;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    final tone = up ? AppColors.pos : AppColors.neg;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(triangleSize, triangleSize * 0.86),
          painter: TrianglePainter(up: up, color: tone),
        ),
        SizedBox(width: triangleSize >= 20 ? 12 : 6),
        Text(formatMoney(value), style: colorAmount ? style.copyWith(color: tone) : style),
        if (suffix != null) ...[
          const SizedBox(width: 6),
          Text(suffix!, style: style.copyWith(color: AppColors.text2)),
        ],
      ],
    );
  }
}

class TrianglePainter extends CustomPainter {
  const TrianglePainter({required this.up, required this.color});

  final bool up;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close())
        : (Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, size.height)
          ..close());
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(TrianglePainter oldDelegate) => oldDelegate.up != up || oldDelegate.color != color;
}
