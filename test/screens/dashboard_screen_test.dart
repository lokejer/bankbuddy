import 'package:estatement_app/screens/dashboard_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/glass_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ready state defaults to the newest month with the glass bar', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    expect(find.text('BankBuddy'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    expect(find.byType(GlassTabBar), findsOneWidget);
  });

  testWidgets('all toggles on and the month segment brings the month back', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('All')).style!.color, AppColors.onChipSel);
    await tester.tap(find.text('Nov'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Nov')).style!.color, AppColors.onChipSel);
  });

  testWidgets('month segment opens the list and picking switches month', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('Nov'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('October 2025'));
    await tester.pumpAndSettle();
    expect(find.text('Oct'), findsOneWidget);
  });

  testWidgets('404 shows the empty state without a switcher', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi(summaryStatus: 404)));
    expect(find.text('No statements yet'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    expect(find.byKey(const Key('add-statement')), findsOneWidget);
  });

  testWidgets('server error offers retry', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi(summaryStatus: 500)));
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('tab bar switches tabs', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Categories')).style!.color, AppColors.text);
  });
}
