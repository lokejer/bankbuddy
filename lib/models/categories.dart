const _labels = {
  'food': 'Food',
  'leisure': 'Leisure',
  'drinks': 'Drinks',
  'necessities': 'Necessities',
};

class CategoryTotal {
  const CategoryTotal({required this.key, required this.amount, required this.count});

  final String key;

  // stored as a positive number, screens add the minus sign when printing spend
  final double amount;
  final int count;

  String get label => _labels[key] ?? key;
}

List<CategoryTotal> parseCategories(Map<String, dynamic> json) {
  return [
    for (final e in json.entries)
      CategoryTotal(
        key: e.key,
        amount: ((e.value as Map<String, dynamic>)['amount'] as num).toDouble().abs(),
        count: ((e.value as Map<String, dynamic>)['count'] as num).toInt(),
      ),
  ];
}

// rank order drives both the row order and the donut colours
List<CategoryTotal> mergeCategories(Iterable<List<CategoryTotal>> months) {
  final amounts = <String, double>{};
  final counts = <String, int>{};
  for (final c in months.expand((m) => m)) {
    amounts[c.key] = (amounts[c.key] ?? 0) + c.amount;
    counts[c.key] = (counts[c.key] ?? 0) + c.count;
  }
  final merged = [
    for (final k in amounts.keys) CategoryTotal(key: k, amount: amounts[k]!, count: counts[k]!),
  ];
  merged.sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.label.compareTo(b.label);
  });
  return merged;
}
