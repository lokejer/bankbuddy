import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/heatmap.dart';
import 'package:estatement_app/screens/heatmap_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  tester.view.physicalSize = const Size(390 * 3, 2000 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: HeatmapScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows spend, stats and coloured cells', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Spent'), findsOneWidget);
    expect(find.text(r'$195.00'), findsOneWidget);
    expect(find.text(r'+$800.00'), findsOneWidget);
    expect(find.text('Mon 3 Nov'), findsOneWidget);
    expect(find.text('−\$120.00'), findsOneWidget);

    final cells = tester.widgetList<HeatCell>(find.byType(HeatCell)).where((c) => c.day.inMonth).toList();
    expect(cells, hasLength(30));
    final third = cells.firstWhere((c) => c.day.date.day == 3);
    expect(third.level, HeatLevel.l4);
    final second = cells.firstWhere((c) => c.day.date.day == 2);
    expect(second.level, HeatLevel.income);
    expect(HeatCell.fill(HeatLevel.income), AppColors.posTint);
    expect(find.text('Less'), findsOneWidget);
    expect(find.text('Income'), findsNWidgets(2));
  });

  testWidgets('all mode stacks months newest first under their names', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$255.00'), findsOneWidget);
    final nov = tester.getTopLeft(find.text('November 2025')).dy;
    final oct = tester.getTopLeft(find.text('October 2025')).dy;
    expect(nov < oct, isTrue);
  });
}
