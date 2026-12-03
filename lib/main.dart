import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';

// Values injected at build time via --dart-define
// Fallbacks are empty strings so the app fails loudly if not provided
const String baseUrl = String.fromEnvironment('BASE_URL');
const String sessionId = String.fromEnvironment('SESSION_ID');

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BankBuddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Lato'),
      home: const DashboardScreen(sessionId: sessionId),
    );
  }
}
