import 'package:flutter/painting.dart';

// single source of truth for every colour in the app
// names match the figma "dark" variables so design and code stay in sync
abstract final class AppColors {
  static const bg = Color(0xFF0D0D0D);
  static const surface = Color(0xFF171717);
  static const surface2 = Color(0xFF242424);
  static const border = Color(0xFF2A2A2A);
  static const text = Color(0xFFF5F2EF);
  static const text2 = Color(0xFF9B9590);
  static const text3 = Color(0xFF6E6964);
  static const accent = Color(0xFFFF6B00);
  static const onAccent = Color(0xFF140A03);
  static const accentTint = Color(0xFF3A1E0A);
  static const pos = Color(0xFF3DD68C);
  static const posTint = Color(0xFF0F2E1F);
  static const neg = Color(0xFFFF6B5E);
  static const up = Color(0xFF2ECC85);
  static const down = Color(0xFFFF5A4E);
  static const neutral = Color(0xFF4A4644);
  // heat0 is a day with no spend, heat1 to heat4 step up in intensity
  static const heat = [
    Color(0xFF1A1A1A),
    Color(0xFF3A2312),
    Color(0xFF7A3A0F),
    Color(0xFFC2560A),
    Color(0xFFFF6B00),
  ];
  static const onHeat = Color(0xFF0D0D0D);
  // one hue stepping lighter keeps the single accent rule while ranking categories
  static const cat = [
    Color(0xFFFF6B00),
    Color(0xFFFF9548),
    Color(0xFFFFBF8F),
    Color(0xFFFFE6D3),
  ];
  static const chipSel = Color(0xFFF5F2EF);
  static const onChipSel = Color(0xFF0D0D0D);
  static const tooltip = Color(0xFF242424);
  static const onTooltip = Color(0xFFF5F2EF);
  static const onTooltip2 = Color(0xFF9B9590);
  static const scrim = Color(0xFF000000);

  // the brighter top fill catches the light
  static const glassFillTop = Color(0x24FFFFFF);
  // the faint bottom fill lets content show through
  static const glassFillBottom = Color(0x0DFFFFFF);
  // the top rim defines the lit edge
  static const glassRimTop = Color(0x52FFFFFF);
  // the bottom rim recedes into the background
  static const glassRimBottom = Color(0x0FFFFFFF);
  // the lozenge marks the active tab
  static const glassLozenge = Color(0x1FFFFFFF);
  // the shadow separates the bar from scrolling content
  static const glassShadow = Color(0x73000000);
}
