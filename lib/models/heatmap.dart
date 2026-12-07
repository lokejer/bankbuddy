import '../core/format.dart';

enum HeatLevel { income, zero, l1, l2, l3, l4 }

class HeatDay {
  const HeatDay({required this.date, required this.value, required this.inMonth});

  final DateTime date;
  final double value;

  // calendar rows include days from the neighbouring months, those stay blank
  final bool inMonth;
}

class HeatMonth {
  const HeatMonth({required this.month, required this.weeks});

  final String month;
  final List<List<HeatDay>> weeks;

  Iterable<HeatDay> get days => weeks.expand((w) => w).where((d) => d.inMonth);
}

const _weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

HeatMonth parseHeatmap(String month, Map<String, dynamic> json) {
  // the backend only sends weeks with activity, keyed by the week's monday
  // e.g. "2025-10-27/2025-11-02", so map every value onto its real date first
  final byDate = <DateTime, double>{};
  json.forEach((key, value) {
    final monday = parseDay(key.replaceFirst('Week_', '').split('/').first);
    final days = value as Map<String, dynamic>;
    for (var i = 0; i < 7; i++) {
      final v = days[_weekdayNames[i]];
      if (v != null) byDate[monday.add(Duration(days: i))] = (v as num).toDouble();
    }
  });

  final parts = month.split('-').map(int.parse).toList();
  final first = DateTime.utc(parts[0], parts[1], 1);
  final last = DateTime.utc(parts[0], parts[1] + 1, 0);

  // rows start on monday, so step back to the monday on or before the 1st
  var cursor = first.subtract(Duration(days: first.weekday - 1));
  final weeks = <List<HeatDay>>[];
  while (!cursor.isAfter(last)) {
    weeks.add([
      for (var i = 0; i < 7; i++) _dayAt(cursor.add(Duration(days: i)), parts[1], byDate),
    ]);
    cursor = cursor.add(const Duration(days: 7));
  }
  return HeatMonth(month: month, weeks: weeks);
}

HeatDay _dayAt(DateTime date, int month, Map<DateTime, double> byDate) {
  final inMonth = date.month == month;
  return HeatDay(date: date, value: inMonth ? (byDate[date] ?? 0) : 0, inMonth: inMonth);
}

class HeatStats {
  const HeatStats({required this.spent, required this.income, required this.peakSpend, this.peakDate});

  final double spent;
  final double income;
  final double peakSpend;
  final DateTime? peakDate;

  factory HeatStats.from(Iterable<HeatMonth> months) {
    var spent = 0.0;
    var income = 0.0;
    var peak = 0.0;
    DateTime? peakDate;
    for (final d in months.expand((m) => m.days)) {
      if (d.value < 0) {
        spent += -d.value;
        if (-d.value > peak) {
          peak = -d.value;
          peakDate = d.date;
        }
      } else {
        income += d.value;
      }
    }
    return HeatStats(spent: spent, income: income, peakSpend: peak, peakDate: peakDate);
  }
}

// intensity is relative to the biggest spend on screen so every view uses its full range
HeatLevel heatLevel(double value, double peakSpend) {
  if (value > 0) return HeatLevel.income;
  if (value == 0 || peakSpend <= 0) return HeatLevel.zero;
  final share = -value / peakSpend;
  if (share <= 0.25) return HeatLevel.l1;
  if (share <= 0.5) return HeatLevel.l2;
  if (share <= 0.75) return HeatLevel.l3;
  return HeatLevel.l4;
}
