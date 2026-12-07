import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/categories.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/async_view.dart';
import '../widgets/donut_chart.dart';
import '../widgets/list_row.dart';
import '../widgets/tab_page.dart';

const _icons = {
  'food': Icons.restaurant_rounded,
  'leisure': Icons.local_activity_outlined,
  'drinks': Icons.local_cafe_outlined,
  'necessities': Icons.shopping_bag_outlined,
};

String _transactionCount(int count) => count == 1 ? '1 transaction' : '$count transactions';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // one request per month, merged in the app because the endpoint takes a single month
    return AsyncView<List<CategoryTotal>>(
      load: () async => mergeCategories(await Future.wait(selection.monthsFrom(months).map(api.fetchCategories))),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<CategoryTotal> items) {
    final total = items.fold(0.0, (a, c) => a + c.amount);
    final count = items.fold(0, (a, c) => a + c.count);
    final largest = items.isEmpty ? 0.0 : items.first.amount;
    return TabPage(children: [
      const Text('Top categories', style: AppText.label),
      const SizedBox(height: 20),
      if (total > 0)
        Center(
          child: DonutChart(
            // zero buckets sort last, so dropping them keeps each colour on its rank
            values: [for (final c in items) if (c.amount > 0) c.amount],
            colors: AppColors.cat,
            center: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(formatMoney(total), style: AppText.title),
              const SizedBox(height: 2),
              Text(_transactionCount(count), style: AppText.caption),
            ]),
          ),
        )
      else
        const Text('No categorised spending yet.', style: AppText.caption),
      const SizedBox(height: 20),
      RowGroup(children: [
        for (var i = 0; i < items.length; i++)
          CategoryRow(
            item: items[i],
            color: AppColors.cat[i.clamp(0, AppColors.cat.length - 1)],
            icon: _icons[items[i].key] ?? Icons.category_outlined,
            fraction: largest == 0 ? 0 : items[i].amount / largest,
          ),
      ]),
    ]);
  }
}

class CategoryRow extends StatelessWidget {
  const CategoryRow({super.key, required this.item, required this.color, required this.icon, required this.fraction});

  final CategoryTotal item;
  final Color color;
  final IconData icon;

  // bar length relative to the largest category on screen
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: AppColors.surface2, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: AppColors.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.label, style: AppText.body),
              Text(_transactionCount(item.count), style: AppText.caption),
            ]),
          ),
          Text(formatSignedMoney(-item.amount), style: AppText.value),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            width: double.infinity,
            child: Stack(children: [
              const Positioned.fill(child: ColoredBox(color: AppColors.surface2)),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraction.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
