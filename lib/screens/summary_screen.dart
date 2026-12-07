import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/selection.dart';
import '../theme/app_text.dart';
import '../widgets/tab_page.dart';

// stub, replaced in task 9
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.api, required this.selection, required this.months, required this.onSelectMonth});

  final ApiClient api;
  final Selection selection;
  final List<String> months;
  final ValueChanged<String> onSelectMonth;

  @override
  Widget build(BuildContext context) => const TabPage(children: [Text('Summary stub', style: AppText.label)]);
}
