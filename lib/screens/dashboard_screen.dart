import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config.dart';
import '../widgets/empty_state.dart';
import '../widgets/add_statement_sheet.dart';
import 'summary_screen.dart';
import 'candlestick_screen.dart';
import 'heatmap_screen.dart';
import 'categories_screen.dart';

enum _DashState { loading, empty, error, ready }

class DashboardScreen extends StatefulWidget {
  final String sessionId;
  const DashboardScreen({super.key, required this.sessionId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String? _selectedMonth;
  List<String> _months = [];
  _DashState _state = _DashState.loading;
  int _refreshToken = 0;

  static const _bg = Color(0xFF0D0D0D);
  static const _surface = Color(0xFF1A1A1A);
  static const _border = Color(0xFF2A2A2A);
  static const _orange = Color(0xFFFF6B00);
  static const _textSecondary = Color(0xFF888888);
  static const _textPrimary = Color(0xFFFFFFFF);
  static const _errorRed = Color(0xFFFF3B3B);

  // Nav bar geometry — keep in sync with the Container height/padding
  static const _navBarHeight = 64.0;
  static const _pillWidth = 72.0;
  static const _pillHeight = 46.0;

  static const _tabs = [
    (icon: Icons.grid_view_rounded, label: 'Summary'),
    (icon: Icons.candlestick_chart_rounded, label: 'Balance'),
    (icon: Icons.grid_on_rounded, label: 'Heatmap'),
    (icon: Icons.pie_chart_rounded, label: 'Spending'),
  ];

  static const _monthNames = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _fetchMonths();
  }

  Future<void> _fetchMonths() async {
    setState(() => _state = _DashState.loading);
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/summary?session_id=${widget.sessionId}'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final months = data.keys.toList()..sort();
        setState(() {
          _months = months;
          if (_selectedMonth == null || !_months.contains(_selectedMonth)) {
            _selectedMonth = _months.isNotEmpty ? _months.last : null;
          }
          _state = _months.isEmpty ? _DashState.empty : _DashState.ready;
        });
      } else if (response.statusCode == 404) {
        // No statements uploaded for this session yet — not an error.
        setState(() {
          _months = [];
          _selectedMonth = null;
          _state = _DashState.empty;
        });
      } else {
        setState(() => _state = _DashState.error);
      }
    } catch (_) {
      setState(() => _state = _DashState.error);
    }
  }

  Future<void> _onAddStatement() async {
    final month = await showAddStatementSheet(
      context,
      sessionId: widget.sessionId,
    );
    if (month == null) return;

    await _fetchMonths();
    setState(() {
      _selectedMonth = month;
      _refreshToken++;
    });
  }

  String _formatMonth(String yyyyMm) {
    final parts = yyyyMm.split('-');
    if (parts.length != 2) return yyyyMm;
    final year = parts[0];
    final monthInt = int.tryParse(parts[1]) ?? 0;
    if (monthInt < 1 || monthInt > 12) return yyyyMm;
    return '${_monthNames[monthInt]} $year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          if (_state == _DashState.empty || _state == _DashState.ready)
            _buildHeader(),
          if (_state == _DashState.ready) _buildMonthSwitcher(),
          Expanded(child: _buildBody()),
        ],
      ),
      bottomNavigationBar: _state == _DashState.ready
          ? _buildBottomNav()
          : null,
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case _DashState.loading:
        return const Center(
          child: CircularProgressIndicator(color: _orange),
        );
      case _DashState.empty:
        return DashboardEmptyState(onAdd: _onAddStatement);
      case _DashState.error:
        return _buildErrorState();
      case _DashState.ready:
        final month = _selectedMonth!;
        final tabKey = ValueKey('${month}_$_refreshToken');
        final screens = [
          SummaryScreen(
            key: tabKey,
            sessionId: widget.sessionId,
            month: month,
          ),
          CandlestickScreen(
            key: tabKey,
            sessionId: widget.sessionId,
            month: month,
          ),
          HeatmapScreen(key: tabKey, sessionId: widget.sessionId, month: month),
          CategoriesScreen(
            key: tabKey,
            sessionId: widget.sessionId,
            month: month,
          ),
        ];
        return IndexedStack(index: _selectedIndex, children: screens);
    }
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: _errorRed,
              size: 40,
            ),
            const SizedBox(height: 16),
            const Text(
              "Couldn't load your dashboard",
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 13,
                color: _textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchMonths,
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'BankBuddy',
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            GestureDetector(
              onTap: _onAddStatement,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _orange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _orange.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: _orange),
                    SizedBox(width: 6),
                    Text(
                      'Add Statement',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _orange,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Container(
        height: _navBarHeight,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: const Color(0xFF2A2A2A), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tabWidth = constraints.maxWidth / _tabs.length;

            // Pill left offset: centre the pill within the current tab slot
            final pillLeft =
                _selectedIndex * tabWidth + (tabWidth - _pillWidth) / 2;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Sliding orange background pill
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOutCubic,
                  left: pillLeft,
                  top: (_navBarHeight - _pillHeight) / 2,
                  child: Container(
                    width: _pillWidth,
                    height: _pillHeight,
                    decoration: BoxDecoration(
                      color: _orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),

                // Tab items sit on top of the pill
                Row(
                  children: List.generate(_tabs.length, (i) {
                    final isSelected = _selectedIndex == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedIndex = i),
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          height: _navBarHeight,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Icon(
                                  _tabs[i].icon,
                                  key: ValueKey(isSelected),
                                  color: isSelected
                                      ? _orange
                                      : _textSecondary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 2),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontFamily: 'Lato',
                                  fontSize: 10,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? _orange
                                      : _textSecondary,
                                  letterSpacing: 0.3,
                                ),
                                child: Text(_tabs[i].label),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMonthSwitcher() {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          children: _months.map((m) {
            final isSelected = m == _selectedMonth;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedMonth = m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? _orange : _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? _orange : _border,
                    ),
                  ),
                  child: Text(
                    _formatMonth(m),
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? _textPrimary : _textSecondary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
