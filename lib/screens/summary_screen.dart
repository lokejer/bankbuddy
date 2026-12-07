import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/summary.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/delta.dart';
import '../widgets/hero_block.dart';
import '../widgets/list_row.dart';
import '../widgets/tab_page.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.api, required this.selection, required this.months, required this.onSelectMonth});

  final ApiClient api;
  final Selection selection;
  final List<String> months;
  final ValueChanged<String> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    return AsyncView<Map<String, MonthSummary>>(load: api.fetchSummary, builder: _content);
  }

  Widget _content(BuildContext context, Map<String, MonthSummary> data) {
    final sel = selection;
    final current = switch (sel) {
      MonthSelection(:final month) => data[month] ?? MonthSummary.zero,
      AllSelection() => MonthSummary.total(data.values),
    };
    final newestFirst = data.keys.toList().reversed.toList();
    // month mode lists the other months to jump to, all mode lists every month
    final listed = sel is MonthSelection ? newestFirst.where((m) => m != sel.month).toList() : newestFirst;

    return TabPage(children: [
      HeroBlock(
        label: summaryHeroLabel(selection: sel, nett: current.nett, monthCount: data.length),
        figure: DeltaAmount(value: current.nett, triangleSize: 24, style: AppText.hero),
      ),
      const SizedBox(height: AppSpace.section),
      RowGroup(children: [
        AppListRow(title: 'Allowance', trailing: Text(formatMoney(current.allowance), style: AppText.value)),
        AppListRow(title: 'Reimbursements', trailing: Text(formatMoney(current.reimbursements), style: AppText.value)),
        AppListRow(title: 'Outgoing', trailing: Text(formatSignedMoney(current.outgoing), style: AppText.value)),
      ]),
      if (listed.isNotEmpty) ...[
        const SizedBox(height: AppSpace.section),
        SectionHeader(sel is MonthSelection ? 'Other months' : 'By month'),
        RowGroup(children: [
          for (final m in listed)
            AppListRow(
              title: monthLong(m),
              trailing: DeltaAmount(value: data[m]!.nett, style: AppText.value),
              onTap: () => onSelectMonth(m),
            ),
        ]),
      ],
    ]);
  }
}
