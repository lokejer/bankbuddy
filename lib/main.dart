import 'package:flutter/material.dart';

import 'config.dart';
import 'core/api_client.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.api});

  // tests pass a fake client, the real app builds one from the dart-define values in config.dart
  final ApiClient? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BankBuddy',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: DashboardScreen(api: api ?? ApiClient(baseUrl: baseUrl, sessionId: sessionId)),
    );
  }
}
