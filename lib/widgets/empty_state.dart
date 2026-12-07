import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

// shown when the session has no statements yet (http 404 from /summary)
class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.accentTint, shape: BoxShape.circle),
              child: const Icon(Icons.description_outlined, size: 32, color: AppColors.accent),
            ),
            const SizedBox(height: 24),
            const Text('No statements yet', style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Add a UOB eStatement to see your cashflow, balance and spending.',
              style: AppText.body.copyWith(color: AppColors.text2),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Add statement', onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}
