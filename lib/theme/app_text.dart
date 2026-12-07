import 'package:flutter/painting.dart';

import 'app_colors.dart';

// one text style per role in the figma type scale
// figure styles use tabular digits so amounts keep the same width as they change
abstract final class AppText {
  static const family = 'Inter';
  static const _tnum = [FontFeature.tabularFigures()];

  static const wordmark = TextStyle(fontFamily: family, fontSize: 28, height: 34 / 28, fontWeight: FontWeight.w600, letterSpacing: -0.8, color: AppColors.text);
  static const hero = TextStyle(fontFamily: family, fontSize: 56, height: 60 / 56, fontWeight: FontWeight.w600, letterSpacing: -2.4, color: AppColors.text, fontFeatures: _tnum);
  static const title = TextStyle(fontFamily: family, fontSize: 24, height: 30 / 24, fontWeight: FontWeight.w600, letterSpacing: -0.6, color: AppColors.text, fontFeatures: _tnum);
  static const label = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, color: AppColors.text2);
  static const section = TextStyle(fontFamily: family, fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500, color: AppColors.text2);
  static const body = TextStyle(fontFamily: family, fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w400, letterSpacing: -0.2, color: AppColors.text);
  static const value = TextStyle(fontFamily: family, fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w500, letterSpacing: -0.2, color: AppColors.text, fontFeatures: _tnum);
  static const caption = TextStyle(fontFamily: family, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400, color: AppColors.text2);
  static const chip = TextStyle(fontFamily: family, fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500, color: AppColors.text, fontFeatures: _tnum);
  static const button = TextStyle(fontFamily: family, fontSize: 16, height: 20 / 16, fontWeight: FontWeight.w600, color: AppColors.onAccent);
  static const link = TextStyle(fontFamily: family, fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w500, color: AppColors.accent);
  static const tip = TextStyle(fontFamily: family, fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500, color: AppColors.onTooltip, fontFeatures: _tnum);
  static const micro = TextStyle(fontFamily: family, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w500, color: AppColors.text2, fontFeatures: _tnum);
  static const tab = TextStyle(fontFamily: family, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w500, color: AppColors.text2);
  static const tabOn = TextStyle(fontFamily: family, fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w600, color: AppColors.text);
}
