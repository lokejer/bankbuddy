import 'package:estatement_app/models/balance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  test('parses candles across months in date order', () {
    final c = parseCandles(candleFixture);
    expect(c.map((x) => x.date.day), [1, 2, 1, 2]);
    expect(c.first.date, DateTime.utc(2025, 10, 1));
    expect(c[1].active, isFalse);
  });

  test('stats for one month', () {
    final s = BalanceStats.from(parseCandles({'2025-11': candleFixture['2025-11']!}));
    expect(s.close, 7479.8);
    expect(s.delta, closeTo(92.5, 1e-9));
    expect(s.high, 7587.3);
    expect(s.low, 7387.3);
    expect(s.activeDays, 2);
  });

  test('stats across months use first open and last close', () {
    final s = BalanceStats.from(parseCandles(candleFixture));
    expect(s.delta, closeTo(79.8, 1e-9));
    expect(s.low, 7350.0);
    expect(s.activeDays, 3);
  });
}
