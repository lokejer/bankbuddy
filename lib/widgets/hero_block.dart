import 'package:flutter/material.dart';

import '../theme/app_text.dart';

// the one hero figure per screen with its short factual label
class HeroBlock extends StatelessWidget {
  const HeroBlock({super.key, required this.label, required this.figure, this.footer});

  final String label;
  final Widget figure;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: figure),
        if (footer != null) ...[const SizedBox(height: 6), footer!],
      ],
    );
  }
}
