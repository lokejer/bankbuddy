import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/add_statement_sheet.dart';
import '../widgets/app_header.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_tab_bar.dart';
import '../widgets/month_popover.dart';
import '../widgets/month_switcher.dart';
import '../widgets/view_states.dart';
import 'balance_screen.dart';
import 'categories_screen.dart';
import 'heatmap_screen.dart';
import 'summary_screen.dart';

enum _DashState { loading, empty, error, ready }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.api});

  final ApiClient api;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _switcherKey = GlobalKey();

  _DashState _state = _DashState.loading;
  List<String> _months = [];

  // the month is remembered while all is active so the month segment can return to it
  String? _month;
  bool _allMode = false;
  int _tabIndex = 0;

  // bumped after every upload so tabs refetch even when the selection text is unchanged
  int _refreshToken = 0;

  Selection get _selection => _allMode ? const AllSelection() : MonthSelection(_month!);

  @override
  void initState() {
    super.initState();
    _fetchMonths();
  }

  Future<void> _fetchMonths() async {
    setState(() => _state = _DashState.loading);
    try {
      final summary = await widget.api.fetchSummary();
      if (!mounted) return;
      setState(() {
        _months = summary.keys.toList();
        // default to the newest month and drop a remembered month that no longer exists
        if (_month == null || !_months.contains(_month)) {
          _month = _months.isEmpty ? null : _months.last;
        }
        _state = _months.isEmpty ? _DashState.empty : _DashState.ready;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        // a 404 means the session has no statements yet, which is the empty state and not an error
        if (e.statusCode == 404) {
          _months = [];
          _month = null;
          _state = _DashState.empty;
        } else {
          _state = _DashState.error;
        }
      });
    } catch (_) {
      if (mounted) setState(() => _state = _DashState.error);
    }
  }

  Future<void> _onAddStatement() async {
    final month = await showAddStatementSheet(context, api: widget.api);
    if (month == null || !mounted) return;
    await _fetchMonths();
    if (!mounted) return;
    setState(() {
      if (_months.contains(month)) _month = month;
      _allMode = false;
      _refreshToken++;
    });
  }

  void _selectMonth(String month) {
    setState(() {
      _month = month;
      _allMode = false;
    });
  }

  Future<void> _onMonthTap() async {
    // from all, the month segment just switches back, the list only opens in month mode
    if (_allMode) {
      setState(() => _allMode = false);
      return;
    }
    final box = _switcherKey.currentContext!.findRenderObject()! as RenderBox;
    final anchor = box.localToGlobal(Offset.zero) & box.size;
    final picked = await showMonthPopover(
      context,
      anchor: anchor,
      months: _months,
      selected: _month!,
      anchorChild: _switcher(open: true),
    );
    if (picked != null && mounted) _selectMonth(picked);
  }

  Widget _switcher({bool open = false}) {
    return MonthSwitcher(
      monthLabel: monthShort(_month!),
      allActive: _allMode,
      open: open,
      onMonthTap: _onMonthTap,
      onAllTap: () => setState(() => _allMode = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showHeader = _state == _DashState.empty || _state == _DashState.ready;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(children: [
        SafeArea(
          bottom: false,
          child: Column(children: [
            if (showHeader)
              AppHeader(
                onAdd: _onAddStatement,
                switcher: _state == _DashState.ready
                    ? KeyedSubtree(key: _switcherKey, child: _switcher())
                    : null,
              ),
            Expanded(child: _body()),
          ]),
        ),
        if (_state == _DashState.ready)
          Positioned(
            left: 16,
            right: 16,
            bottom: AppSpace.tabBarBottom(context),
            child: GlassTabBar(
              items: dashboardTabs,
              index: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
            ),
          ),
      ]),
    );
  }

  Widget _body() {
    switch (_state) {
      case _DashState.loading:
        return const LoadingPlaceholder();
      case _DashState.empty:
        return DashboardEmptyState(onAdd: _onAddStatement);
      case _DashState.error:
        return ErrorRetry(
          message: "Couldn't load your dashboard. Check your connection and try again.",
          onRetry: _fetchMonths,
        );
      case _DashState.ready:
        final selection = _selection;
        // each tab gets its own key, siblings in one stack must not share a key
        String key(String tab) => '${tab}_${selection.key}_$_refreshToken';
        return IndexedStack(index: _tabIndex, children: [
          SummaryScreen(
            key: ValueKey(key('summary')),
            api: widget.api,
            selection: selection,
            months: _months,
            onSelectMonth: _selectMonth,
          ),
          BalanceScreen(key: ValueKey(key('balance')), api: widget.api, selection: selection, months: _months),
          HeatmapScreen(key: ValueKey(key('heatmap')), api: widget.api, selection: selection, months: _months),
          CategoriesScreen(key: ValueKey(key('categories')), api: widget.api, selection: selection, months: _months),
        ]);
    }
  }
}
