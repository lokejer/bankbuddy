import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/balance.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class ChartScale {
  ChartScale._(this.min, this.max);

  // pads 5% each side so the extreme candles never touch the edges
  factory ChartScale.of(List<Candle> candles) {
    var lo = candles.first.low;
    var hi = candles.first.high;
    for (final c in candles) {
      lo = math.min(lo, c.low);
      hi = math.max(hi, c.high);
    }
    final pad = hi == lo ? 1.0 : (hi - lo) * 0.05;
    return ChartScale._(lo - pad, hi + pad);
  }

  final double min;
  final double max;

  double get range => max - min;

  // 0 at the top of the plot, 1 at the bottom
  double fraction(double value) => (max - value) / range;

  List<double> get gridValues => [for (var i = 0; i < 5; i++) min + range * i / 4];
}

// daily ohlc candles with press-and-drag scrubbing
class BalanceChart extends StatefulWidget {
  const BalanceChart({super.key, required this.candles});

  final List<Candle> candles;

  @override
  State<BalanceChart> createState() => _BalanceChartState();
}

class _BalanceChartState extends State<BalanceChart> {
  static const _height = 280.0;
  // the top band is reserved for the tooltip so it never covers the candles
  static const _tooltipBand = 74.0;
  static const _axisBand = 22.0;
  static const _labelWidth = 48.0;
  static const _tooltipWidth = 200.0;

  int? _active;

  int _indexAt(double dx, double plotWidth) {
    final n = widget.candles.length;
    return (dx / plotWidth * n).floor().clamp(0, n - 1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final plotWidth = width - _labelWidth;
      final scale = ChartScale.of(widget.candles);
      const plotTop = _tooltipBand;
      const plotBottom = _height - _axisBand;
      double y(double v) => plotTop + scale.fraction(v) * (plotBottom - plotTop);

      void scrub(Offset p) => setState(() => _active = _indexAt(p.dx, plotWidth));
      void release() => setState(() => _active = null);

      final first = widget.candles.first.date;
      final last = widget.candles.last.date;
      final middle = widget.candles[widget.candles.length ~/ 2].date;

      return SizedBox(
        height: _height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => scrub(d.localPosition),
          onHorizontalDragUpdate: (d) => scrub(d.localPosition),
          onHorizontalDragEnd: (_) => release(),
          onHorizontalDragCancel: release,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(
                painter: CandlePainter(
                  candles: widget.candles,
                  scale: scale,
                  active: _active,
                  plotWidth: plotWidth,
                  top: plotTop,
                  bottom: plotBottom,
                ),
              ),
            ),
            for (final v in scale.gridValues)
              Positioned(
                left: plotWidth + 8,
                top: y(v) - 7,
                child: Text(formatAxisMoney(v), style: AppText.micro.copyWith(color: AppColors.text3)),
              ),
            Positioned(left: 0, top: _height - 16, child: _axis(formatDayAxis(first))),
            Positioned(
              left: plotWidth / 2 - 30,
              width: 60,
              top: _height - 16,
              child: _axis(formatDayAxis(middle), align: TextAlign.center),
            ),
            Positioned(
              left: plotWidth - 60,
              width: 60,
              top: _height - 16,
              child: _axis(formatDayAxis(last), align: TextAlign.right),
            ),
            if (_active != null) _tooltip(widget.candles[_active!], plotWidth, width),
          ]),
        ),
      );
    });
  }

  Widget _axis(String text, {TextAlign align = TextAlign.left}) =>
      Text(text, textAlign: align, style: AppText.micro.copyWith(color: AppColors.text3));

  Widget _tooltip(Candle c, double plotWidth, double width) {
    final slot = plotWidth / widget.candles.length;
    final x = slot * (_active! + 0.5);
    // anchor at the left edge when the box is wider than the chart
    final left = (x - _tooltipWidth / 2).clamp(0.0, math.max(0.0, width - _tooltipWidth)).toDouble();
    Widget pair(String label, double value) => Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.tip.copyWith(color: AppColors.onTooltip2)),
          const SizedBox(width: 6),
          Text(formatMoney(value).substring(1), style: AppText.tip),
        ]);
    return Positioned(
      left: left,
      top: 0,
      width: _tooltipWidth,
      height: _tooltipBand,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.tooltip, borderRadius: BorderRadius.circular(12)),
        child: FittedBox(
          alignment: Alignment.topLeft,
          fit: BoxFit.scaleDown,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(formatDayTooltip(c.date), style: AppText.tip.copyWith(color: AppColors.onTooltip2)),
            const SizedBox(height: 6),
            Row(mainAxisSize: MainAxisSize.min, children: [
              pair('Open', c.open), const SizedBox(width: 14), pair('High', c.high),
            ]),
            const SizedBox(height: 6),
            Row(mainAxisSize: MainAxisSize.min, children: [
              pair('Close', c.close), const SizedBox(width: 14), pair('Low', c.low),
            ]),
          ]),
        ),
      ),
    );
  }
}

class CandlePainter extends CustomPainter {
  CandlePainter({
    required this.candles,
    required this.scale,
    required this.active,
    required this.plotWidth,
    required this.top,
    required this.bottom,
  });

  final List<Candle> candles;
  final ChartScale scale;
  final int? active;
  final double plotWidth;
  final double top;
  final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) => top + scale.fraction(v) * (bottom - top);

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (final v in scale.gridValues) {
      canvas.drawLine(Offset(0, y(v)), Offset(plotWidth, y(v)), grid);
    }

    final slot = plotWidth / candles.length;
    // bodies shrink with the slot so the all view still fits, capped at 6px like the design
    final body = math.max(1.0, math.min(6.0, slot * 0.6));
    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final x = slot * (i + 0.5);
      final color = !c.active ? AppColors.neutral : (c.isUp ? AppColors.up : AppColors.down);
      final paint = Paint()..color = color;
      // the wick spans the day's range, the body spans open to close with a 2px floor so flat days stay visible
      canvas.drawRect(Rect.fromLTRB(x - 0.75, y(c.high), x + 0.75, y(c.low)), paint);
      final t = math.min(y(c.open), y(c.close));
      final b = math.max(y(c.open), y(c.close));
      canvas.drawRect(Rect.fromLTRB(x - body / 2, t, x + body / 2, math.max(b, t + 2)), paint);
    }

    final index = active;
    if (index != null) {
      final x = slot * (index + 0.5);
      canvas.drawLine(
        Offset(x, top - 8),
        Offset(x, bottom),
        Paint()
          ..color = AppColors.text.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
      canvas.drawCircle(Offset(x, y(candles[index].close)), 4, Paint()..color = AppColors.text);
    }
  }

  @override
  bool shouldRepaint(CandlePainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.candles != candles || oldDelegate.plotWidth != plotWidth;
}
