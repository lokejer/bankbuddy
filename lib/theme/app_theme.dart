import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

// layout constants from the spec, shared so every screen lines up on the same grid
abstract final class AppSpace {
  static const gutter = 20.0;
  static const section = 28.0;
  static const rowHeight = 54.0;
  static const radiusButton = 14.0;
  static const tabBarHeight = 64.0;

  static double tabBarBottom(BuildContext context) => math.max(MediaQuery.paddingOf(context).bottom, 16.0);
}

ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: AppText.family,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.neg,
    ),
    // the design has no ink ripples, presses show through state changes instead
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}
