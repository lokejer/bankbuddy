import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/heatmap.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/hero_block.dart';
import '../widgets/list_row.dart';
import '../widgets/stat_row.dart';
import '../widgets/tab_page.dart';

class HeatmapScreen extends StatelessWidget {
  const HeatmapScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // the heatmap endpoint takes one month, so all mode fetches each month in parallel
    return AsyncView<List<HeatMonth>>(
      load: () => Future.wait(selection.monthsFrom(months).reversed.map(api.fetchHeatmap)),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<HeatMonth> heat) {
    final stats = HeatStats.from(heat);
    final showMonthNames = selection is AllSelection;
    return TabPage(children: [
      HeroBlock(label: 'Spent', figure: Text(formatMoney(stats.spent), style: AppText.hero)),
      const SizedBox(height: AppSpace.section),
      StatRow(items: [
        StatItem('Income', '+${formatMoney(stats.income)}', color: AppColors.pos),
        StatItem('Peak day', stats.peakDate == null ? '-' : formatDayShort(stats.peakDate!)),
        StatItem('Peak spend', formatSignedMoney(-stats.peakSpend)),
      ]),
      const SizedBox(height: AppSpace.section),
      const _WeekdayRow(),
      for (final m in heat) ...[
        if (showMonthNames)
          Padding(padding: const EdgeInsets.only(top: 16), child: SectionHeader(monthYear(m.month)))
        else
          const SizedBox(height: 6),
        for (final week in m.weeks)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                // one scale for every month so intensities compare across the all view
                Expanded(child: HeatCell(day: week[i], level: heatLevel(week[i].value, stats.peakSpend))),
              ],
            ]),
          ),
      ],
      const SizedBox(height: 12),
      const _HeatLegend(),
    ]);
  }
}

class HeatCell extends StatelessWidget {
  const HeatCell({super.key, required this.day, required this.level});

  final HeatDay day;
  final HeatLevel level;

  static Color fill(HeatLevel level) => switch (level) {
        HeatLevel.income => AppColors.posTint,
        HeatLevel.zero => AppColors.heat[0],
        HeatLevel.l1 => AppColors.heat[1],
        HeatLevel.l2 => AppColors.heat[2],
        HeatLevel.l3 => AppColors.heat[3],
        HeatLevel.l4 => AppColors.heat[4],
      };

  // dark ink on the two brightest steps keeps the day number readable
  static Color ink(HeatLevel level) => switch (level) {
        HeatLevel.income => AppColors.pos,
        HeatLevel.l3 || HeatLevel.l4 => AppColors.onHeat,
        _ => AppColors.text2,
      };

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: day.inMonth
          ? Container(
              padding: const EdgeInsets.fromLTRB(7, 6, 0, 0),
              alignment: Alignment.topLeft,
              decoration: BoxDecoration(color: fill(level), borderRadius: BorderRadius.circular(8)),
              child: Text('${day.date.day}', style: AppText.micro.copyWith(color: ink(level))),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow();

  static const _initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 0; i < 7; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 7),
            child: Text(_initials[i], style: AppText.micro.copyWith(color: AppColors.text3)),
          ),
        ),
      ],
    ]);
  }
}

class _HeatLegend extends StatelessWidget {
  const _HeatLegend();

  static Widget _swatch(Color color) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      );

  @override
  Widget build(BuildContext context) {
    final label = AppText.micro.copyWith(color: AppColors.text3);
    return Row(children: [
      Text('Less', style: label),
      const SizedBox(width: 6),
      for (var i = 1; i <= 4; i++) ...[_swatch(AppColors.heat[i]), const SizedBox(width: 6)],
      Text('More', style: label),
      const Spacer(),
      _swatch(AppColors.posTint),
      const SizedBox(width: 6),
      Text('Income', style: label),
    ]);
  }
}
