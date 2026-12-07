import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

class GlassTabItem {
  const GlassTabItem(this.label, this.icon);

  final String label;
  final IconData icon;
}

const dashboardTabs = [
  GlassTabItem('Summary', Icons.home_outlined),
  GlassTabItem('Balance', Icons.candlestick_chart_outlined),
  GlassTabItem('Heatmap', Icons.grid_view_outlined),
  GlassTabItem('Categories', Icons.pie_chart_outline),
];

// a floating frosted capsule, the content scrolls underneath and shows through the blur
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({super.key, required this.items, required this.index, required this.onChanged});

  final List<GlassTabItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  static const _radius = BorderRadius.all(Radius.circular(32));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [BoxShadow(color: AppColors.glassShadow, offset: Offset(0, 12), blurRadius: 32)],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          // figma's 24px background blur is roughly a gaussian sigma of 12
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: CustomPaint(
            foregroundPainter: const _GlassStrokePainter(),
            child: Container(
              height: AppSpace.tabBarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                // light falls on the top edge, so the fill fades from 14% to 5% white
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.glassFillTop, AppColors.glassFillBottom],
                ),
              ),
              child: Row(children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(child: _GlassTab(item: items[i], active: i == index, onTap: () => onChanged(i))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassTab extends StatelessWidget {
  const _GlassTab({required this.item, required this.active, required this.onTap});

  final GlassTabItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          decoration: active
              ? const BoxDecoration(color: AppColors.glassLozenge, borderRadius: BorderRadius.all(Radius.circular(26)))
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 22, color: active ? AppColors.accent : AppColors.text2),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: active ? AppText.tabOn : AppText.tab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// a 1px rim that fades from 32% to 6% white sells the edge of the glass
class _GlassStrokePainter extends CustomPainter {
  const _GlassStrokePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.glassRimTop, AppColors.glassRimBottom],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(31.5)), paint);
  }

  @override
  bool shouldRepaint(_GlassStrokePainter oldDelegate) => false;
}
