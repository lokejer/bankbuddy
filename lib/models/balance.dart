import 'dart:math' as math;

import '../core/format.dart';

class Candle {
  const Candle({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.active,
  });

  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;

  // days without transactions are drawn as neutral dashes
  final bool active;

  bool get isUp => close >= open;
}

// the response nests days inside months, flatten it into one date-ordered list
List<Candle> parseCandles(Map<String, dynamic> json) {
  final candles = <Candle>[];
  for (final month in (json.keys.toList()..sort())) {
    final days = json[month] as Map<String, dynamic>;
    for (final day in (days.keys.toList()..sort())) {
      final v = days[day] as Map<String, dynamic>;
      double read(String key) => (v[key] as num).toDouble();
      candles.add(Candle(
        date: parseDay(day),
        open: read('open'),
        high: read('high'),
        low: read('low'),
        close: read('close'),
        active: v['has_transactions'] == true,
      ));
    }
  }
  return candles;
}

class BalanceStats {
  const BalanceStats({
    required this.close,
    required this.delta,
    required this.high,
    required this.low,
    required this.activeDays,
  });

  final double close;
  final double delta;
  final double high;
  final double low;
  final int activeDays;

  // delta compares the last close with the very first open in range
  factory BalanceStats.from(List<Candle> candles) {
    var high = candles.first.high;
    var low = candles.first.low;
    for (final c in candles) {
      high = math.max(high, c.high);
      low = math.min(low, c.low);
    }
    return BalanceStats(
      close: candles.last.close,
      delta: candles.last.close - candles.first.open,
      high: high,
      low: low,
      activeDays: candles.where((c) => c.active).length,
    );
  }
}
