import 'dart:async';

import 'package:estatement_app/core/api_client.dart';
import 'package:estatement_app/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows placeholder then data', (tester) async {
    final done = Completer<String>();
    await tester.pumpWidget(_host(AsyncView<String>(load: () => done.future, builder: (_, s) => Text(s))));
    expect(find.byKey(const Key('loading-placeholder')), findsOneWidget);
    done.complete('hello');
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('shows error message and retries', (tester) async {
    var calls = 0;
    Future<String> load() async {
      calls++;
      if (calls == 1) throw const ApiException('boom', statusCode: 500);
      return 'ok';
    }

    await tester.pumpWidget(_host(AsyncView<String>(load: load, builder: (_, s) => Text(s))));
    await tester.pumpAndSettle();
    expect(find.text('boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('ok'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('non api errors get the generic message', (tester) async {
    await tester.pumpWidget(_host(AsyncView<String>(load: () async => throw StateError('x'), builder: (_, s) => Text(s))));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load this view."), findsOneWidget);
  });
}
