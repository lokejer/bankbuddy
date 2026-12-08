import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

// wordmark left, every action top right, the header never moves between tabs
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.onAdd, this.switcher});

  final VoidCallback onAdd;

  // hidden on the empty state where there are no months to switch
  final Widget? switcher;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 8, AppSpace.gutter, 12),
      child: Row(children: [
        const Expanded(child: Text('BankBuddy', style: AppText.wordmark)),
        if (switcher != null) ...[switcher!, const SizedBox(width: 8)],
        Semantics(
          button: true,
          label: 'Add statement',
          child: GestureDetector(
            key: const Key('add-statement'),
            onTap: onAdd,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, size: 20, color: AppColors.onAccent),
            ),
          ),
        ),
      ]),
    );
  }
}
