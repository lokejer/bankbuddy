import 'package:estatement_app/models/heatmap.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final nov = parseHeatmap('2025-11', heatFixture['2025-11']!);

  test('builds a monday-first calendar covering the month', () {
    expect(nov.weeks.first.first.date, DateTime.utc(2025, 10, 27));
    expect(nov.weeks.first.first.inMonth, isFalse);
    expect(nov.weeks.last.last.date.isAfter(DateTime.utc(2025, 11, 29)), isTrue);
    expect(nov.days, hasLength(30));
  });

  test('places values on their real dates', () {
    final byDay = {for (final d in nov.days) d.date.day: d.value};
    expect(byDay[1], -45.0);
    expect(byDay[2], 800.0);
    expect(byDay[3], -120.0);
    expect(byDay[20], 0.0);
  });

  test('stats sum spend and income and find the peak', () {
    final s = HeatStats.from([nov]);
    expect(s.spent, 195.0);
    expect(s.income, 800.0);
    expect(s.peakSpend, 120.0);
    expect(s.peakDate, DateTime.utc(2025, 11, 3));
  });

  test('heat levels bucket by share of the peak', () {
    expect(heatLevel(800, 120), HeatLevel.income);
    expect(heatLevel(0, 120), HeatLevel.zero);
    expect(heatLevel(-30, 120), HeatLevel.l1);
    expect(heatLevel(-45, 120), HeatLevel.l2);
    expect(heatLevel(-90, 120), HeatLevel.l3);
    expect(heatLevel(-120, 120), HeatLevel.l4);
    expect(heatLevel(-5, 0), HeatLevel.zero);
  });

  test('accepts the legacy Week_ key prefix', () {
    final m = parseHeatmap('2025-10', {'Week_2025-09-29': heatFixture['2025-10']!['2025-09-29/2025-10-05']!});
    expect(m.days.first.value, -60.0);
  });
}
