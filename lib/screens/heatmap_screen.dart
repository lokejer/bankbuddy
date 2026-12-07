import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/selection.dart';
import '../theme/app_text.dart';
import '../widgets/tab_page.dart';

// stub, replaced in task 11
class HeatmapScreen extends StatelessWidget {
  const HeatmapScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) => const TabPage(children: [Text('Heatmap stub', style: AppText.label)]);
}
