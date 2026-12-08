import 'package:estatement_app/models/categories.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  test('parse stores positive amounts', () {
    final c = parseCategories(categoryFixture['2025-11']!);
    expect(c.firstWhere((x) => x.key == 'food').amount, 351.45);
    expect(c.firstWhere((x) => x.key == 'food').label, 'Food');
  });

  test('merge sums and ranks largest first', () {
    final merged = mergeCategories([
      parseCategories(categoryFixture['2025-10']!),
      parseCategories(categoryFixture['2025-11']!),
    ]);
    expect(merged.map((c) => c.key), ['food', 'drinks', 'leisure', 'necessities']);
    expect(merged.first.amount, closeTo(451.45, 1e-9));
    expect(merged.first.count, 50);
    expect(merged.fold<int>(0, (a, c) => a + c.count), 87);
  });

  test('merge of one month just sorts', () {
    final merged = mergeCategories([parseCategories(categoryFixture['2025-11']!)]);
    expect(merged.map((c) => c.key), ['food', 'leisure', 'drinks', 'necessities']);
  });
}
