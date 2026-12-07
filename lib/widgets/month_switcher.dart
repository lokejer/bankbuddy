import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// one control for the whole month choice, so the month list can grow without crowding the header
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.monthLabel,
    required this.allActive,
    required this.onMonthTap,
    required this.onAllTap,
    this.open = false,
  });

  final String monthLabel;
  final bool allActive;
  final VoidCallback onMonthTap;
  final VoidCallback onAllTap;

  // flips the chevron while the month list is showing
  final bool open;

  @override
  Widget build(BuildContext context) {
    final monthColor = allActive ? AppColors.text2 : AppColors.onChipSel;
    final allColor = allActive ? AppColors.onChipSel : AppColors.text2;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _segment(
          active: !allActive,
          onTap: onMonthTap,
          padding: const EdgeInsets.only(left: 12, right: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(monthLabel, style: AppText.chip.copyWith(color: monthColor)),
            const SizedBox(width: 3),
            Icon(
              open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: monthColor,
            ),
          ]),
        ),
        _segment(
          active: allActive,
          onTap: onAllTap,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('All', style: AppText.chip.copyWith(color: allColor)),
        ),
      ]),
    );
  }

  Widget _segment({
    required bool active,
    required VoidCallback onTap,
    required EdgeInsets padding,
    required Widget child,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 30,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.chipSel : null,
          borderRadius: BorderRadius.circular(15),
        ),
        child: child,
      ),
    );
  }
}
