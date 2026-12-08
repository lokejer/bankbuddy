import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/screens/categories_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/donut_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: CategoriesScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('month mode shows the donut total and ranked rows', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Top categories'), findsOneWidget);
    expect(find.text(r'$594.70'), findsOneWidget);
    expect(find.text('71 transactions'), findsOneWidget);
    expect(find.text('−\$351.45'), findsOneWidget);
    expect(_y(tester, 'Food') < _y(tester, 'Leisure'), isTrue);
    expect(_y(tester, 'Leisure') < _y(tester, 'Drinks'), isTrue);
    final rows = tester.widgetList<CategoryRow>(find.byType(CategoryRow)).toList();
    expect(rows.first.color, AppColors.cat[0]);
    expect(rows.first.fraction, 1.0);
  });

  testWidgets('October necessities uses a singular transaction count', (tester) async {
    await _pump(tester, const MonthSelection('2025-10'));
    final necessities = find.ancestor(of: find.text('Necessities'), matching: find.byType(CategoryRow));
    expect(find.descendant(of: necessities, matching: find.text('1 transaction')), findsOneWidget);
  });

  testWidgets('all mode merges months and re-ranks', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$754.70'), findsOneWidget);
    expect(find.text('87 transactions'), findsOneWidget);
    expect(_y(tester, 'Drinks') < _y(tester, 'Leisure'), isTrue);
  });

  test('donut painter repaints only when values change', () {
    const a = DonutPainter(values: [1, 2], colors: [Color(0xFF000000)]);
    const b = DonutPainter(values: [1, 2], colors: [Color(0xFF000000)]);
    const c = DonutPainter(values: [1, 3], colors: [Color(0xFF000000)]);
    expect(a.shouldRepaint(b), isFalse);
    expect(a.shouldRepaint(c), isTrue);
  });
}
