import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/theme/app_text.dart';
import 'package:estatement_app/widgets/delta.dart';
import 'package:estatement_app/widgets/hero_block.dart';
import 'package:estatement_app/widgets/list_row.dart';
import 'package:estatement_app/widgets/primary_button.dart';
import 'package:estatement_app/widgets/stat_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

TrianglePainter _triangle(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is TrianglePainter)).painter!
        as TrianglePainter;

void main() {
  testWidgets('delta shows an up triangle and the absolute amount', (tester) async {
    await tester.pumpWidget(_host(const DeltaAmount(value: 192.5, style: AppText.value)));
    expect(find.text(r'$192.50'), findsOneWidget);
    expect(_triangle(tester).up, isTrue);
    expect(_triangle(tester).color, AppColors.pos);
  });

  testWidgets('delta flips for negatives and can tint the figure', (tester) async {
    await tester.pumpWidget(_host(const DeltaAmount(value: -31.49, style: AppText.value, colorAmount: true, suffix: 'this month')));
    expect(find.text(r'$31.49'), findsOneWidget);
    expect(find.text('this month'), findsOneWidget);
    expect(_triangle(tester).up, isFalse);
    expect(tester.widget<Text>(find.text(r'$31.49')).style!.color, AppColors.neg);
  });

  testWidgets('row group puts dividers only between rows and rows can be tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_host(RowGroup(children: [
      const AppListRow(title: 'Allowance', trailing: Text(r'$800.00')),
      AppListRow(title: 'October', onTap: () => tapped = true),
    ])));
    expect(find.byType(Divider), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('October'));
    expect(tapped, isTrue);
  });

  testWidgets('hero block and stat row render their text', (tester) async {
    await tester.pumpWidget(_host(Column(children: [
      const HeroBlock(label: 'Balance', figure: Text(r'$7,579.80')),
      const StatRow(items: [StatItem('High', r'$8,174.90'), StatItem('Low', r'$7,374.90'), StatItem('Active days', '24')]),
    ])));
    for (final t in ['Balance', r'$7,579.80', 'High', 'Low', 'Active days', '24']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('primary button is dimmed when disabled', (tester) async {
    await tester.pumpWidget(_host(const PrimaryButton(label: 'Upload', onPressed: null)));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
  });
}
