import 'package:estatement_app/core/selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const months = ['2025-10', '2025-11'];

  test('month selection loads only its month', () {
    const s = MonthSelection('2025-11');
    expect(s.monthsFrom(months), ['2025-11']);
    expect(s.key, '2025-11');
  });

  test('all selection loads every month', () {
    const s = AllSelection();
    expect(s.monthsFrom(months), months);
    expect(s.key, 'all');
  });

  test('equality is by value', () {
    expect(const MonthSelection('2025-11'), const MonthSelection('2025-11'));
    expect(const MonthSelection('2025-11') == const MonthSelection('2025-10'), isFalse);
    expect(const AllSelection(), const AllSelection());
  });
}
