import 'package:flutter/material.dart';

import '../core/format.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// a dropdown hanging from the switcher, right aligned to it
// resolves to the picked yyyy-mm month or null when the scrim is tapped
Future<String?> showMonthPopover(
  BuildContext context, {
  required Rect anchor,
  required List<String> months,
  required String selected,
  required Widget anchorChild,
}) {
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close month list',
    barrierColor: AppColors.scrim.withValues(alpha: 0.6),
    transitionDuration: Duration.zero,
    pageBuilder: (dialogContext, _, _) {
      final newestFirst = months.reversed.toList();
      final screenWidth = MediaQuery.sizeOf(dialogContext).width;
      return Stack(children: [
        // the switcher is redrawn above the scrim so the menu's source stays lit
        // ignoring pointers lets a tap on it fall through to the barrier and close
        Positioned.fromRect(rect: anchor, child: IgnorePointer(child: anchorChild)),
        Positioned(
          top: anchor.bottom + 8,
          right: screenWidth - anchor.right,
          width: 208,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 6 * 44 + 12),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: [BoxShadow(color: AppColors.scrim.withAlpha(128), offset: const Offset(0, 16), blurRadius: 40)],
              ),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                shrinkWrap: true,
                children: [
                  for (final m in newestFirst) _option(dialogContext, m, m == selected),
                ],
              ),
            ),
          ),
        ),
      ]);
    },
  );
}

Widget _option(BuildContext context, String month, bool isSelected) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => Navigator.of(context).pop(month),
    child: SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 14),
        child: Row(children: [
          Expanded(
            child: Text(
              monthYear(month),
              style: isSelected ? AppText.value : AppText.body.copyWith(color: AppColors.text2),
            ),
          ),
          if (isSelected) const Icon(Icons.check_rounded, size: 18, color: AppColors.accent),
        ]),
      ),
    ),
  );
}
