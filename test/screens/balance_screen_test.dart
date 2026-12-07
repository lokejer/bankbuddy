import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/balance.dart';
import 'package:estatement_app/screens/balance_screen.dart';
import 'package:estatement_app/widgets/balance_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: BalanceScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows close, delta and stats', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Balance'), findsOneWidget);
    expect(find.text(r'$7,479.80'), findsOneWidget);
    expect(find.text(r'$92.50'), findsOneWidget);
    expect(find.text('this month'), findsOneWidget);
    expect(find.text(r'$7,587.30'), findsOneWidget);
    expect(find.text('Active days'), findsOneWidget);
    expect(find.byType(BalanceChart), findsOneWidget);
  });

  testWidgets('all mode measures since the first month', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$79.80'), findsOneWidget);
    expect(find.text('since Oct'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('scrubbing shows the tooltip for the touched day', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    final origin = tester.getTopLeft(find.byType(BalanceChart));
    final gesture = await tester.startGesture(origin + const Offset(10, 150));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(find.text('Sat, 1 Nov'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('Sat, 1 Nov'), findsNothing);
  });

  test('chart scale pads the range and maps high values to the top', () {
    final candles = [
      Candle(date: DateTime.utc(2025, 11, 1), open: 100, high: 200, low: 100, close: 150, active: true),
    ];
    final s = ChartScale.of(candles);
    expect(s.min, 95);
    expect(s.max, 205);
    expect(s.fraction(205), 0);
    expect(s.fraction(95), 1);
    expect(s.gridValues, hasLength(5));
  });
}
