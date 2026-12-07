import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/app_header.dart';
import 'package:estatement_app/widgets/month_popover.dart';
import 'package:estatement_app/widgets/month_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('header shows wordmark, switcher and add button', (tester) async {
    var added = false;
    await tester.pumpWidget(_host(AppHeader(
      onAdd: () => added = true,
      switcher: MonthSwitcher(monthLabel: 'Nov', allActive: false, onMonthTap: () {}, onAllTap: () {}),
    )));
    expect(find.text('BankBuddy'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-statement')));
    expect(added, isTrue);
  });

  testWidgets('switcher routes taps and highlights the active segment', (tester) async {
    var month = 0;
    var all = 0;
    await tester.pumpWidget(_host(MonthSwitcher(
      monthLabel: 'Nov',
      allActive: true,
      onMonthTap: () => month++,
      onAllTap: () => all++,
    )));
    await tester.tap(find.text('Nov'));
    await tester.tap(find.text('All'));
    expect((month, all), (1, 1));
    expect(tester.widget<Text>(find.text('All')).style!.color, AppColors.onChipSel);
    expect(tester.widget<Text>(find.text('Nov')).style!.color, AppColors.text2);
  });

  testWidgets('popover lists months newest first and returns the pick', (tester) async {
    String? picked = 'unset';
    await tester.pumpWidget(_host(Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          picked = await showMonthPopover(
            context,
            anchor: const Rect.fromLTWH(200, 60, 111, 36),
            months: const ['2025-09', '2025-10', '2025-11'],
            selected: '2025-11',
            anchorChild: const SizedBox(),
          );
        },
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final nov = tester.getTopLeft(find.text('November 2025')).dy;
    final sep = tester.getTopLeft(find.text('September 2025')).dy;
    expect(nov < sep, isTrue);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('October 2025'));
    await tester.pumpAndSettle();
    expect(picked, '2025-10');
  });
}
