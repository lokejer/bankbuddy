import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'tab_page.dart';

// static blocks sit where the real content lands so nothing jumps when data arrives
class LoadingPlaceholder extends StatelessWidget {
  const LoadingPlaceholder({super.key = const Key('loading-placeholder')});

  static Widget _block(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(6)),
      );

  @override
  Widget build(BuildContext context) {
    return TabPage(children: [
      Align(alignment: Alignment.centerLeft, child: _block(96, 14)),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerLeft, child: _block(220, 52)),
      const SizedBox(height: 28),
      for (var i = 0; i < 3; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 19),
          child: Row(children: [_block(120, 16), const Spacer(), _block(72, 16)]),
        ),
    ]);
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return TabPage(children: [
      Text(message, style: AppText.caption),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(onTap: onRetry, child: const Text('Retry', style: AppText.link)),
      ),
    ]);
  }
}
