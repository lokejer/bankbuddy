import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

// the orange accent is reserved for actions, this is the only filled button
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.busy = false, this.expand = false});

  final String label;
  final VoidCallback? onPressed;

  // while busy the label becomes a spinner and the width stays put
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: GestureDetector(
        onTap: busy ? null : onPressed,
        child: Container(
          height: 52,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(AppSpace.radiusButton),
          ),
          child: Center(
            widthFactor: expand ? null : 1,
            child: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onAccent),
                  )
                : Text(label, style: AppText.button),
          ),
        ),
      ),
    );
  }
}
