# Premium Fintech Dark Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the BankBuddy Flutter frontend in the approved Premium Fintech Dark design: shared theme, month/All switcher, glass tab bar, and four redesigned tabs with an All-months mode.

**Architecture:** A thin foundation layer is built first: theme tokens, formatting helpers, a `Selection` type, an injectable `ApiClient`, pure data models with derivation logic, and shared widgets. Each tab then becomes a small stateless screen that loads through `AsyncView` and composes shared widgets. Phase A (Tasks 1-8) is sequential on `feature/redesign-dark`. Phase B (Tasks 9-12) is four independent screens built in parallel git worktrees. Phase C (Task 13) merges, updates docs and verifies.

**Tech Stack:** Flutter (Dart SDK ^3.11.1), `package:http` (plus `package:http/testing.dart` for `MockClient`), `file_picker`, `flutter_test`. No new pub dependencies.

**Spec:** `docs/superpowers/specs/2026-12-04-premium-fintech-dark-design.md` (read it before starting any task). Figma reference: https://www.figma.com/design/PluZMghsLGEIUrmGqTEE3A page "1 · Premium Fintech Dark".

## Global Constraints

- State management is `setState` / `StatefulWidget` only. No Provider, Riverpod, BLoC or any new pub dependency.
- Every colour comes from `AppColors`, every text style from `AppText`. No hex literals or `fontFamily` strings inside screens or widgets.
- Font is Inter (400, 500, 600) bundled from assets. Lato is removed. Money figures use tabular digits.
- Negative money uses the true minus sign U+2212 (`−`), never a hyphen.
- Code comments are lowercase, explain the why, and contain no em dashes and no semicolons.
- Motion is deferred: no custom animations, no `Animated*` widgets except what Flutter widgets do by default.
- `flutter analyze` must report **No issues found** at the end of every task.
- Only Task 13 edits `CLAUDE.md` (avoids merge conflicts between parallel worktrees). Keep `CLAUDE.md` at or under 300 lines.
- AGENTS.md: one writing agent per working directory. Phase B tasks each run in their own worktree.
- The backend is not changed.

## File Structure

```
lib/
  main.dart                      # MyApp, theme, builds ApiClient from config (Tasks 1, 8)
  config.dart                    # unchanged dart-define constants
  theme/
    app_colors.dart              # colour tokens (Task 1)
    app_text.dart                # text style roles (Task 1)
    app_theme.dart               # AppSpace constants + buildAppTheme() (Task 1)
  core/
    format.dart                  # money, month, day formatting + parseDay (Task 2)
    selection.dart               # Selection / MonthSelection / AllSelection (Task 2)
    api_client.dart              # ApiClient + ApiException (Task 3)
  models/
    summary.dart                 # MonthSummary, parseSummary, summaryHeroLabel (Task 3)
    balance.dart                 # Candle, parseCandles, BalanceStats (Task 3)
    heatmap.dart                 # HeatDay, HeatMonth, parseHeatmap, HeatStats, heatLevel (Task 3)
    categories.dart              # CategoryTotal, parseCategories, mergeCategories (Task 3)
  widgets/
    async_view.dart              # AsyncView<T> load/loading/error/retry (Task 4)
    view_states.dart             # LoadingPlaceholder, ErrorRetry (Task 4)
    tab_page.dart                # TabPage scroll scaffold with tab bar clearance (Task 4)
    delta.dart                   # DeltaAmount + TrianglePainter (Task 5)
    list_row.dart                # AppListRow, RowGroup, SectionHeader (Task 5)
    hero_block.dart              # HeroBlock (Task 5)
    stat_row.dart                # StatRow + StatItem (Task 5)
    primary_button.dart          # PrimaryButton (Task 5)
    app_header.dart              # AppHeader (Task 6)
    month_switcher.dart          # MonthSwitcher (Task 6)
    month_popover.dart           # showMonthPopover (Task 6)
    glass_tab_bar.dart           # GlassTabBar + dashboardTabs (Task 7)
    empty_state.dart             # DashboardEmptyState restyle (Task 8)
    add_statement_sheet.dart     # sheet restyle, uses ApiClient (Task 8)
    balance_chart.dart           # BalanceChart, CandlePainter, ChartScale (Task 10)
    donut_chart.dart             # DonutChart + DonutPainter (Task 12)
  screens/
    dashboard_screen.dart        # selection state, header, tabs, glass bar (Task 8)
    summary_screen.dart          # Task 9 (stub in Task 8)
    balance_screen.dart          # Task 10 (stub in Task 8, replaces candlestick_screen.dart)
    heatmap_screen.dart          # Task 11 (stub in Task 8)
    categories_screen.dart       # Task 12 (stub in Task 8)
assets/fonts/                    # Inter-Regular/Medium/SemiBold.ttf + OFL.txt (Task 1)
test/
  support/fake_api.dart          # MockClient fixtures shared by all tests (Task 3)
  theme/app_theme_test.dart
  core/format_test.dart, selection_test.dart, api_client_test.dart
  models/summary_test.dart, balance_test.dart, heatmap_test.dart, categories_test.dart
  widgets/*_test.dart
  screens/*_test.dart
  widget_test.dart               # app smoke test (updated Task 8)
```

## Execution Order

```
Phase A (sequential, branch feature/redesign-dark): 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8
Phase B (parallel worktrees off feature/redesign-dark after Task 8): 9, 10, 11, 12
Phase C (feature/redesign-dark): 13
```

---

## Phase A: Foundation

### Task 1: Theme tokens and Inter font

**Files:**
- Create: `lib/theme/app_colors.dart`, `lib/theme/app_text.dart`, `lib/theme/app_theme.dart`
- Create: `assets/fonts/Inter-Regular.ttf`, `assets/fonts/Inter-Medium.ttf`, `assets/fonts/Inter-SemiBold.ttf`, `assets/fonts/OFL.txt`
- Modify: `pubspec.yaml` (flutter section), `lib/main.dart:20`
- Test: `test/theme/app_theme_test.dart`

**Interfaces:**
- Produces: `AppColors.<token>` (static const `Color`, plus `AppColors.heat` and `AppColors.cat` as `List<Color>`), `AppText.<role>` (static const `TextStyle`), `AppText.family`, `AppSpace.gutter|section|rowHeight|radiusButton|tabBarHeight|tabBarClearance` (double), `ThemeData buildAppTheme()`.

- [ ] **Step 1: Write the failing test**

`test/theme/app_theme_test.dart`:
```dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/theme/app_theme_test.dart`
Expected: FAIL, compilation error `Target of URI doesn't exist: 'package:estatement_app/theme/app_colors.dart'`.

- [ ] **Step 3: Add the Inter font files**

Run (Git Bash, repo root):
```bash
mkdir -p .tmp-inter assets/fonts
curl -fL -o .tmp-inter/inter.zip https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip
unzip -l .tmp-inter/inter.zip | grep -E "Inter-(Regular|Medium|SemiBold)\.ttf|LICENSE"
```
Expected: the listing shows `extras/ttf/Inter-Regular.ttf`, `extras/ttf/Inter-Medium.ttf`, `extras/ttf/Inter-SemiBold.ttf` and `LICENSE.txt`. If the paths differ, use the paths printed.
```bash
unzip -j -o .tmp-inter/inter.zip extras/ttf/Inter-Regular.ttf extras/ttf/Inter-Medium.ttf extras/ttf/Inter-SemiBold.ttf -d assets/fonts
unzip -p .tmp-inter/inter.zip LICENSE.txt > assets/fonts/OFL.txt
rm -rf .tmp-inter
ls assets/fonts
```
Expected: `Inter-Medium.ttf  Inter-Regular.ttf  Inter-SemiBold.ttf  OFL.txt`

- [ ] **Step 4: Declare the font in `pubspec.yaml`**

Replace the commented `# To add custom fonts ...` block at the end of the `flutter:` section with:
```yaml
  # inter is the single ui typeface for the premium fintech dark design (sil open font licence, see assets/fonts/OFL.txt)
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
          weight: 400
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
```
Run: `flutter pub get`

- [ ] **Step 5: Write the theme files**

`lib/theme/app_colors.dart`:
```dart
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
}
```

`lib/theme/app_text.dart`:
```dart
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
```

`lib/theme/app_theme.dart`:
```dart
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
  // content scrolls under the floating tab bar, this padding lets the last row clear it
  static const tabBarClearance = 110.0;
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
```

In `lib/main.dart` add `import 'theme/app_theme.dart';` and replace `theme: ThemeData(fontFamily: 'Lato'),` with `theme: buildAppTheme(),`.

- [ ] **Step 6: Run tests and analysis**

Run: `flutter test test/theme/app_theme_test.dart && flutter test test/widget_test.dart && flutter analyze lib/theme lib/main.dart test/theme`
Expected: all tests PASS, analyze reports `No issues found!` for these paths (the old screens still carry their own infos until they are rewritten).

- [ ] **Step 7: Commit**

```bash
git add assets/fonts pubspec.yaml pubspec.lock lib/theme lib/main.dart test/theme
git commit -m "feat: add premium fintech dark theme tokens and bundle inter"
```

---

### Task 2: Formatting helpers and Selection

**Files:**
- Create: `lib/core/format.dart`, `lib/core/selection.dart`
- Test: `test/core/format_test.dart`, `test/core/selection_test.dart`

**Interfaces:**
- Produces:
  - `const String minusSign` (`'−'`)
  - `String formatMoney(double value)` absolute value, `$1,234.50`
  - `String formatSignedMoney(double value)` `−$650.00` for negatives, `$650.00` otherwise
  - `String formatAxisMoney(double value)` rounded, `$7,550`
  - `String monthShort(String yyyyMm)` `Nov`, `String monthLong(String yyyyMm)` `November`, `String monthYear(String yyyyMm)` `November 2025`
  - `String formatDayShort(DateTime d)` `Sat 8 Nov`, `String formatDayTooltip(DateTime d)` `Fri, 14 Nov`, `String formatDayAxis(DateTime d)` `1 Nov`
  - `DateTime parseDay(String text)` UTC date from `yyyy-mm-dd` (extra characters after the first 10 ignored)
  - `sealed class Selection` with `String get key` and `List<String> monthsFrom(List<String> available)`, subclasses `MonthSelection(String month)` and `AllSelection()`

- [ ] **Step 1: Write the failing tests**

`test/core/format_test.dart`:
```dart
import 'package:estatement_app/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatMoney adds thousands separators and two decimals', () {
    expect(formatMoney(192.5), r'$192.50');
    expect(formatMoney(3200), r'$3,200.00');
    expect(formatMoney(-2977.07), r'$2,977.07');
    expect(formatMoney(1234567.891), r'$1,234,567.89');
  });

  test('formatSignedMoney uses a true minus sign', () {
    expect(formatSignedMoney(-650), '−\$650.00');
    expect(formatSignedMoney(42.5), r'$42.50');
    expect(formatSignedMoney(0), r'$0.00');
  });

  test('formatAxisMoney drops cents', () {
    expect(formatAxisMoney(7550.4), r'$7,550');
  });

  test('month names', () {
    expect(monthShort('2025-11'), 'Nov');
    expect(monthLong('2025-09'), 'September');
    expect(monthYear('2026-01'), 'January 2026');
  });

  test('day formats', () {
    final d = DateTime.utc(2025, 11, 8);
    expect(formatDayShort(d), 'Sat 8 Nov');
    expect(formatDayTooltip(DateTime.utc(2025, 11, 14)), 'Fri, 14 Nov');
    expect(formatDayAxis(DateTime.utc(2025, 11, 1)), '1 Nov');
  });

  test('parseDay reads the date part as utc', () {
    expect(parseDay('2025-11-01'), DateTime.utc(2025, 11, 1));
    expect(parseDay('2025-11-01T00:00:00'), DateTime.utc(2025, 11, 1));
  });
}
```

`test/core/selection_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const months = ['2025-10', '2025-11'];

  test('month selection loads only its month', () {
    const s = MonthSelection('2025-11');
    expect(s.monthsFrom(months), ['2025-11']);
    expect(s.key, '2025-11');
  });

  test('all selection loads every month', () {
    const s = AllSelection();
    expect(s.monthsFrom(months), months);
    expect(s.key, 'all');
  });

  test('equality is by value', () {
    expect(const MonthSelection('2025-11'), const MonthSelection('2025-11'));
    expect(const MonthSelection('2025-11') == const MonthSelection('2025-10'), isFalse);
    expect(const AllSelection(), const AllSelection());
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/core`
Expected: FAIL, `Target of URI doesn't exist`.

- [ ] **Step 3: Implement**

