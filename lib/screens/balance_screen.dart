import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/balance.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/balance_chart.dart';
import '../widgets/delta.dart';
import '../widgets/hero_block.dart';
import '../widgets/stat_row.dart';
import '../widgets/tab_page.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // the candlestick endpoint already accepts several months, so all mode is one request
    return AsyncView<List<Candle>>(
      load: () => api.fetchCandles(selection.monthsFrom(months)),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<Candle> candles) {
    if (candles.isEmpty) {
      return const TabPage(children: [Text('No balance data for this period.', style: AppText.caption)]);
    }
    final stats = BalanceStats.from(candles);
    final scope = switch (selection) {
      MonthSelection() => 'this month',
      AllSelection() => 'since ${monthShort(months.first)}',
    };
    return TabPage(children: [
      HeroBlock(
        label: 'Balance',
        figure: Text(formatMoney(stats.close), style: AppText.hero),
        footer: DeltaAmount(value: stats.delta, triangleSize: 10, style: AppText.chip, colorAmount: true, suffix: scope),
      ),
      const SizedBox(height: AppSpace.section),
      BalanceChart(candles: candles),
      const SizedBox(height: AppSpace.section),
      StatRow(items: [
        StatItem('High', formatMoney(stats.high)),
        StatItem('Low', formatMoney(stats.low)),
        StatItem('Active days', '${stats.activeDays}'),
      ]),
    ]);
  }
}
