import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class StatItem {
  const StatItem(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;
}

// three supporting figures under a hero, split by thin vertical rules
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.items});

  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Container(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 16),
              decoration: i == 0
                  ? null
                  : const BoxDecoration(border: Border(left: BorderSide(color: AppColors.border))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(items[i].label, style: AppText.caption),
                  const SizedBox(height: 4),
                  Text(items[i].value, style: AppText.value.copyWith(color: items[i].color)),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}
