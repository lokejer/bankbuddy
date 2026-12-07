// what the month switcher points at
// a sealed class lets the compiler check that every screen handles both cases
sealed class Selection {
  const Selection();

  // stable text for widget keys so changing the selection rebuilds each tab
  String get key;

  // the months a tab should load for this selection
  List<String> monthsFrom(List<String> available);
}

final class MonthSelection extends Selection {
  const MonthSelection(this.month);

  final String month;

  @override
  String get key => month;

  @override
  List<String> monthsFrom(List<String> available) => [month];

  @override
  bool operator ==(Object other) => other is MonthSelection && other.month == month;

  @override
  int get hashCode => month.hashCode;
}

final class AllSelection extends Selection {
  const AllSelection();

  @override
  String get key => 'all';

  @override
  List<String> monthsFrom(List<String> available) => List.of(available);

  @override
  bool operator ==(Object other) => other is AllSelection;

  @override
  int get hashCode => 0;
}
