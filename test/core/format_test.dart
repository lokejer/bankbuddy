import 'package:estatement_app/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatMoney adds thousands separators and two decimals', () {
    expect(formatMoney(192.5), r'$192.50');
    expect(formatMoney(3200), r'$3,200.00');
    expect(formatMoney(-2977.07), r'$2,977.07');
    expect(formatMoney(1234567.891), r'$1,234,567.89');
  });

  test('formatSignedMoney uses a true minus sign', () {
    expect(formatSignedMoney(-650), '−\$650.00');
    expect(formatSignedMoney(42.5), r'$42.50');
    expect(formatSignedMoney(0), r'$0.00');
  });

  test('formatAxisMoney drops cents', () {
    expect(formatAxisMoney(7550.4), r'$7,550');
  });

  test('month names', () {
    expect(monthShort('2025-11'), 'Nov');
    expect(monthLong('2025-09'), 'September');
    expect(monthYear('2026-01'), 'January 2026');
  });

  test('day formats', () {
    final d = DateTime.utc(2025, 11, 8);
    expect(formatDayShort(d), 'Sat 8 Nov');
    expect(formatDayTooltip(DateTime.utc(2025, 11, 14)), 'Fri, 14 Nov');
    expect(formatDayAxis(DateTime.utc(2025, 11, 1)), '1 Nov');
  });

  test('parseDay reads the date part as utc', () {
    expect(parseDay('2025-11-01'), DateTime.utc(2025, 11, 1));
    expect(parseDay('2025-11-01T00:00:00'), DateTime.utc(2025, 11, 1));
  });
}