`lib/core/format.dart`:
```dart
// shared formatting so every screen prints money and dates the same way

const _shortMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _longMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// a true minus sign has the same width as a digit, a hyphen does not
const minusSign = '−';

String formatMoney(double value) {
  final parts = value.abs().toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '\$$whole.${parts[1]}';
}

String formatSignedMoney(double value) => value < 0 ? '$minusSign${formatMoney(value)}' : formatMoney(value);

// chart axis labels only need whole dollars
String formatAxisMoney(double value) => formatMoney(value.roundToDouble()).replaceFirst('.00', '');

int _monthIndex(String yyyyMm) => int.parse(yyyyMm.split('-')[1]) - 1;

String monthShort(String yyyyMm) => _shortMonths[_monthIndex(yyyyMm)];

String monthLong(String yyyyMm) => _longMonths[_monthIndex(yyyyMm)];

String monthYear(String yyyyMm) => '${monthLong(yyyyMm)} ${yyyyMm.split('-')[0]}';

String formatDayShort(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_shortMonths[d.month - 1]}';

String formatDayTooltip(DateTime d) => '${_weekdays[d.weekday - 1]}, ${d.day} ${_shortMonths[d.month - 1]}';

String formatDayAxis(DateTime d) => '${d.day} ${_shortMonths[d.month - 1]}';

// utc dates avoid daylight saving shifts when adding whole days
DateTime parseDay(String text) {
  final parts = text.substring(0, 10).split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}
```

`lib/core/selection.dart`:
```dart
// what the month switcher points at
// a sealed class lets the compiler check that every screen handles both cases
sealed class Selection {
  const Selection();

  // stable text for widget keys so changing the selection rebuilds each tab
  String get key;

  // the months a tab should load for this selection
  List<String> monthsFrom(List<String> available);
}

final class MonthSelection extends Selection {
  const MonthSelection(this.month);

  final String month;

  @override
  String get key => month;

  @override
  List<String> monthsFrom(List<String> available) => [month];

  @override
  bool operator ==(Object other) => other is MonthSelection && other.month == month;

  @override
  int get hashCode => month.hashCode;
}

final class AllSelection extends Selection {
  const AllSelection();

  @override
  String get key => 'all';

  @override
  List<String> monthsFrom(List<String> available) => List.of(available);

  @override
  bool operator ==(Object other) => other is AllSelection;

  @override
  int get hashCode => 0;
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/core && flutter analyze lib/core test/core`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/core test/core
git commit -m "feat: add money/date formatting and month selection type"
```

---

### Task 3: Models, ApiClient and shared test fixtures

Models and the client are one task because the client's job is returning parsed models. A reviewer can't judge one without the other.

**Files:**
- Create: `lib/models/summary.dart`, `lib/models/balance.dart`, `lib/models/heatmap.dart`, `lib/models/categories.dart`, `lib/core/api_client.dart`
- Create: `test/support/fake_api.dart`
- Test: `test/models/summary_test.dart`, `test/models/balance_test.dart`, `test/models/heatmap_test.dart`, `test/models/categories_test.dart`, `test/core/api_client_test.dart`

**Interfaces:**
- Consumes: `parseDay`, `monthLong`, `Selection` (Task 2)
- Produces:
  - `MonthSummary {allowance, reimbursements, outgoing, nett}` (doubles), `MonthSummary.zero`, `MonthSummary.fromJson(Map<String, dynamic>)`, `static MonthSummary total(Iterable<MonthSummary>)`
  - `Map<String, MonthSummary> parseSummary(Map<String, dynamic>)`: keys sorted oldest first
  - `String summaryHeroLabel({required Selection selection, required double nett, required int monthCount})`
  - `Candle {DateTime date, double open, high, low, close, bool active, bool get isUp}`, `List<Candle> parseCandles(Map<String, dynamic>)`: sorted by date
  - `BalanceStats {close, delta, high, low, int activeDays}`, `BalanceStats.from(List<Candle>)` (non-empty list)
  - `enum HeatLevel { income, zero, l1, l2, l3, l4 }`
  - `HeatDay {DateTime date, double value, bool inMonth}`, `HeatMonth {String month, List<List<HeatDay>> weeks, Iterable<HeatDay> get days}` (in-month days only)
  - `HeatMonth parseHeatmap(String month, Map<String, dynamic>)`
  - `HeatStats {spent, income, peakSpend, DateTime? peakDate}`, `HeatStats.from(Iterable<HeatMonth>)`
  - `HeatLevel heatLevel(double value, double peakSpend)`
  - `CategoryTotal {String key, double amount (positive), int count, String get label}`, `List<CategoryTotal> parseCategories(Map<String, dynamic>)`, `List<CategoryTotal> mergeCategories(Iterable<List<CategoryTotal>>)`: summed, sorted largest first
  - `ApiException {String message, int? statusCode}`
  - `ApiClient({required String baseUrl, required String sessionId, http.Client? client})` with `fetchSummary()`, `fetchCandles(List<String> months)`, `fetchHeatmap(String month)`, `fetchCategories(String month)`, `uploadStatement({required List<int> bytes, required String filename})` returning the month string
  - Test support: `ApiClient fakeApi({int summaryStatus = 200, Set<String> failPaths = const {}})`

- [ ] **Step 1: Write the shared fixtures**

`test/support/fake_api.dart`:
```dart
import 'dart:convert';

import 'package:estatement_app/core/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// two months of realistic data shared by every test
// october is an overspent month so both delta directions get exercised
const summaryFixture = {
  '2025-10': {'allowance': 800.0, 'reimbursements': 15.2, 'outgoing': -846.69, 'nett_cashflow': -31.49},
  '2025-11': {'allowance': 800.0, 'reimbursements': 42.5, 'outgoing': -650.0, 'nett_cashflow': 192.5},
};

const candleFixture = {
  '2025-10': {
    '2025-10-01': {'open': 7400.0, 'high': 7400.0, 'low': 7350.0, 'close': 7360.0, 'has_transactions': true},
    '2025-10-02': {'open': 7360.0, 'high': 7360.0, 'low': 7360.0, 'close': 7360.0, 'has_transactions': false},
  },
  '2025-11': {
    '2025-11-01': {'open': 7387.3, 'high': 7587.3, 'low': 7387.3, 'close': 7508.15, 'has_transactions': true},
    '2025-11-02': {'open': 7508.15, 'high': 7508.15, 'low': 7479.8, 'close': 7479.8, 'has_transactions': true},
  },
};

// 1 nov 2025 is a saturday, 1 oct 2025 is a wednesday
const heatFixture = {
  '2025-10': {
    '2025-09-29/2025-10-05': {'Monday': 0.0, 'Tuesday': 0.0, 'Wednesday': -60.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': 0.0, 'Sunday': 0.0},
  },
  '2025-11': {
    '2025-10-27/2025-11-02': {'Monday': 0.0, 'Tuesday': 0.0, 'Wednesday': 0.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': -45.0, 'Sunday': 800.0},
    '2025-11-03/2025-11-09': {'Monday': -120.0, 'Tuesday': -30.0, 'Wednesday': 0.0, 'Thursday': 0.0, 'Friday': 0.0, 'Saturday': 0.0, 'Sunday': 0.0},
  },
};

const categoryFixture = {
  '2025-10': {
    'food': {'amount': -100.0, 'count': 10},
    'leisure': {'amount': 0.0, 'count': 0},
    'drinks': {'amount': -50.0, 'count': 5},
    'necessities': {'amount': -10.0, 'count': 1},
  },
  '2025-11': {
    'leisure': {'amount': -131.8, 'count': 4},
    'drinks': {'amount': -89.45, 'count': 24},
    'food': {'amount': -351.45, 'count': 40},
    'necessities': {'amount': -22.0, 'count': 3},
  },
};

http.Response _json(Object body) => http.Response(jsonEncode(body), 200);

ApiClient fakeApi({int summaryStatus = 200, Set<String> failPaths = const {}}) {
  final client = MockClient((req) async {
    final path = req.url.path;
    final q = req.url.queryParameters;
    if (failPaths.contains(path)) return http.Response('{"detail":"boom"}', 500);
    switch (path) {
      case '/summary':
        return summaryStatus == 200
            ? _json(summaryFixture)
            : http.Response('{"detail":"no data found for session_id"}', summaryStatus);
      case '/candlestick':
        final months = q['months']!.split(',');
        return _json({for (final m in months) if (candleFixture[m] != null) m: candleFixture[m]});
      case '/heatmap':
        return _json(heatFixture[q['month']] ?? {});
      case '/categories':
        return _json(categoryFixture[q['month']] ?? {});
      case '/upload':
        return _json({'status': 'ok', 'session_id': 's1', 'rows': 12, 'month': '2025-12'});
    }
    return http.Response('not found', 404);
  });
  return ApiClient(baseUrl: 'http://test', sessionId: 's1', client: client);
}
```

- [ ] **Step 2: Write the failing model tests**

`test/models/summary_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final data = parseSummary(summaryFixture);

  test('parses months oldest first', () {
    expect(data.keys, ['2025-10', '2025-11']);
    expect(data['2025-11']!.nett, 192.5);
    expect(data['2025-11']!.outgoing, -650.0);
  });

  test('total sums every field', () {
    final t = MonthSummary.total(data.values);
    expect(t.allowance, 1600.0);
    expect(t.reimbursements, closeTo(57.7, 1e-9));
    expect(t.nett, closeTo(161.01, 1e-9));
  });

  test('hero label follows sign and selection', () {
    expect(summaryHeroLabel(selection: const MonthSelection('2025-11'), nett: 192.5, monthCount: 2), 'Saved in November');
    expect(summaryHeroLabel(selection: const MonthSelection('2025-10'), nett: -31.49, monthCount: 2), 'Overspent in October');
    expect(summaryHeroLabel(selection: const AllSelection(), nett: 161.01, monthCount: 2), 'Saved across 2 months');
    expect(summaryHeroLabel(selection: const AllSelection(), nett: -5, monthCount: 1), 'Overspent across 1 month');
  });
}
```

`test/models/balance_test.dart`:
```dart
import 'package:estatement_app/models/balance.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  test('parses candles across months in date order', () {
    final c = parseCandles(candleFixture);
    expect(c.map((x) => x.date.day), [1, 2, 1, 2]);
    expect(c.first.date, DateTime.utc(2025, 10, 1));
    expect(c[1].active, isFalse);
  });

  test('stats for one month', () {
    final s = BalanceStats.from(parseCandles({'2025-11': candleFixture['2025-11']!}));
    expect(s.close, 7479.8);
    expect(s.delta, closeTo(92.5, 1e-9));
    expect(s.high, 7587.3);
    expect(s.low, 7387.3);
    expect(s.activeDays, 2);
  });

  test('stats across months use first open and last close', () {
    final s = BalanceStats.from(parseCandles(candleFixture));
    expect(s.delta, closeTo(79.8, 1e-9));
    expect(s.low, 7350.0);
    expect(s.activeDays, 3);
  });
}
```

`test/models/heatmap_test.dart`:
```dart
import 'package:estatement_app/models/heatmap.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final nov = parseHeatmap('2025-11', heatFixture['2025-11']!);

  test('builds a monday-first calendar covering the month', () {
    expect(nov.weeks.first.first.date, DateTime.utc(2025, 10, 27));
    expect(nov.weeks.first.first.inMonth, isFalse);
    expect(nov.weeks.last.last.date.isAfter(DateTime.utc(2025, 11, 29)), isTrue);
    expect(nov.days, hasLength(30));
  });

  test('places values on their real dates', () {
    final byDay = {for (final d in nov.days) d.date.day: d.value};
    expect(byDay[1], -45.0);
    expect(byDay[2], 800.0);
    expect(byDay[3], -120.0);
    expect(byDay[20], 0.0);
  });

  test('stats sum spend and income and find the peak', () {
    final s = HeatStats.from([nov]);
    expect(s.spent, 195.0);
    expect(s.income, 800.0);
    expect(s.peakSpend, 120.0);
    expect(s.peakDate, DateTime.utc(2025, 11, 3));
  });

  test('heat levels bucket by share of the peak', () {
    expect(heatLevel(800, 120), HeatLevel.income);
    expect(heatLevel(0, 120), HeatLevel.zero);
    expect(heatLevel(-30, 120), HeatLevel.l1);
    expect(heatLevel(-45, 120), HeatLevel.l2);
    expect(heatLevel(-90, 120), HeatLevel.l3);
    expect(heatLevel(-120, 120), HeatLevel.l4);
    expect(heatLevel(-5, 0), HeatLevel.zero);
  });

  test('accepts the legacy Week_ key prefix', () {
    final m = parseHeatmap('2025-10', {'Week_2025-09-29': heatFixture['2025-10']!['2025-09-29/2025-10-05']!});
    expect(m.days.first.value, -60.0);
  });
}
```

`test/models/categories_test.dart`:
```dart
import 'package:estatement_app/models/categories.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  test('parse stores positive amounts', () {
    final c = parseCategories(categoryFixture['2025-11']!);
    expect(c.firstWhere((x) => x.key == 'food').amount, 351.45);
    expect(c.firstWhere((x) => x.key == 'food').label, 'Food');
  });

  test('merge sums and ranks largest first', () {
    final merged = mergeCategories([
      parseCategories(categoryFixture['2025-10']!),
      parseCategories(categoryFixture['2025-11']!),
    ]);
    expect(merged.map((c) => c.key), ['food', 'drinks', 'leisure', 'necessities']);
    expect(merged.first.amount, closeTo(451.45, 1e-9));
    expect(merged.first.count, 50);
    expect(merged.fold<int>(0, (a, c) => a + c.count), 87);
  });

  test('merge of one month just sorts', () {
    final merged = mergeCategories([parseCategories(categoryFixture['2025-11']!)]);
    expect(merged.map((c) => c.key), ['food', 'leisure', 'drinks', 'necessities']);
  });
}
```

- [ ] **Step 3: Write the failing client test**

`test/core/api_client_test.dart`:
```dart
import 'package:estatement_app/core/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fake_api.dart';

