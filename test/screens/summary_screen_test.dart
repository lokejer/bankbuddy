import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/screens/summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection, {ValueChanged<String>? onSelect, Set<String> fail = const {}}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SummaryScreen(
        api: fakeApi(failPaths: fail),
        selection: selection,
        months: _months,
        onSelectMonth: onSelect ?? (_) {},
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows the saved label, figure and other months', (tester) async {
    String? selected;
    await _pump(tester, const MonthSelection('2025-11'), onSelect: (m) => selected = m);
    expect(find.text('Saved in November'), findsOneWidget);
    expect(find.text(r'$192.50'), findsOneWidget);
    expect(find.text(r'$800.00'), findsOneWidget);
    expect(find.text('−\$650.00'), findsOneWidget);
    expect(find.text('Other months'), findsOneWidget);
    expect(find.text('November'), findsNothing);
    await tester.tap(find.text('October'));
    expect(selected, '2025-10');
  });

  testWidgets('overspent month flips the label', (tester) async {
    await _pump(tester, const MonthSelection('2025-10'));
    expect(find.text('Overspent in October'), findsOneWidget);
    expect(find.text(r'$31.49'), findsWidgets);
  });

  testWidgets('all mode totals every month and lists them newest first', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text('Saved across 2 months'), findsOneWidget);
    expect(find.text(r'$161.01'), findsOneWidget);
    expect(find.text(r'$1,600.00'), findsOneWidget);
    expect(find.text('By month'), findsOneWidget);
    expect(tester.getTopLeft(find.text('November')).dy < tester.getTopLeft(find.text('October')).dy, isTrue);
  });

  testWidgets('errors show retry', (tester) async {
    await _pump(tester, const AllSelection(), fail: {'/summary'});
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
