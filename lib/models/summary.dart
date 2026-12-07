import '../core/format.dart';
import '../core/selection.dart';

class MonthSummary {
  const MonthSummary({
    required this.allowance,
    required this.reimbursements,
    required this.outgoing,
    required this.nett,
  });

  static const zero = MonthSummary(allowance: 0, reimbursements: 0, outgoing: 0, nett: 0);

  final double allowance;
  final double reimbursements;
  final double outgoing;
  final double nett;

  factory MonthSummary.fromJson(Map<String, dynamic> json) {
    double read(String key) => (json[key] as num).toDouble();
    return MonthSummary(
      allowance: read('allowance'),
      reimbursements: read('reimbursements'),
      outgoing: read('outgoing'),
      nett: read('nett_cashflow'),
    );
  }

  // the all view is every month added together
  static MonthSummary total(Iterable<MonthSummary> months) {
    return months.fold(
      zero,
      (a, b) => MonthSummary(
        allowance: a.allowance + b.allowance,
        reimbursements: a.reimbursements + b.reimbursements,
        outgoing: a.outgoing + b.outgoing,
        nett: a.nett + b.nett,
      ),
    );
  }
}

// keys are yyyy-mm so sorting the strings also sorts by date
Map<String, MonthSummary> parseSummary(Map<String, dynamic> json) {
  final keys = json.keys.toList()..sort();
  return {for (final k in keys) k: MonthSummary.fromJson(json[k] as Map<String, dynamic>)};
}

// the label carries the meaning so the figure never needs a badge
String summaryHeroLabel({required Selection selection, required double nett, required int monthCount}) {
  final verb = nett >= 0 ? 'Saved' : 'Overspent';
  return switch (selection) {
    MonthSelection(:final month) => '$verb in ${monthLong(month)}',
    AllSelection() => '$verb across $monthCount ${monthCount == 1 ? 'month' : 'months'}',
  };
}
