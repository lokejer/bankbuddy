import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// every tab scrolls the same way, with room at the bottom for the floating tab bar
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.gutter,
        8,
        AppSpace.gutter,
        AppSpace.tabBarBottom(context) + AppSpace.tabBarHeight + 30,
      ),
      children: children,
    );
  }
}
