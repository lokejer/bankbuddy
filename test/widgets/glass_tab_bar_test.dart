import 'dart:ui';

import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/glass_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders four tabs over a background blur and reports taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 358,
            child: GlassTabBar(items: dashboardTabs, index: 0, onChanged: (i) => tapped = i),
          ),
        ),
      ),
    ));
    for (final label in ['Summary', 'Balance', 'Heatmap', 'Categories']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(BackdropFilter), findsOneWidget);
    final blur = tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter;
    expect(blur, ImageFilter.blur(sigmaX: 12, sigmaY: 12));
    expect(tester.widget<Text>(find.text('Summary')).style!.color, AppColors.text);
    expect(tester.widget<Text>(find.text('Balance')).style!.color, AppColors.text2);
    await tester.tap(find.text('Heatmap'));
    expect(tapped, 2);
  });
}
