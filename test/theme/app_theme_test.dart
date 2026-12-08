import 'dart:ui';

import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/theme/app_text.dart';
import 'package:estatement_app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('figure styles use tabular digits', () {
    for (final style in [AppText.hero, AppText.value, AppText.title, AppText.tip, AppText.micro]) {
      expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
    }
  });

  test('wordmark and hero match the spec type scale', () {
    expect(AppText.wordmark.fontSize, 28);
    expect(AppText.wordmark.letterSpacing, -0.8);
    expect(AppText.hero.fontSize, 56);
    expect(AppText.hero.fontWeight, FontWeight.w600);
    expect(AppText.body.fontFamily, 'Inter');
  });

  test('theme uses the dark canvas and inter', () {
    final theme = buildAppTheme();
    expect(theme.scaffoldBackgroundColor, AppColors.bg);
    expect(theme.colorScheme.primary, AppColors.accent);
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Inter');
  });

  test('ramps have the expected lengths', () {
    expect(AppColors.heat, hasLength(5));
    expect(AppColors.cat, hasLength(4));
  });
}