void main() {
  test('fetchSummary parses months', () async {
    final data = await fakeApi().fetchSummary();
    expect(data.keys, ['2025-10', '2025-11']);
  });

  test('404 surfaces as ApiException with the status code', () async {
    expect(
      fakeApi(summaryStatus: 404).fetchSummary(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
    );
  });

  test('error detail text is passed through', () async {
    expect(
      fakeApi(failPaths: {'/heatmap'}).fetchHeatmap('2025-11'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'boom')),
    );
  });

  test('fetchCandles sends every month and session id', () async {
    late Uri seen;
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((req) async {
        seen = req.url;
        return http.Response('{}', 200);
      }),
    );
    await api.fetchCandles(['2025-10', '2025-11']);
    expect(seen.queryParameters['months'], '2025-10,2025-11');
    expect(seen.queryParameters['session_id'], 's1');
  });

  test('connection failures become ApiException', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((_) async => throw Exception('offline')),
    );
    expect(api.fetchSummary(), throwsA(isA<ApiException>()));
  });

  test('upload returns the derived month', () async {
    expect(await fakeApi().uploadStatement(bytes: [1, 2, 3], filename: 'a.pdf'), '2025-12');
  });

  test('upload 422 shows the backend detail verbatim', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      sessionId: 's1',
      client: MockClient((_) async => http.Response('{"detail":"Could not find the statement period."}', 422)),
    );
    expect(
      api.uploadStatement(bytes: [1], filename: 'a.pdf'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'Could not find the statement period.')),
    );
  });
}
```

- [ ] **Step 4: Run tests to verify they fail**

Run: `flutter test test/models test/core/api_client_test.dart`
Expected: FAIL, missing `models/*.dart` and `core/api_client.dart`.

- [ ] **Step 5: Implement the models**

`lib/models/summary.dart`:
```dart
import '../core/format.dart';
import '../core/selection.dart';

class MonthSummary {
  const MonthSummary({
    required this.allowance,
    required this.reimbursements,
    required this.outgoing,
    required this.nett,
  });

  static const zero = MonthSummary(allowance: 0, reimbursements: 0, outgoing: 0, nett: 0);

  final double allowance;
  final double reimbursements;
  final double outgoing;
  final double nett;

  factory MonthSummary.fromJson(Map<String, dynamic> json) {
    double read(String key) => (json[key] as num).toDouble();
    return MonthSummary(
      allowance: read('allowance'),
      reimbursements: read('reimbursements'),
      outgoing: read('outgoing'),
      nett: read('nett_cashflow'),
    );
  }

  // the all view is every month added together
  static MonthSummary total(Iterable<MonthSummary> months) {
    return months.fold(
      zero,
      (a, b) => MonthSummary(
        allowance: a.allowance + b.allowance,
        reimbursements: a.reimbursements + b.reimbursements,
        outgoing: a.outgoing + b.outgoing,
        nett: a.nett + b.nett,
      ),
    );
  }
}

// keys are yyyy-mm so sorting the strings also sorts by date
Map<String, MonthSummary> parseSummary(Map<String, dynamic> json) {
  final keys = json.keys.toList()..sort();
  return {for (final k in keys) k: MonthSummary.fromJson(json[k] as Map<String, dynamic>)};
}

// the label carries the meaning so the figure never needs a badge
String summaryHeroLabel({required Selection selection, required double nett, required int monthCount}) {
  final verb = nett >= 0 ? 'Saved' : 'Overspent';
  return switch (selection) {
    MonthSelection(:final month) => '$verb in ${monthLong(month)}',
    AllSelection() => '$verb across $monthCount ${monthCount == 1 ? 'month' : 'months'}',
  };
}
```

`lib/models/balance.dart`:
```dart
import 'dart:math' as math;

import '../core/format.dart';

class Candle {
  const Candle({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.active,
  });

  final DateTime date;
  final double open;
  final double high;
  final double low;
  final double close;

  // days without transactions are drawn as neutral dashes
  final bool active;

  bool get isUp => close >= open;
}

// the response nests days inside months, flatten it into one date-ordered list
List<Candle> parseCandles(Map<String, dynamic> json) {
  final candles = <Candle>[];
  for (final month in (json.keys.toList()..sort())) {
    final days = json[month] as Map<String, dynamic>;
    for (final day in (days.keys.toList()..sort())) {
      final v = days[day] as Map<String, dynamic>;
      double read(String key) => (v[key] as num).toDouble();
      candles.add(Candle(
        date: parseDay(day),
        open: read('open'),
        high: read('high'),
        low: read('low'),
        close: read('close'),
        active: v['has_transactions'] == true,
      ));
    }
  }
  return candles;
}

class BalanceStats {
  const BalanceStats({
    required this.close,
    required this.delta,
    required this.high,
    required this.low,
    required this.activeDays,
  });

  final double close;
  final double delta;
  final double high;
  final double low;
  final int activeDays;

  // delta compares the last close with the very first open in range
  factory BalanceStats.from(List<Candle> candles) {
    var high = candles.first.high;
    var low = candles.first.low;
    for (final c in candles) {
      high = math.max(high, c.high);
      low = math.min(low, c.low);
    }
    return BalanceStats(
      close: candles.last.close,
      delta: candles.last.close - candles.first.open,
      high: high,
      low: low,
      activeDays: candles.where((c) => c.active).length,
    );
  }
}
```

`lib/models/heatmap.dart`:
```dart
import '../core/format.dart';

enum HeatLevel { income, zero, l1, l2, l3, l4 }

class HeatDay {
  const HeatDay({required this.date, required this.value, required this.inMonth});

  final DateTime date;
  final double value;

  // calendar rows include days from the neighbouring months, those stay blank
  final bool inMonth;
}

class HeatMonth {
  const HeatMonth({required this.month, required this.weeks});

  final String month;
  final List<List<HeatDay>> weeks;

  Iterable<HeatDay> get days => weeks.expand((w) => w).where((d) => d.inMonth);
}

const _weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

HeatMonth parseHeatmap(String month, Map<String, dynamic> json) {
  // the backend only sends weeks with activity, keyed by the week's monday
  // e.g. "2025-10-27/2025-11-02", so map every value onto its real date first
  final byDate = <DateTime, double>{};
  json.forEach((key, value) {
    final monday = parseDay(key.replaceFirst('Week_', '').split('/').first);
    final days = value as Map<String, dynamic>;
    for (var i = 0; i < 7; i++) {
      final v = days[_weekdayNames[i]];
      if (v != null) byDate[monday.add(Duration(days: i))] = (v as num).toDouble();
    }
  });

  final parts = month.split('-').map(int.parse).toList();
  final first = DateTime.utc(parts[0], parts[1], 1);
  final last = DateTime.utc(parts[0], parts[1] + 1, 0);

  // rows start on monday, so step back to the monday on or before the 1st
  var cursor = first.subtract(Duration(days: first.weekday - 1));
  final weeks = <List<HeatDay>>[];
  while (!cursor.isAfter(last)) {
    weeks.add([
      for (var i = 0; i < 7; i++) _dayAt(cursor.add(Duration(days: i)), parts[1], byDate),
    ]);
    cursor = cursor.add(const Duration(days: 7));
  }
  return HeatMonth(month: month, weeks: weeks);
}

HeatDay _dayAt(DateTime date, int month, Map<DateTime, double> byDate) {
  final inMonth = date.month == month;
  return HeatDay(date: date, value: inMonth ? (byDate[date] ?? 0) : 0, inMonth: inMonth);
}

class HeatStats {
  const HeatStats({required this.spent, required this.income, required this.peakSpend, this.peakDate});

  final double spent;
  final double income;
  final double peakSpend;
  final DateTime? peakDate;

  factory HeatStats.from(Iterable<HeatMonth> months) {
    var spent = 0.0;
    var income = 0.0;
    var peak = 0.0;
    DateTime? peakDate;
    for (final d in months.expand((m) => m.days)) {
      if (d.value < 0) {
        spent += -d.value;
        if (-d.value > peak) {
          peak = -d.value;
          peakDate = d.date;
        }
      } else {
        income += d.value;
      }
    }
    return HeatStats(spent: spent, income: income, peakSpend: peak, peakDate: peakDate);
  }
}

// intensity is relative to the biggest spend on screen so every view uses its full range
HeatLevel heatLevel(double value, double peakSpend) {
  if (value > 0) return HeatLevel.income;
  if (value == 0 || peakSpend <= 0) return HeatLevel.zero;
  final share = -value / peakSpend;
  if (share <= 0.25) return HeatLevel.l1;
  if (share <= 0.5) return HeatLevel.l2;
  if (share <= 0.75) return HeatLevel.l3;
  return HeatLevel.l4;
}
```
`lib/models/categories.dart`:
```dart
const _labels = {
  'food': 'Food',
  'leisure': 'Leisure',
  'drinks': 'Drinks',
  'necessities': 'Necessities',
};

class CategoryTotal {
  const CategoryTotal({required this.key, required this.amount, required this.count});

  final String key;

  // stored as a positive number, screens add the minus sign when printing spend
  final double amount;
  final int count;

  String get label => _labels[key] ?? key;
}

List<CategoryTotal> parseCategories(Map<String, dynamic> json) {
  return [
    for (final e in json.entries)
      CategoryTotal(
        key: e.key,
        amount: ((e.value as Map<String, dynamic>)['amount'] as num).toDouble().abs(),
        count: ((e.value as Map<String, dynamic>)['count'] as num).toInt(),
      ),
  ];
}

// rank order drives both the row order and the donut colours
List<CategoryTotal> mergeCategories(Iterable<List<CategoryTotal>> months) {
  final amounts = <String, double>{};
  final counts = <String, int>{};
  for (final c in months.expand((m) => m)) {
    amounts[c.key] = (amounts[c.key] ?? 0) + c.amount;
    counts[c.key] = (counts[c.key] ?? 0) + c.count;
  }
  final merged = [
    for (final k in amounts.keys) CategoryTotal(key: k, amount: amounts[k]!, count: counts[k]!),
  ];
  merged.sort((a, b) {
    final byAmount = b.amount.compareTo(a.amount);
    return byAmount != 0 ? byAmount : a.label.compareTo(b.label);
  });
  return merged;
}
```

- [ ] **Step 6: Implement the client**

`lib/core/api_client.dart`:
```dart
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/balance.dart';
import '../models/categories.dart';
import '../models/heatmap.dart';
import '../models/summary.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  // null when the request never reached the server
  final int? statusCode;

  @override
  String toString() => message;
}

// one place for every backend call so screens stay free of http details
// the http client is injectable so tests can swap in a MockClient
class ApiClient {
  ApiClient({required this.baseUrl, required this.sessionId, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final String sessionId;
  final http.Client _client;

  Future<Map<String, MonthSummary>> fetchSummary() async => parseSummary(await _getJson('/summary'));

  Future<List<Candle>> fetchCandles(List<String> months) async =>
      parseCandles(await _getJson('/candlestick', {'months': months.join(',')}));

  Future<HeatMonth> fetchHeatmap(String month) async =>
      parseHeatmap(month, await _getJson('/heatmap', {'month': month}));

  Future<List<CategoryTotal>> fetchCategories(String month) async =>
      parseCategories(await _getJson('/categories', {'month': month}));

  // uploads a pdf and returns the statement month the backend read from it
  Future<String> uploadStatement({required List<int> bytes, required String filename}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'))
      ..fields['session_id'] = sessionId
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final http.Response res;
    try {
      res = await http.Response.fromStream(await _client.send(request));
    } catch (e) {
      throw ApiException('Connection error: $e');
    }
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as Map<String, dynamic>)['month'] as String;
    }
    throw ApiException(_detail(res.body) ?? 'Upload failed: ${res.body}', statusCode: res.statusCode);
  }

  Future<Map<String, dynamic>> _getJson(String path, [Map<String, String> query = const {}]) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: {'session_id': sessionId, ...query});
    final http.Response res;
    try {
      res = await _client.get(uri);
    } catch (e) {
      throw ApiException('Connection error: $e');
    }
    if (res.statusCode != 200) {
      throw ApiException(_detail(res.body) ?? "Couldn't load this view.", statusCode: res.statusCode);
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // fastapi errors arrive as {"detail": "..."}, show that text when present
  static String? _detail(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data['detail'] != null) return data['detail'].toString();
    } catch (_) {
      // not json, the caller falls back to its own message
    }
    return null;
  }
}
```

- [ ] **Step 7: Run tests**

Run: `flutter test test/models test/core && flutter analyze lib/core lib/models test/core test/models test/support`
Expected: PASS, `No issues found!`

- [ ] **Step 8: Commit**

```bash
git add lib/core lib/models test/core test/models test/support
git commit -m "feat: add typed models, derivations and injectable api client"
```

---

### Task 4: Async view, page scaffold and view states

**Files:**
- Create: `lib/widgets/async_view.dart`, `lib/widgets/view_states.dart`, `lib/widgets/tab_page.dart`
- Test: `test/widgets/async_view_test.dart`

**Interfaces:**
- Consumes: `ApiException` (Task 3), `AppColors`, `AppText`, `AppSpace` (Task 1)
- Produces:
  - `AsyncView<T>({required Future<T> Function() load, required Widget Function(BuildContext, T) builder})`: loads once in `initState`, shows `LoadingPlaceholder` while waiting and `ErrorRetry` on failure (with the `ApiException.message` or `"Couldn't load this view."`), and calls `load` again on retry
  - `TabPage({required List<Widget> children})`: `ListView` with 20 side padding, 8 top and 110 bottom
  - `LoadingPlaceholder()` with key `Key('loading-placeholder')`
  - `ErrorRetry({required String message, required VoidCallback onRetry})`, which shows a `Retry` link

- [ ] **Step 1: Write the failing test**

`test/widgets/async_view_test.dart`:
```dart
import 'dart:async';

import 'package:estatement_app/core/api_client.dart';
import 'package:estatement_app/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows placeholder then data', (tester) async {
    final done = Completer<String>();
    await tester.pumpWidget(_host(AsyncView<String>(load: () => done.future, builder: (_, s) => Text(s))));
    expect(find.byKey(const Key('loading-placeholder')), findsOneWidget);
    done.complete('hello');
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('shows error message and retries', (tester) async {
    var calls = 0;
    Future<String> load() async {
      calls++;
      if (calls == 1) throw const ApiException('boom', statusCode: 500);
      return 'ok';
    }

    await tester.pumpWidget(_host(AsyncView<String>(load: load, builder: (_, s) => Text(s))));
    await tester.pumpAndSettle();
    expect(find.text('boom'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('ok'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('non api errors get the generic message', (tester) async {
    await tester.pumpWidget(_host(AsyncView<String>(load: () async => throw StateError('x'), builder: (_, s) => Text(s))));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load this view."), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/widgets/async_view_test.dart`
Expected: FAIL, missing `widgets/async_view.dart`.

- [ ] **Step 3: Implement**

`lib/widgets/tab_page.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// every tab scrolls the same way, with room at the bottom for the floating tab bar
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 8, AppSpace.gutter, AppSpace.tabBarClearance),
      children: children,
    );
  }
}
```

`lib/widgets/view_states.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'tab_page.dart';

// static blocks sit where the real content lands so nothing jumps when data arrives
class LoadingPlaceholder extends StatelessWidget {
  const LoadingPlaceholder({super.key = const Key('loading-placeholder')});

  static Widget _block(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(6)),
      );

  @override
  Widget build(BuildContext context) {
    return TabPage(children: [
      Align(alignment: Alignment.centerLeft, child: _block(96, 14)),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerLeft, child: _block(220, 52)),
      const SizedBox(height: 28),
      for (var i = 0; i < 3; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 19),
          child: Row(children: [_block(120, 16), const Spacer(), _block(72, 16)]),
        ),
    ]);
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return TabPage(children: [
      Text(message, style: AppText.caption),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(onTap: onRetry, child: const Text('Retry', style: AppText.link)),
      ),
    ]);
  }
}
```

`lib/widgets/async_view.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import 'view_states.dart';

// owns one load cycle for a tab: placeholder, then content or an error with retry
// the dashboard re-keys tabs when the selection changes, so loading once in initState is enough
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  late Future<T> _future = widget.load();

  void _retry() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const LoadingPlaceholder();
        if (snap.hasError) {
          final error = snap.error;
          return ErrorRetry(
            message: error is ApiException ? error.message : "Couldn't load this view.",
            onRetry: _retry,
          );
        }
        return widget.builder(context, snap.data as T);
      },
    );
  }
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/widgets/async_view_test.dart && flutter analyze lib/widgets/async_view.dart lib/widgets/view_states.dart lib/widgets/tab_page.dart test/widgets`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/widgets/async_view.dart lib/widgets/view_states.dart lib/widgets/tab_page.dart test/widgets/async_view_test.dart
git commit -m "feat: add async view with placeholder and retry states"
```

---

### Task 5: Content widgets (delta, rows, hero, stats, button)

**Files:**
- Create: `lib/widgets/delta.dart`, `lib/widgets/list_row.dart`, `lib/widgets/hero_block.dart`, `lib/widgets/stat_row.dart`, `lib/widgets/primary_button.dart`
- Test: `test/widgets/content_widgets_test.dart`

**Interfaces:**
- Consumes: `formatMoney` (Task 2), theme (Task 1)
- Produces:
  - `DeltaAmount({required double value, required TextStyle style, double triangleSize = 9, bool colorAmount = false, String? suffix})`: draws a filled triangle (pos when the value is at least 0, neg when below) followed by `formatMoney(value)` with no sign
  - `TrianglePainter({required bool up, required Color color})`
  - `AppListRow({required String title, String? subtitle, Widget? leading, Widget? trailing, VoidCallback? onTap})`, which shows a chevron when `onTap` is set
  - `RowGroup({required List<Widget> children})`, with a 1px border divider between children
  - `SectionHeader(String text)`
  - `HeroBlock({required String label, required Widget figure, Widget? footer})`
  - `StatItem(String label, String value, {Color? color})` and `StatRow({required List<StatItem> items})`
  - `PrimaryButton({required String label, required VoidCallback? onPressed, bool busy = false, bool expand = false})`, which renders at 40% opacity when `onPressed` is null

- [ ] **Step 1: Write the failing test**

`test/widgets/content_widgets_test.dart`:
```dart
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/theme/app_text.dart';
import 'package:estatement_app/widgets/delta.dart';
import 'package:estatement_app/widgets/hero_block.dart';
import 'package:estatement_app/widgets/list_row.dart';
import 'package:estatement_app/widgets/primary_button.dart';
import 'package:estatement_app/widgets/stat_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

TrianglePainter _triangle(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is TrianglePainter)).painter!
        as TrianglePainter;

void main() {
  testWidgets('delta shows an up triangle and the absolute amount', (tester) async {
    await tester.pumpWidget(_host(const DeltaAmount(value: 192.5, style: AppText.value)));
    expect(find.text(r'$192.50'), findsOneWidget);
    expect(_triangle(tester).up, isTrue);
    expect(_triangle(tester).color, AppColors.pos);
  });

  testWidgets('delta flips for negatives and can tint the figure', (tester) async {
    await tester.pumpWidget(_host(const DeltaAmount(value: -31.49, style: AppText.value, colorAmount: true, suffix: 'this month')));
    expect(find.text(r'$31.49'), findsOneWidget);
    expect(find.text('this month'), findsOneWidget);
    expect(_triangle(tester).up, isFalse);
    expect(tester.widget<Text>(find.text(r'$31.49')).style!.color, AppColors.neg);
  });

  testWidgets('row group puts dividers only between rows and rows can be tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_host(RowGroup(children: [
      const AppListRow(title: 'Allowance', trailing: Text(r'$800.00')),
      AppListRow(title: 'October', onTap: () => tapped = true),
    ])));
    expect(find.byType(Divider), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('October'));
    expect(tapped, isTrue);
  });

  testWidgets('hero block and stat row render their text', (tester) async {
    await tester.pumpWidget(_host(Column(children: [
      const HeroBlock(label: 'Balance', figure: Text(r'$7,579.80')),
      const StatRow(items: [StatItem('High', r'$8,174.90'), StatItem('Low', r'$7,374.90'), StatItem('Active days', '24')]),
    ])));
    for (final t in ['Balance', r'$7,579.80', 'High', 'Low', 'Active days', '24']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('primary button is dimmed when disabled', (tester) async {
    await tester.pumpWidget(_host(const PrimaryButton(label: 'Upload', onPressed: null)));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.4);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/widgets/content_widgets_test.dart`
Expected: FAIL, missing files.

- [ ] **Step 3: Implement**

`lib/widgets/delta.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../theme/app_colors.dart';

// one visual language for gains and losses across the app
// the triangle carries the direction so the figure never needs a + or a badge
class DeltaAmount extends StatelessWidget {
  const DeltaAmount({
    super.key,
    required this.value,
    required this.style,
    this.triangleSize = 9,
    this.colorAmount = false,
    this.suffix,
  });

  final double value;
  final TextStyle style;
  final double triangleSize;

  // balance tints the figure while summary keeps it neutral, so callers opt in
  final bool colorAmount;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    final tone = up ? AppColors.pos : AppColors.neg;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(triangleSize, triangleSize * 0.86),
          painter: TrianglePainter(up: up, color: tone),
        ),
        SizedBox(width: triangleSize >= 20 ? 12 : 6),
        Text(formatMoney(value), style: colorAmount ? style.copyWith(color: tone) : style),
        if (suffix != null) ...[
          const SizedBox(width: 6),
          Text(suffix!, style: style.copyWith(color: AppColors.text2)),
        ],
      ],
    );
  }
}

class TrianglePainter extends CustomPainter {
  const TrianglePainter({required this.up, required this.color});

  final bool up;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close())
        : (Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width / 2, size.height)
          ..close());
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(TrianglePainter oldDelegate) => oldDelegate.up != up || oldDelegate.color != color;
}
```

`lib/widgets/list_row.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

// lists sit straight on the canvas with hairlines instead of cards
class AppListRow extends StatelessWidget {
  const AppListRow({super.key, required this.title, this.subtitle, this.leading, this.trailing, this.onTap});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpace.rowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppText.body),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (onTap != null) ...[
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.text3),
            ],
          ]),
        ),
      ),
    );
  }
}

// no divider above the first row or below the last
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.border),
        children[i],
      ],
    ]);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppText.section),
    );
  }
}
```

`lib/widgets/hero_block.dart`:
```dart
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
        figure,
        if (footer != null) ...[const SizedBox(height: 6), footer!],
      ],
    );
  }
}
```

`lib/widgets/stat_row.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class StatItem {
  const StatItem(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;
}

// three supporting figures under a hero, split by thin vertical rules
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.items});

  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Container(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 16),
              decoration: i == 0
                  ? null
                  : const BoxDecoration(border: Border(left: BorderSide(color: AppColors.border))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(items[i].label, style: AppText.caption),
                  const SizedBox(height: 4),
                  Text(items[i].value, style: AppText.value.copyWith(color: items[i].color)),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}
```

`lib/widgets/primary_button.dart`:
```dart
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
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/widgets/content_widgets_test.dart && flutter analyze lib/widgets/delta.dart lib/widgets/list_row.dart lib/widgets/hero_block.dart lib/widgets/stat_row.dart lib/widgets/primary_button.dart test/widgets`
Expected: PASS, `No issues found!` (the old `empty_state.dart` and `add_statement_sheet.dart` are left out on purpose, Task 8 rewrites them).

- [ ] **Step 5: Commit**

```bash
git add lib/widgets/delta.dart lib/widgets/list_row.dart lib/widgets/hero_block.dart lib/widgets/stat_row.dart lib/widgets/primary_button.dart test/widgets/content_widgets_test.dart
git commit -m "feat: add delta, list row, hero, stat row and primary button widgets"
```

---

### Task 6: Header, month switcher and month popover

**Files:**
- Create: `lib/widgets/app_header.dart`, `lib/widgets/month_switcher.dart`, `lib/widgets/month_popover.dart`
- Test: `test/widgets/header_test.dart`

**Interfaces:**
- Consumes: `monthYear` (Task 2), theme (Task 1)
- Produces:
  - `AppHeader({required VoidCallback onAdd, Widget? switcher})`: the wordmark on the left, then the switcher, then the add button (key `Key('add-statement')`)
  - `MonthSwitcher({required String monthLabel, required bool allActive, required VoidCallback onMonthTap, required VoidCallback onAllTap, bool open = false})`
  - `Future<String?> showMonthPopover(BuildContext context, {required Rect anchor, required List<String> months, required String selected, required Widget anchorChild})`: `months` is oldest first and is listed newest first. It resolves to the tapped month, or null if dismissed.

- [ ] **Step 1: Write the failing test**

`test/widgets/header_test.dart`:
```dart
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/app_header.dart';
import 'package:estatement_app/widgets/month_popover.dart';
import 'package:estatement_app/widgets/month_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('header shows wordmark, switcher and add button', (tester) async {
    var added = false;
    await tester.pumpWidget(_host(AppHeader(
      onAdd: () => added = true,
      switcher: MonthSwitcher(monthLabel: 'Nov', allActive: false, onMonthTap: () {}, onAllTap: () {}),
    )));
    expect(find.text('BankBuddy'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-statement')));
    expect(added, isTrue);
  });

  testWidgets('switcher routes taps and highlights the active segment', (tester) async {
    var month = 0;
    var all = 0;
    await tester.pumpWidget(_host(MonthSwitcher(
      monthLabel: 'Nov',
      allActive: true,
      onMonthTap: () => month++,
      onAllTap: () => all++,
    )));
    await tester.tap(find.text('Nov'));
    await tester.tap(find.text('All'));
    expect((month, all), (1, 1));
    expect(tester.widget<Text>(find.text('All')).style!.color, AppColors.onChipSel);
    expect(tester.widget<Text>(find.text('Nov')).style!.color, AppColors.text2);
  });

  testWidgets('popover lists months newest first and returns the pick', (tester) async {
    String? picked = 'unset';
    await tester.pumpWidget(_host(Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          picked = await showMonthPopover(
            context,
            anchor: const Rect.fromLTWH(200, 60, 111, 36),
            months: const ['2025-09', '2025-10', '2025-11'],
            selected: '2025-11',
            anchorChild: const SizedBox(),
          );
        },
        child: const Text('open'),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final nov = tester.getTopLeft(find.text('November 2025')).dy;
    final sep = tester.getTopLeft(find.text('September 2025')).dy;
    expect(nov < sep, isTrue);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('October 2025'));
    await tester.pumpAndSettle();
    expect(picked, '2025-10');
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/widgets/header_test.dart`
Expected: FAIL, missing files.

- [ ] **Step 3: Implement**

`lib/widgets/month_switcher.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// one control for the whole month choice, so the month list can grow without crowding the header
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.monthLabel,
    required this.allActive,
    required this.onMonthTap,
    required this.onAllTap,
    this.open = false,
  });

  final String monthLabel;
  final bool allActive;
  final VoidCallback onMonthTap;
  final VoidCallback onAllTap;

  // flips the chevron while the month list is showing
  final bool open;

  @override
  Widget build(BuildContext context) {
    final monthColor = allActive ? AppColors.text2 : AppColors.onChipSel;
    final allColor = allActive ? AppColors.onChipSel : AppColors.text2;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _segment(
          active: !allActive,
          onTap: onMonthTap,
          padding: const EdgeInsets.only(left: 12, right: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(monthLabel, style: AppText.chip.copyWith(color: monthColor)),
            const SizedBox(width: 3),
            Icon(
              open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: monthColor,
            ),
          ]),
        ),
        _segment(
          active: allActive,
          onTap: onAllTap,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('All', style: AppText.chip.copyWith(color: allColor)),
        ),
      ]),
    );
  }

  Widget _segment({
    required bool active,
    required VoidCallback onTap,
    required EdgeInsets padding,
    required Widget child,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 30,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.chipSel : null,
          borderRadius: BorderRadius.circular(15),
        ),
        child: child,
      ),
    );
  }
}
```
Note: the spec says the segments are 32 tall inside a 36 track. The track has 2px padding and a 1px border, which leaves 30 for the segments, so 30 is used here. It matches the Figma file.

`lib/widgets/app_header.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

// wordmark left, every action top right, the header never moves between tabs
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.onAdd, this.switcher});

  final VoidCallback onAdd;

  // hidden on the empty state where there are no months to switch
  final Widget? switcher;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.gutter, 8, AppSpace.gutter, 12),
      child: Row(children: [
        const Expanded(child: Text('BankBuddy', style: AppText.wordmark)),
        if (switcher != null) ...[switcher!, const SizedBox(width: 8)],
        Semantics(
          button: true,
          label: 'Add statement',
          child: GestureDetector(
            key: const Key('add-statement'),
            onTap: onAdd,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, size: 20, color: AppColors.onAccent),
            ),
          ),
        ),
      ]),
    );
  }
}
```

`lib/widgets/month_popover.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

// a dropdown hanging from the switcher, right aligned to it
// resolves to the picked yyyy-mm month or null when the scrim is tapped
Future<String?> showMonthPopover(
  BuildContext context, {
  required Rect anchor,
  required List<String> months,
  required String selected,
  required Widget anchorChild,
}) {
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close month list',
    barrierColor: AppColors.scrim.withValues(alpha: 0.6),
    transitionDuration: Duration.zero,
    pageBuilder: (dialogContext, _, _) {
      final newestFirst = months.reversed.toList();
      final screenWidth = MediaQuery.sizeOf(dialogContext).width;
      return Stack(children: [
        // the switcher is redrawn above the scrim so the menu's source stays lit
        // ignoring pointers lets a tap on it fall through to the barrier and close
        Positioned.fromRect(rect: anchor, child: IgnorePointer(child: anchorChild)),
        Positioned(
          top: anchor.bottom + 8,
          right: screenWidth - anchor.right,
          width: 208,
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 6 * 44 + 12),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
                boxShadow: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, 16), blurRadius: 40)],
              ),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                shrinkWrap: true,
                children: [
                  for (final m in newestFirst) _option(dialogContext, m, m == selected),
                ],
              ),
            ),
          ),
        ),
      ]);
    },
  );
}

Widget _option(BuildContext context, String month, bool isSelected) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => Navigator.of(context).pop(month),
    child: SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 14),
        child: Row(children: [
          Expanded(
            child: Text(
              monthYear(month),
              style: isSelected ? AppText.value : AppText.body.copyWith(color: AppColors.text2),
            ),
          ),
          if (isSelected) const Icon(Icons.check_rounded, size: 18, color: AppColors.accent),
        ]),
      ),
    ),
  );
}
```
Note: `(dialogContext, _, _)` uses Dart 3 wildcard parameters (SDK 3.7+, the project is on ^3.11.1).

- [ ] **Step 4: Run tests**

Run: `flutter test test/widgets/header_test.dart && flutter analyze lib/widgets/app_header.dart lib/widgets/month_switcher.dart lib/widgets/month_popover.dart test/widgets/header_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/widgets/app_header.dart lib/widgets/month_switcher.dart lib/widgets/month_popover.dart test/widgets/header_test.dart
git commit -m "feat: add header, month switcher and month popover"
```

---

### Task 7: Glass tab bar

**Files:**
- Create: `lib/widgets/glass_tab_bar.dart`
- Test: `test/widgets/glass_tab_bar_test.dart`

**Interfaces:**
- Consumes: theme (Task 1)
- Produces:
  - `GlassTabItem(String label, IconData icon)`
  - `const List<GlassTabItem> dashboardTabs` for Summary, Balance, Heatmap and Categories, in that order
  - `GlassTabBar({required List<GlassTabItem> items, required int index, required ValueChanged<int> onChanged})`, 64 tall, which fills its width (the dashboard places it with `Positioned`)

- [ ] **Step 1: Write the failing test**

`test/widgets/glass_tab_bar_test.dart`:
```dart
import 'dart:ui';

import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/glass_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders four tabs over a background blur and reports taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 358,
            child: GlassTabBar(items: dashboardTabs, index: 0, onChanged: (i) => tapped = i),
          ),
        ),
      ),
    ));
    for (final label in ['Summary', 'Balance', 'Heatmap', 'Categories']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(BackdropFilter), findsOneWidget);
    final blur = tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter;
    expect(blur, ImageFilter.blur(sigmaX: 12, sigmaY: 12));
    expect(tester.widget<Text>(find.text('Summary')).style!.color, AppColors.text);
    expect(tester.widget<Text>(find.text('Balance')).style!.color, AppColors.text2);
    await tester.tap(find.text('Heatmap'));
    expect(tapped, 2);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/widgets/glass_tab_bar_test.dart`
Expected: FAIL, missing file.

- [ ] **Step 3: Implement**

`lib/widgets/glass_tab_bar.dart`:
```dart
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
        boxShadow: [BoxShadow(color: Color(0x73000000), offset: Offset(0, 12), blurRadius: 32)],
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
                  colors: [Color(0x24FFFFFF), Color(0x0DFFFFFF)],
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
              ? const BoxDecoration(color: Color(0x1FFFFFFF), borderRadius: BorderRadius.all(Radius.circular(26)))
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 22, color: active ? AppColors.accent : AppColors.text2),
              const SizedBox(height: 3),
              Text(item.label, style: active ? AppText.tabOn : AppText.tab),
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
        colors: [Color(0x52FFFFFF), Color(0x0FFFFFFF)],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(0.5), const Radius.circular(31.5)), paint);
  }

  @override
  bool shouldRepaint(_GlassStrokePainter oldDelegate) => false;
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/widgets/glass_tab_bar_test.dart && flutter analyze lib/widgets/glass_tab_bar.dart test/widgets/glass_tab_bar_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/widgets/glass_tab_bar.dart test/widgets/glass_tab_bar_test.dart
git commit -m "feat: add floating glass tab bar"
```

---

### Task 8: Dashboard, empty state, upload sheet and screen stubs

This task fixes the screen constructor contract that the four parallel screen tasks build against. The screens are stubs at this point.

**Files:**
- Modify (full rewrite): `lib/screens/dashboard_screen.dart`, `lib/widgets/empty_state.dart`, `lib/widgets/add_statement_sheet.dart`, `lib/main.dart`
- Replace with stubs: `lib/screens/summary_screen.dart`, `lib/screens/heatmap_screen.dart`, `lib/screens/categories_screen.dart`
- Create stub: `lib/screens/balance_screen.dart`
- Delete: `lib/screens/candlestick_screen.dart`
- Test: `test/screens/dashboard_screen_test.dart`, `test/widget_test.dart` (update)

**Interfaces:**
- Consumes: everything from Tasks 1-7
- Produces (the contract Tasks 9-12 build on):
  - `SummaryScreen({super.key, required ApiClient api, required Selection selection, required List<String> months, required ValueChanged<String> onSelectMonth})`
  - `BalanceScreen({super.key, required ApiClient api, required Selection selection, required List<String> months})`
  - `HeatmapScreen({super.key, required ApiClient api, required Selection selection, required List<String> months})`
  - `CategoriesScreen({super.key, required ApiClient api, required Selection selection, required List<String> months})`
  - In all four, `months` is every uploaded month, oldest first.
  - `DashboardScreen({super.key, required ApiClient api})`
  - `MyApp({super.key, ApiClient? api})`
  - `Future<String?> showAddStatementSheet(BuildContext context, {required ApiClient api})`
  - `DashboardEmptyState({super.key, required VoidCallback onAdd})`

- [ ] **Step 1: Write the failing dashboard test**

`test/screens/dashboard_screen_test.dart`:
```dart
import 'package:estatement_app/screens/dashboard_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/glass_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ready state defaults to the newest month with the glass bar', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    expect(find.text('BankBuddy'), findsOneWidget);
    expect(find.text('Nov'), findsOneWidget);
    expect(find.byType(GlassTabBar), findsOneWidget);
  });

  testWidgets('all toggles on and the month segment brings the month back', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('All')).style!.color, AppColors.onChipSel);
    await tester.tap(find.text('Nov'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Nov')).style!.color, AppColors.onChipSel);
  });

  testWidgets('month segment opens the list and picking switches month', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('Nov'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('October 2025'));
    await tester.pumpAndSettle();
    expect(find.text('Oct'), findsOneWidget);
  });

  testWidgets('404 shows the empty state without a switcher', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi(summaryStatus: 404)));
    expect(find.text('No statements yet'), findsOneWidget);
    expect(find.text('All'), findsNothing);
    expect(find.byKey(const Key('add-statement')), findsOneWidget);
  });

  testWidgets('server error offers retry', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi(summaryStatus: 500)));
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('tab bar switches tabs', (tester) async {
    await _pump(tester, DashboardScreen(api: fakeApi()));
    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.text('Categories')).style!.color, AppColors.text);
  });
}
```

Update `test/widget_test.dart`:
```dart
import 'package:estatement_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_api.dart';

void main() {
  testWidgets('App builds without throwing', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(api: fakeApi()));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('BankBuddy'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/screens/dashboard_screen_test.dart test/widget_test.dart`
Expected: FAIL, `DashboardScreen` has no `api` parameter.

- [ ] **Step 3: Write the screen stubs**

Each stub has the final constructor and renders only a placeholder line. Tasks 9-12 replace the bodies. The stub text ends in " stub" on purpose, so it never collides with the tab bar labels the dashboard test looks up.

`lib/screens/summary_screen.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/selection.dart';
import '../theme/app_text.dart';
import '../widgets/tab_page.dart';

// stub, replaced in task 9
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.api, required this.selection, required this.months, required this.onSelectMonth});

  final ApiClient api;
  final Selection selection;
  final List<String> months;
  final ValueChanged<String> onSelectMonth;

  @override
  Widget build(BuildContext context) => const TabPage(children: [Text('Summary stub', style: AppText.label)]);
}
```

`lib/screens/balance_screen.dart`, `lib/screens/heatmap_screen.dart` and `lib/screens/categories_screen.dart` follow the same shape. The class names are `BalanceScreen`, `HeatmapScreen` and `CategoriesScreen`, the stub comments read task 10, 11 and 12, and the text is `'Balance stub'`, `'Heatmap stub'` and `'Categories stub'`. These three take no `onSelectMonth`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/selection.dart';
import '../theme/app_text.dart';
import '../widgets/tab_page.dart';

// stub, replaced in task 10
class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) => const TabPage(children: [Text('Balance stub', style: AppText.label)]);
}
```
Write all three files out in full with their own class name and text. Then delete the old chart screen:
```bash
git rm lib/screens/candlestick_screen.dart
```

- [ ] **Step 4: Rewrite the empty state**

`lib/widgets/empty_state.dart`:
```dart
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

// shown when the session has no statements yet (http 404 from /summary)
class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.accentTint, shape: BoxShape.circle),
              child: const Icon(Icons.description_outlined, size: 32, color: AppColors.accent),
            ),
            const SizedBox(height: 24),
            const Text('No statements yet', style: AppText.title, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Add a UOB eStatement to see your cashflow, balance and spending.',
              style: AppText.body.copyWith(color: AppColors.text2),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Add statement', onPressed: onAdd),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Rewrite the upload sheet**

`lib/widgets/add_statement_sheet.dart`:
```dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'primary_button.dart';

// resolves to the statement month the backend derived (e.g. "2026-01"), or null if dismissed
Future<String?> showAddStatementSheet(BuildContext context, {required ApiClient api}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.scrim.withValues(alpha: 0.55),
    builder: (_) => _AddStatementSheet(api: api),
  );
}

class _AddStatementSheet extends StatefulWidget {
  const _AddStatementSheet({required this.api});

  final ApiClient api;

  @override
  State<_AddStatementSheet> createState() => _AddStatementSheetState();
}

class _AddStatementSheetState extends State<_AddStatementSheet> {
  PlatformFile? _pickedFile;
  bool _isLoading = false;
  String? _error;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result != null && mounted) {
      setState(() {
        _pickedFile = result.files.single;
        _error = null;
      });
    }
  }

  Future<void> _upload() async {
    final file = _pickedFile;
    if (file == null || file.bytes == null) {
      setState(() => _error = 'Please select a PDF statement first.');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final month = await widget.api.uploadStatement(bytes: file.bytes!, filename: file.name);
      if (mounted) Navigator.pop(context, month);
    } on ApiException catch (e) {
      // the sheet stays open and keeps the file so the user can retry or pick another
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, 10, 24, 24 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(color: AppColors.text3, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Add statement', style: AppText.title),
          const SizedBox(height: 4),
          const Text('UOB eStatement, PDF', style: AppText.caption),
          const SizedBox(height: 20),
          _FileTile(file: _pickedFile, onTap: _isLoading ? null : _pickFile),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: AppText.caption.copyWith(color: AppColors.neg)),
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Upload',
            expand: true,
            busy: _isLoading,
            onPressed: _pickedFile == null ? null : _upload,
          ),
        ],
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({required this.file, required this.onTap});

  final PlatformFile? file;
  final VoidCallback? onTap;

  static String _size(int bytes) {
    if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / 1024).round()} KB';
  }

  @override
  Widget build(BuildContext context) {
    final picked = file;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.accentTint, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.description_outlined, size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  picked?.name ?? 'Choose a PDF',
                  style: AppText.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(picked == null ? 'UOB eStatement' : _size(picked.size), style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(picked == null ? 'Browse' : 'Change', style: AppText.link),
        ]),
      ),
    );
  }
}
```

- [ ] **Step 6: Rewrite the dashboard**

`lib/screens/dashboard_screen.dart`:
```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../theme/app_colors.dart';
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
      _month = month;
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
            bottom: math.max(MediaQuery.paddingOf(context).bottom, 16),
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
```

- [ ] **Step 7: Rewrite `lib/main.dart`**

```dart
import 'package:flutter/material.dart';

import 'config.dart';
import 'core/api_client.dart';
import 'screens/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.api});

  // tests pass a fake client, the real app builds one from the dart-define values in config.dart
  final ApiClient? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BankBuddy',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: DashboardScreen(api: api ?? ApiClient(baseUrl: baseUrl, sessionId: sessionId)),
    );
  }
}
```
(This removes the duplicate `baseUrl`/`sessionId` constants that `main.dart` used to declare, since `config.dart` is the single source.)

- [ ] **Step 8: Run the full suite and analysis**

Run: `flutter test && flutter analyze`
Expected: every test PASSES and analyze reports `No issues found!`. If any `Lato` or `withOpacity` reference remains, it lives in a file this task rewrote, so recheck that file.

- [ ] **Step 9: Commit**

```bash
git add -A lib test
git commit -m "feat: rebuild dashboard with month switcher, glass tab bar and restyled sheet"
```

---

## Phase B: Screens (parallel)

Set up one worktree per task from the tip of `feature/redesign-dark` after Task 8, and run `flutter pub get` in each:
```bash
git worktree add ../bankbuddy-summary -b redesign/summary feature/redesign-dark
git worktree add ../bankbuddy-balance -b redesign/balance feature/redesign-dark
git worktree add ../bankbuddy-heatmap -b redesign/heatmap feature/redesign-dark
git worktree add ../bankbuddy-categories -b redesign/categories feature/redesign-dark
```
Each task touches only its own screen file, its own new widget file, and its own test file, so the branches merge without conflicts. Do not edit shared files (`lib/widgets/*` from Phase A, `lib/theme/*`, `CLAUDE.md`) in Phase B. If a shared widget seems to need a change, stop and report it instead.

### Task 9: Summary screen

**Files:**
- Modify (replace stub): `lib/screens/summary_screen.dart`
- Test: `test/screens/summary_screen_test.dart`

**Interfaces:**
- Consumes: `ApiClient.fetchSummary`, `MonthSummary`, `summaryHeroLabel`, `Selection`, `formatMoney`, `formatSignedMoney`, `monthLong`, `AsyncView`, `TabPage`, `HeroBlock`, `DeltaAmount`, `RowGroup`, `AppListRow`, `SectionHeader`, `AppText`, `AppSpace`
- Produces: `SummaryScreen` (constructor fixed in Task 8)

- [ ] **Step 1: Write the failing test**

`test/screens/summary_screen_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/screens/summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection, {ValueChanged<String>? onSelect, Set<String> fail = const {}}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SummaryScreen(
        api: fakeApi(failPaths: fail),
        selection: selection,
        months: _months,
        onSelectMonth: onSelect ?? (_) {},
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows the saved label, figure and other months', (tester) async {
    String? selected;
    await _pump(tester, const MonthSelection('2025-11'), onSelect: (m) => selected = m);
    expect(find.text('Saved in November'), findsOneWidget);
    expect(find.text(r'$192.50'), findsOneWidget);
    expect(find.text(r'$800.00'), findsOneWidget);
    expect(find.text('−\$650.00'), findsOneWidget);
    expect(find.text('Other months'), findsOneWidget);
    expect(find.text('November'), findsNothing);
    await tester.tap(find.text('October'));
    expect(selected, '2025-10');
  });

  testWidgets('overspent month flips the label', (tester) async {
    await _pump(tester, const MonthSelection('2025-10'));
    expect(find.text('Overspent in October'), findsOneWidget);
    expect(find.text(r'$31.49'), findsWidgets);
  });

  testWidgets('all mode totals every month and lists them newest first', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text('Saved across 2 months'), findsOneWidget);
    expect(find.text(r'$161.01'), findsOneWidget);
    expect(find.text(r'$1,600.00'), findsOneWidget);
    expect(find.text('By month'), findsOneWidget);
    expect(tester.getTopLeft(find.text('November')).dy < tester.getTopLeft(find.text('October')).dy, isTrue);
  });

  testWidgets('errors show retry', (tester) async {
    await _pump(tester, const AllSelection(), fail: {'/summary'});
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/screens/summary_screen_test.dart`
Expected: FAIL, `Saved in November` not found (the stub renders only "Summary stub").

- [ ] **Step 3: Implement**

`lib/screens/summary_screen.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/summary.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/delta.dart';
import '../widgets/hero_block.dart';
import '../widgets/list_row.dart';
import '../widgets/tab_page.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.api, required this.selection, required this.months, required this.onSelectMonth});

  final ApiClient api;
  final Selection selection;
  final List<String> months;
  final ValueChanged<String> onSelectMonth;

  @override
  Widget build(BuildContext context) {
    return AsyncView<Map<String, MonthSummary>>(load: api.fetchSummary, builder: _content);
  }

  Widget _content(BuildContext context, Map<String, MonthSummary> data) {
    final sel = selection;
    final current = switch (sel) {
      MonthSelection(:final month) => data[month] ?? MonthSummary.zero,
      AllSelection() => MonthSummary.total(data.values),
    };
    final newestFirst = data.keys.toList().reversed.toList();
    // month mode lists the other months to jump to, all mode lists every month
    final listed = sel is MonthSelection ? newestFirst.where((m) => m != sel.month).toList() : newestFirst;

    return TabPage(children: [
      HeroBlock(
        label: summaryHeroLabel(selection: sel, nett: current.nett, monthCount: data.length),
        figure: DeltaAmount(value: current.nett, triangleSize: 24, style: AppText.hero),
      ),
      const SizedBox(height: AppSpace.section),
      RowGroup(children: [
        AppListRow(title: 'Allowance', trailing: Text(formatMoney(current.allowance), style: AppText.value)),
        AppListRow(title: 'Reimbursements', trailing: Text(formatMoney(current.reimbursements), style: AppText.value)),
        AppListRow(title: 'Outgoing', trailing: Text(formatSignedMoney(current.outgoing), style: AppText.value)),
      ]),
      if (listed.isNotEmpty) ...[
        const SizedBox(height: AppSpace.section),
        SectionHeader(sel is MonthSelection ? 'Other months' : 'By month'),
        RowGroup(children: [
          for (final m in listed)
            AppListRow(
              title: monthLong(m),
              trailing: DeltaAmount(value: data[m]!.nett, style: AppText.value),
              onTap: () => onSelectMonth(m),
            ),
        ]),
      ],
    ]);
  }
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/screens/summary_screen_test.dart && flutter analyze lib/screens/summary_screen.dart test/screens/summary_screen_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/screens/summary_screen.dart test/screens/summary_screen_test.dart
git commit -m "feat: summary screen with saved label, triangle deltas and all mode"
```

---

### Task 10: Balance screen and chart

**Files:**
- Create: `lib/widgets/balance_chart.dart`
- Modify (replace stub): `lib/screens/balance_screen.dart`
- Test: `test/screens/balance_screen_test.dart`

**Interfaces:**
- Consumes: `ApiClient.fetchCandles`, `Candle`, `BalanceStats`, `Selection.monthsFrom`, `formatMoney`, `formatAxisMoney`, `formatDayTooltip`, `formatDayAxis`, `monthShort`, `AsyncView`, `TabPage`, `HeroBlock`, `DeltaAmount`, `StatRow`, `StatItem`, theme
- Produces: `BalanceChart({required List<Candle> candles})`, `CandlePainter`, `ChartScale.of(List<Candle>)` with `min`, `max`, `range`, `fraction(double)` and `gridValues`, and the `BalanceScreen` body

- [ ] **Step 1: Write the failing test**

`test/screens/balance_screen_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/balance.dart';
import 'package:estatement_app/screens/balance_screen.dart';
import 'package:estatement_app/widgets/balance_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: BalanceScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows close, delta and stats', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Balance'), findsOneWidget);
    expect(find.text(r'$7,479.80'), findsOneWidget);
    expect(find.text(r'$92.50'), findsOneWidget);
    expect(find.text('this month'), findsOneWidget);
    expect(find.text(r'$7,587.30'), findsOneWidget);
    expect(find.text('Active days'), findsOneWidget);
    expect(find.byType(BalanceChart), findsOneWidget);
  });

  testWidgets('all mode measures since the first month', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$79.80'), findsOneWidget);
    expect(find.text('since Oct'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('scrubbing shows the tooltip for the touched day', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    final origin = tester.getTopLeft(find.byType(BalanceChart));
    final gesture = await tester.startGesture(origin + const Offset(10, 150));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(find.text('Sat, 1 Nov'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('Sat, 1 Nov'), findsNothing);
  });

  test('chart scale pads the range and maps high values to the top', () {
    final candles = [
      Candle(date: DateTime.utc(2025, 11, 1), open: 100, high: 200, low: 100, close: 150, active: true),
    ];
    final s = ChartScale.of(candles);
    expect(s.min, 95);
    expect(s.max, 205);
    expect(s.fraction(205), 0);
    expect(s.fraction(95), 1);
    expect(s.gridValues, hasLength(5));
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/screens/balance_screen_test.dart`
Expected: FAIL, missing `widgets/balance_chart.dart`.

- [ ] **Step 3: Implement the chart**

`lib/widgets/balance_chart.dart`:
```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/balance.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class ChartScale {
  ChartScale._(this.min, this.max);

  // pads 5% each side so the extreme candles never touch the edges
  factory ChartScale.of(List<Candle> candles) {
    var lo = candles.first.low;
    var hi = candles.first.high;
    for (final c in candles) {
      lo = math.min(lo, c.low);
      hi = math.max(hi, c.high);
    }
    final pad = hi == lo ? 1.0 : (hi - lo) * 0.05;
    return ChartScale._(lo - pad, hi + pad);
  }

  final double min;
  final double max;

  double get range => max - min;

  // 0 at the top of the plot, 1 at the bottom
  double fraction(double value) => (max - value) / range;

  List<double> get gridValues => [for (var i = 0; i < 5; i++) min + range * i / 4];
}

// daily ohlc candles with press-and-drag scrubbing
class BalanceChart extends StatefulWidget {
  const BalanceChart({super.key, required this.candles});

  final List<Candle> candles;

  @override
  State<BalanceChart> createState() => _BalanceChartState();
}

class _BalanceChartState extends State<BalanceChart> {
  static const _height = 280.0;
  // the top band is reserved for the tooltip so it never covers the candles
  static const _tooltipBand = 74.0;
  static const _axisBand = 22.0;
  static const _labelWidth = 48.0;
  static const _tooltipWidth = 200.0;

  int? _active;

  int _indexAt(double dx, double plotWidth) {
    final n = widget.candles.length;
    return (dx / plotWidth * n).floor().clamp(0, n - 1);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final plotWidth = width - _labelWidth;
      final scale = ChartScale.of(widget.candles);
      const plotTop = _tooltipBand;
      const plotBottom = _height - _axisBand;
      double y(double v) => plotTop + scale.fraction(v) * (plotBottom - plotTop);

      void scrub(Offset p) => setState(() => _active = _indexAt(p.dx, plotWidth));
      void release() => setState(() => _active = null);

      final first = widget.candles.first.date;
      final last = widget.candles.last.date;
      final middle = widget.candles[widget.candles.length ~/ 2].date;

      return SizedBox(
        height: _height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => scrub(d.localPosition),
          onHorizontalDragUpdate: (d) => scrub(d.localPosition),
          onHorizontalDragEnd: (_) => release(),
          onHorizontalDragCancel: release,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(
                painter: CandlePainter(
                  candles: widget.candles,
                  scale: scale,
                  active: _active,
                  plotWidth: plotWidth,
                  top: plotTop,
                  bottom: plotBottom,
                ),
              ),
            ),
            for (final v in scale.gridValues)
              Positioned(
                left: plotWidth + 8,
                top: y(v) - 7,
                child: Text(formatAxisMoney(v), style: AppText.micro.copyWith(color: AppColors.text3)),
              ),
            Positioned(left: 0, top: _height - 16, child: _axis(formatDayAxis(first))),
            Positioned(
              left: plotWidth / 2 - 30,
              width: 60,
              top: _height - 16,
              child: _axis(formatDayAxis(middle), align: TextAlign.center),
            ),
            Positioned(
              left: plotWidth - 60,
              width: 60,
              top: _height - 16,
              child: _axis(formatDayAxis(last), align: TextAlign.right),
            ),
            if (_active != null) _tooltip(widget.candles[_active!], plotWidth, width),
          ]),
        ),
      );
    });
  }

  Widget _axis(String text, {TextAlign align = TextAlign.left}) =>
      Text(text, textAlign: align, style: AppText.micro.copyWith(color: AppColors.text3));

  Widget _tooltip(Candle c, double plotWidth, double width) {
    final slot = plotWidth / widget.candles.length;
    final x = slot * (_active! + 0.5);
    // clamped so the box never spills past either edge
    final left = (x - _tooltipWidth / 2).clamp(0.0, width - _tooltipWidth);
    Widget pair(String label, double value) => Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: AppText.tip.copyWith(color: AppColors.onTooltip2)),
          const SizedBox(width: 6),
          Text(formatMoney(value).substring(1), style: AppText.tip),
        ]);
    return Positioned(
      left: left,
      top: 0,
      width: _tooltipWidth,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: AppColors.tooltip, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(formatDayTooltip(c.date), style: AppText.tip.copyWith(color: AppColors.onTooltip2)),
          const SizedBox(height: 6),
          Row(children: [pair('Open', c.open), const SizedBox(width: 14), pair('High', c.high)]),
          const SizedBox(height: 6),
          Row(children: [pair('Close', c.close), const SizedBox(width: 14), pair('Low', c.low)]),
        ]),
      ),
    );
  }
}

class CandlePainter extends CustomPainter {
  CandlePainter({
    required this.candles,
    required this.scale,
    required this.active,
    required this.plotWidth,
    required this.top,
    required this.bottom,
  });

  final List<Candle> candles;
  final ChartScale scale;
  final int? active;
  final double plotWidth;
  final double top;
  final double bottom;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double v) => top + scale.fraction(v) * (bottom - top);

    final grid = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (final v in scale.gridValues) {
      canvas.drawLine(Offset(0, y(v)), Offset(plotWidth, y(v)), grid);
    }

    final slot = plotWidth / candles.length;
    // bodies shrink with the slot so the all view still fits, capped at 6px like the design
    final body = math.max(1.0, math.min(6.0, slot * 0.6));
    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final x = slot * (i + 0.5);
      final color = !c.active ? AppColors.neutral : (c.isUp ? AppColors.up : AppColors.down);
      final paint = Paint()..color = color;
      // the wick spans the day's range, the body spans open to close with a 2px floor so flat days stay visible
      canvas.drawRect(Rect.fromLTRB(x - 0.75, y(c.high), x + 0.75, y(c.low)), paint);
      final t = math.min(y(c.open), y(c.close));
      final b = math.max(y(c.open), y(c.close));
      canvas.drawRect(Rect.fromLTRB(x - body / 2, t, x + body / 2, math.max(b, t + 2)), paint);
    }

    final index = active;
    if (index != null) {
      final x = slot * (index + 0.5);
      canvas.drawLine(
        Offset(x, top - 8),
        Offset(x, bottom),
        Paint()
          ..color = AppColors.text.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
      canvas.drawCircle(Offset(x, y(candles[index].close)), 4, Paint()..color = AppColors.text);
    }
  }

  @override
  bool shouldRepaint(CandlePainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.candles != candles || oldDelegate.plotWidth != plotWidth;
}
```

- [ ] **Step 4: Implement the screen**

`lib/screens/balance_screen.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/balance.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/balance_chart.dart';
import '../widgets/delta.dart';
import '../widgets/hero_block.dart';
import '../widgets/stat_row.dart';
import '../widgets/tab_page.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // the candlestick endpoint already accepts several months, so all mode is one request
    return AsyncView<List<Candle>>(
      load: () => api.fetchCandles(selection.monthsFrom(months)),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<Candle> candles) {
    if (candles.isEmpty) {
      return const TabPage(children: [Text('No balance data for this period.', style: AppText.caption)]);
    }
    final stats = BalanceStats.from(candles);
    final scope = switch (selection) {
      MonthSelection() => 'this month',
      AllSelection() => 'since ${monthShort(months.first)}',
    };
    return TabPage(children: [
      HeroBlock(
        label: 'Balance',
        figure: Text(formatMoney(stats.close), style: AppText.hero),
        footer: DeltaAmount(value: stats.delta, triangleSize: 10, style: AppText.chip, colorAmount: true, suffix: scope),
      ),
      const SizedBox(height: AppSpace.section),
      BalanceChart(candles: candles),
      const SizedBox(height: AppSpace.section),
      StatRow(items: [
        StatItem('High', formatMoney(stats.high)),
        StatItem('Low', formatMoney(stats.low)),
        StatItem('Active days', '${stats.activeDays}'),
      ]),
    ]);
  }
}
```

- [ ] **Step 5: Run tests**

Run: `flutter test test/screens/balance_screen_test.dart && flutter analyze lib/screens/balance_screen.dart lib/widgets/balance_chart.dart test/screens/balance_screen_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 6: Commit**

```bash
git add lib/screens/balance_screen.dart lib/widgets/balance_chart.dart test/screens/balance_screen_test.dart
git commit -m "feat: balance screen with restyled candlestick chart and all mode"
```

---

### Task 11: Heatmap screen

**Files:**
- Modify (replace stub): `lib/screens/heatmap_screen.dart`
- Test: `test/screens/heatmap_screen_test.dart`

**Interfaces:**
- Consumes: `ApiClient.fetchHeatmap`, `HeatMonth`, `HeatDay`, `HeatStats`, `HeatLevel`, `heatLevel`, `Selection.monthsFrom`, `formatMoney`, `formatSignedMoney`, `formatDayShort`, `monthYear`, `AsyncView`, `TabPage`, `HeroBlock`, `StatRow`, `StatItem`, `SectionHeader`, theme
- Produces: `HeatmapScreen` body, plus `HeatCell({required HeatDay day, required HeatLevel level})` (public so tests can find it)

- [ ] **Step 1: Write the failing test**

`test/screens/heatmap_screen_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/models/heatmap.dart';
import 'package:estatement_app/screens/heatmap_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  tester.view.physicalSize = const Size(390 * 3, 2000 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: HeatmapScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('month mode shows spend, stats and coloured cells', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Spent'), findsOneWidget);
    expect(find.text(r'$195.00'), findsOneWidget);
    expect(find.text(r'+$800.00'), findsOneWidget);
    expect(find.text('Mon 3 Nov'), findsOneWidget);
    expect(find.text('−\$120.00'), findsOneWidget);

    final cells = tester.widgetList<HeatCell>(find.byType(HeatCell)).where((c) => c.day.inMonth).toList();
    expect(cells, hasLength(30));
    final third = cells.firstWhere((c) => c.day.date.day == 3);
    expect(third.level, HeatLevel.l4);
    final second = cells.firstWhere((c) => c.day.date.day == 2);
    expect(second.level, HeatLevel.income);
    expect(HeatCell.fill(HeatLevel.income), AppColors.posTint);
    expect(find.text('Less'), findsOneWidget);
    expect(find.text('Income'), findsNWidgets(2));
  });

  testWidgets('all mode stacks months newest first under their names', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$255.00'), findsOneWidget);
    final nov = tester.getTopLeft(find.text('November 2025')).dy;
    final oct = tester.getTopLeft(find.text('October 2025')).dy;
    expect(nov < oct, isTrue);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/screens/heatmap_screen_test.dart`
Expected: FAIL, `HeatCell` undefined.

- [ ] **Step 3: Implement**

`lib/screens/heatmap_screen.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/heatmap.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import '../widgets/async_view.dart';
import '../widgets/hero_block.dart';
import '../widgets/list_row.dart';
import '../widgets/stat_row.dart';
import '../widgets/tab_page.dart';

class HeatmapScreen extends StatelessWidget {
  const HeatmapScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // the heatmap endpoint takes one month, so all mode fetches each month in parallel
    return AsyncView<List<HeatMonth>>(
      load: () => Future.wait(selection.monthsFrom(months).reversed.map(api.fetchHeatmap)),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<HeatMonth> heat) {
    final stats = HeatStats.from(heat);
    final showMonthNames = selection is AllSelection;
    return TabPage(children: [
      HeroBlock(label: 'Spent', figure: Text(formatMoney(stats.spent), style: AppText.hero)),
      const SizedBox(height: AppSpace.section),
      StatRow(items: [
        StatItem('Income', '+${formatMoney(stats.income)}', color: AppColors.pos),
        StatItem('Peak day', stats.peakDate == null ? '-' : formatDayShort(stats.peakDate!)),
        StatItem('Peak spend', formatSignedMoney(-stats.peakSpend)),
      ]),
      const SizedBox(height: AppSpace.section),
      const _WeekdayRow(),
      for (final m in heat) ...[
        if (showMonthNames)
          Padding(padding: const EdgeInsets.only(top: 16), child: SectionHeader(monthYear(m.month)))
        else
          const SizedBox(height: 6),
        for (final week in m.weeks)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                // one scale for every month so intensities compare across the all view
                Expanded(child: HeatCell(day: week[i], level: heatLevel(week[i].value, stats.peakSpend))),
              ],
            ]),
          ),
      ],
      const SizedBox(height: 12),
      const _HeatLegend(),
    ]);
  }
}

class HeatCell extends StatelessWidget {
  const HeatCell({super.key, required this.day, required this.level});

  final HeatDay day;
  final HeatLevel level;

  static Color fill(HeatLevel level) => switch (level) {
        HeatLevel.income => AppColors.posTint,
        HeatLevel.zero => AppColors.heat[0],
        HeatLevel.l1 => AppColors.heat[1],
        HeatLevel.l2 => AppColors.heat[2],
        HeatLevel.l3 => AppColors.heat[3],
        HeatLevel.l4 => AppColors.heat[4],
      };

  // dark ink on the two brightest steps keeps the day number readable
  static Color ink(HeatLevel level) => switch (level) {
        HeatLevel.income => AppColors.pos,
        HeatLevel.l3 || HeatLevel.l4 => AppColors.onHeat,
        _ => AppColors.text2,
      };

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: day.inMonth
          ? Container(
              padding: const EdgeInsets.fromLTRB(7, 6, 0, 0),
              alignment: Alignment.topLeft,
              decoration: BoxDecoration(color: fill(level), borderRadius: BorderRadius.circular(8)),
              child: Text('${day.date.day}', style: AppText.micro.copyWith(color: ink(level))),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow();

  static const _initials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      for (var i = 0; i < 7; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(child: Text(_initials[i], style: AppText.micro.copyWith(color: AppColors.text3))),
      ],
    ]);
  }
}

class _HeatLegend extends StatelessWidget {
  const _HeatLegend();

  static Widget _swatch(Color color) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
      );

  @override
  Widget build(BuildContext context) {
    final label = AppText.micro.copyWith(color: AppColors.text3);
    return Row(children: [
      Text('Less', style: label),
      const SizedBox(width: 6),
      for (var i = 1; i <= 4; i++) ...[_swatch(AppColors.heat[i]), const SizedBox(width: 6)],
      Text('More', style: label),
      const Spacer(),
      _swatch(AppColors.posTint),
      const SizedBox(width: 6),
      Text('Income', style: label),
    ]);
  }
}
```

- [ ] **Step 4: Run tests**

Run: `flutter test test/screens/heatmap_screen_test.dart && flutter analyze lib/screens/heatmap_screen.dart test/screens/heatmap_screen_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 5: Commit**

```bash
git add lib/screens/heatmap_screen.dart test/screens/heatmap_screen_test.dart
git commit -m "feat: heatmap screen with shared intensity scale and stacked all mode"
```

---

### Task 12: Categories screen and donut

**Files:**
- Create: `lib/widgets/donut_chart.dart`
- Modify (replace stub): `lib/screens/categories_screen.dart`
- Test: `test/screens/categories_screen_test.dart`

**Interfaces:**
- Consumes: `ApiClient.fetchCategories`, `CategoryTotal`, `mergeCategories`, `Selection.monthsFrom`, `formatMoney`, `formatSignedMoney`, `AsyncView`, `TabPage`, `RowGroup`, theme
- Produces:
  - `DonutChart({required List<double> values, required List<Color> colors, required Widget center, double size = 196})`
  - `DonutPainter({required List<double> values, required List<Color> colors})`
  - `CategoryRow({required CategoryTotal item, required Color color, required IconData icon, required double fraction})`
  - the `CategoriesScreen` body

- [ ] **Step 1: Write the failing test**

`test/screens/categories_screen_test.dart`:
```dart
import 'package:estatement_app/core/selection.dart';
import 'package:estatement_app/screens/categories_screen.dart';
import 'package:estatement_app/theme/app_colors.dart';
import 'package:estatement_app/widgets/donut_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

const _months = ['2025-10', '2025-11'];

Future<void> _pump(WidgetTester tester, Selection selection) async {
  tester.view.physicalSize = const Size(390 * 3, 1400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: CategoriesScreen(api: fakeApi(), selection: selection, months: _months)),
  ));
  await tester.pumpAndSettle();
}

double _y(WidgetTester tester, String text) => tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('month mode shows the donut total and ranked rows', (tester) async {
    await _pump(tester, const MonthSelection('2025-11'));
    expect(find.text('Top categories'), findsOneWidget);
    expect(find.text(r'$594.70'), findsOneWidget);
    expect(find.text('71 transactions'), findsOneWidget);
    expect(find.text('−\$351.45'), findsOneWidget);
    expect(_y(tester, 'Food') < _y(tester, 'Leisure'), isTrue);
    expect(_y(tester, 'Leisure') < _y(tester, 'Drinks'), isTrue);
    final rows = tester.widgetList<CategoryRow>(find.byType(CategoryRow)).toList();
    expect(rows.first.color, AppColors.cat[0]);
    expect(rows.first.fraction, 1.0);
  });

  testWidgets('all mode merges months and re-ranks', (tester) async {
    await _pump(tester, const AllSelection());
    expect(find.text(r'$754.70'), findsOneWidget);
    expect(find.text('87 transactions'), findsOneWidget);
    expect(_y(tester, 'Drinks') < _y(tester, 'Leisure'), isTrue);
  });

  test('donut painter repaints only when values change', () {
    const a = DonutPainter(values: [1, 2], colors: [Color(0xFF000000)]);
    const b = DonutPainter(values: [1, 2], colors: [Color(0xFF000000)]);
    const c = DonutPainter(values: [1, 3], colors: [Color(0xFF000000)]);
    expect(a.shouldRepaint(b), isFalse);
    expect(a.shouldRepaint(c), isTrue);
  });
}
```

- [ ] **Step 2: Run to verify it fails**

Run: `flutter test test/screens/categories_screen_test.dart`
Expected: FAIL, missing `widgets/donut_chart.dart`.

- [ ] **Step 3: Implement the donut**

`lib/widgets/donut_chart.dart`:
```dart
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ring chart with the total sitting in the hole
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.values, required this.colors, required this.center, this.size = 196});

  final List<double> values;
  final List<Color> colors;
  final Widget center;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: DonutPainter(values: values, colors: colors),
        child: Center(child: center),
      ),
    );
  }
}

class DonutPainter extends CustomPainter {
  const DonutPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  // a small angular gap between segments reads cleaner than drawn separators
  static const _gap = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return;
    final radius = size.shortestSide / 2;
    // ring thickness is 20% of the radius, matching the 0.8 inner radius in figma
    final thickness = radius * 0.2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius - thickness / 2);
    final gap = values.length > 1 ? _gap : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0, sweep - gap),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = thickness
          ..color = colors[i % colors.length],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter oldDelegate) =>
      !listEquals(oldDelegate.values, values) || !listEquals(oldDelegate.colors, colors);
}
```

- [ ] **Step 4: Implement the screen**

`lib/screens/categories_screen.dart`:
```dart
import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/format.dart';
import '../core/selection.dart';
import '../models/categories.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/async_view.dart';
import '../widgets/donut_chart.dart';
import '../widgets/list_row.dart';
import '../widgets/tab_page.dart';

const _icons = {
  'food': Icons.restaurant_rounded,
  'leisure': Icons.local_activity_outlined,
  'drinks': Icons.local_cafe_outlined,
  'necessities': Icons.shopping_bag_outlined,
};

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.api, required this.selection, required this.months});

  final ApiClient api;
  final Selection selection;
  final List<String> months;

  @override
  Widget build(BuildContext context) {
    // one request per month, merged in the app because the endpoint takes a single month
    return AsyncView<List<CategoryTotal>>(
      load: () async => mergeCategories(await Future.wait(selection.monthsFrom(months).map(api.fetchCategories))),
      builder: _content,
    );
  }

  Widget _content(BuildContext context, List<CategoryTotal> items) {
    final total = items.fold(0.0, (a, c) => a + c.amount);
    final count = items.fold(0, (a, c) => a + c.count);
    final largest = items.isEmpty ? 0.0 : items.first.amount;
    return TabPage(children: [
      const Text('Top categories', style: AppText.label),
      const SizedBox(height: 20),
      if (total > 0)
        Center(
          child: DonutChart(
            // zero buckets sort last, so dropping them keeps each colour on its rank
            values: [for (final c in items) if (c.amount > 0) c.amount],
            colors: AppColors.cat,
            center: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(formatMoney(total), style: AppText.title),
              const SizedBox(height: 2),
              Text('$count transactions', style: AppText.caption),
            ]),
          ),
        )
      else
        const Text('No categorised spending yet.', style: AppText.caption),
      const SizedBox(height: 20),
      RowGroup(children: [
        for (var i = 0; i < items.length; i++)
          CategoryRow(
            item: items[i],
            color: AppColors.cat[i.clamp(0, AppColors.cat.length - 1)],
            icon: _icons[items[i].key] ?? Icons.category_outlined,
            fraction: largest == 0 ? 0 : items[i].amount / largest,
          ),
      ]),
    ]);
  }
}

class CategoryRow extends StatelessWidget {
  const CategoryRow({super.key, required this.item, required this.color, required this.icon, required this.fraction});

  final CategoryTotal item;
  final Color color;
  final IconData icon;

  // bar length relative to the largest category on screen
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: AppColors.surface2, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: AppColors.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.label, style: AppText.body),
              Text('${item.count} transactions', style: AppText.caption),
            ]),
          ),
          Text(formatSignedMoney(-item.amount), style: AppText.value),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 4,
            width: double.infinity,
            child: Stack(children: [
              const Positioned.fill(child: ColoredBox(color: AppColors.surface2)),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: fraction.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
```

- [ ] **Step 5: Run tests**

Run: `flutter test test/screens/categories_screen_test.dart && flutter analyze lib/screens/categories_screen.dart lib/widgets/donut_chart.dart test/screens/categories_screen_test.dart`
Expected: PASS, `No issues found!`

- [ ] **Step 6: Commit**

```bash
git add lib/screens/categories_screen.dart lib/widgets/donut_chart.dart test/screens/categories_screen_test.dart
git commit -m "feat: categories screen with ranked donut and matching bars"
```

---

## Phase C: Integrate

### Task 13: Merge, document and verify

**Files:**
- Modify: `CLAUDE.md` (Repository Layout, App Workflow steps 3 and 7, API Contract heatmap key format, Frontend Architecture, Theme Tokens, Known Limitations)

- [ ] **Step 1: Merge the four screen branches**

From the main checkout on `feature/redesign-dark`:
```bash
git merge --no-ff redesign/summary -m "Merge redesign/summary"
git merge --no-ff redesign/balance -m "Merge redesign/balance"
git merge --no-ff redesign/heatmap -m "Merge redesign/heatmap"
git merge --no-ff redesign/categories -m "Merge redesign/categories"
git worktree remove ../bankbuddy-summary
git worktree remove ../bankbuddy-balance
git worktree remove ../bankbuddy-heatmap
git worktree remove ../bankbuddy-categories
git branch -d redesign/summary redesign/balance redesign/heatmap redesign/categories
```
Expected: four clean merges (no conflicts, because the tasks touched disjoint files).

- [ ] **Step 2: Full verification**

Run: `flutter test && flutter analyze`
Expected: every test passes, `No issues found!`.

Run: `grep -rn "Lato\|withOpacity\|Color(0x" lib --include=*.dart | grep -v "lib/theme/" | grep -v "glass_tab_bar.dart" | grep -v "month_popover.dart"`
Expected: no output. Colour literals are allowed only in the theme, in the glass white gradients and in the popover shadow.

- [ ] **Step 3: Run the app against the backend**

Start the backend (`python -m uvicorn main:app --reload` in the backend folder), then:
```bash
flutter run -d chrome --dart-define BASE_URL=http://localhost:8000 --dart-define SESSION_ID=redesign-check
```
Upload two statements from the backend's `data/` folder and check each item against the spec:
- header: wordmark 28px, the `{Mon} ⌄ | All` switcher, then the orange +
- Summary: Saved/Overspent label, ▲/▼ triangles, Other months / By month
- Balance: delta line, candles, scrub tooltip clamped at both edges
- Heatmap: grid, legend, months stacked in All
- Categories: donut, centre total, bars in matching shades
- glass tab bar: floating, content visible through the blur while scrolling
- month popover: opens from the month segment, closes on scrim tap
- upload sheet: disabled Upload until a file is picked, a 422 message shown verbatim
Fix anything off-spec in the owning file and re-run `flutter test`.

- [ ] **Step 4: Update `CLAUDE.md`**

Edit these sections to match the new code:
- **Repository Layout / Frontend tree**: add `theme/`, `core/`, `models/` and the new `widgets/*` files, rename `candlestick_screen.dart` to `balance_screen.dart`, add `assets/fonts/` and `test/support/fake_api.dart`.
- **App Workflow step 3**: the header holds the wordmark, the month switcher and the add button. The month pills are gone, and the bottom nav is the floating glass tab bar.
- **App Workflow step 7**: tabs receive `api`, `selection` and `months`. All mode loads every month: the candlestick endpoint takes them comma-separated, while heatmap and categories send one request per month in parallel. Tab keys are `'<tab>_<selection.key>_<refreshToken>'`.
- **API Contract `/heatmap`**: the real week key format is `"2026-01-27/2026-02-02"` (pandas weekly period). The parser also accepts the old `Week_` prefix.
- **Frontend Architecture / HTTP Calls**: all calls go through `ApiClient` (`lib/core/api_client.dart`) with an injectable `http.Client`. Failures raise `ApiException`, and each tab loads through `AsyncView`.
- **Theme Tokens**: replace the old table with a pointer to `lib/theme/app_colors.dart` and the spec. The font is Inter.
- **Known Limitations**: remove "Color token duplication" and "No typed models" (both resolved). Add "All mode makes one request per month for heatmap and categories, consider a backend all-months option past about 12 months".

Run: `wc -l CLAUDE.md`
Expected: at or under 300.

- [ ] **Step 5: Commit and open the PR**

```bash
git add CLAUDE.md
git commit -m "docs: update CLAUDE.md for the premium fintech dark redesign"
git push -u origin feature/redesign-dark
```
Open a PR from `feature/redesign-dark` into `main`. Write the body with the `mattpocock-skills:pr` skill, linking the spec and the Figma file.
