import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/selection.dart';
import '../theme/app_text.dart';
import '../widgets/tab_page.dart';

// stub, replaced in task 12
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) => const TabPage(children: [Text('Categories stub', style: AppText.label)]);
}
