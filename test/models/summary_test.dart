import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final data = parseSummary(summaryFixture);

  test('parses months oldest first', () {
    expect(data.keys, ['2025-10', '2025-11']);
    expect(data['2025-11']!.nett, 192.5);
    expect(data['2025-11']!.outgoing, -650.0);
  });

  test('total sums every field', () {
    final t = MonthSummary.total(data.values);
    expect(t.allowance, 1600.0);
    expect(t.reimbursements, closeTo(57.7, 1e-9));
    expect(t.nett, closeTo(161.01, 1e-9));
  });

  test('hero label follows sign and selection', () {
    expect(summaryHeroLabel(selection: const MonthSelection('2025-11'), nett: 192.5, monthCount: 2), 'Saved in November');
    expect(summaryHeroLabel(selection: const MonthSelection('2025-10'), nett: -31.49, monthCount: 2), 'Overspent in October');
    expect(summaryHeroLabel(selection: const AllSelection(), nett: 161.01, monthCount: 2), 'Saved across 2 months');
    expect(summaryHeroLabel(selection: const AllSelection(), nett: -5, monthCount: 1), 'Overspent across 1 month');
  });
}
