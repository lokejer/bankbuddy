# BankBuddy Frontend Redesign — "Almond & Cherry" Light Theme

## Context

BankBuddy's Flutter frontend is being redesigned from its hardcoded dark theme to a light, warm, premium UI that is easy for non-technical users. The redesign is **visual/UX-layer only**: HTTP calls, endpoints, multipart payload, `setState` state model, `IndexedStack` tabs, and navigation structure stay identical. It draws on 21st.dev inspirations (KokonutUI "background-paths" hero animation), Material 3 motion/theming documentation, Fontshare typography (Indian Type Foundry — the design community's endorsed non-Google source), Refactoring UI spacing principles, and a **computationally validated palette** (OKLCH lightness/chroma, CVD ΔE, WCAG contrast — run, not eyeballed).

### Palette decision: custom Almond Milk + Black Cherry (beats Tangerine)

Validator results were decisive:

| Check | Almond & Cherry | Tangerine |
|---|---|---|
| Body text contrast | cherry on almond **12.2:1 (AAA)** | slate on white 13.2:1 (AAA) |
| Primary button text | almond on cherry **12.2:1 (AAA)** | white on `#E05D38` **3.63:1 — fails WCAG AA** |
| Candle up/down pair | `#15803D` / `#B3362A`: all 6 checks pass, CVD ΔE 15.6 | passes (ΔE 23.0) |
| Spend heatmap ramp | 5-step validated ordinal ramp, all pass | passes after same fix |
| Distinctiveness | unique, editorial, pairs with ink-stroke wave hero | generic shadcn look |

Two real risks in the custom scheme were caught **and fixed** by validation: a muted forest green read as gray on cream (chroma 0.095 < 0.10 floor → replaced with `#15803D`), and the pale ramp end vanished into cream (1.23:1 → ramp starts at `#BE8E6C`, 2.19:1). Legacy orange `#FF6B00` measures 2.17:1 on almond — retired entirely.

### Other locked decisions
- Background-paths wave animation on the **home (upload) page only**; dashboard static.
- One behavior-adjacent change, **approved via this plan**: the 6-digit `YYYYMM` TextField becomes a month/year picker (same POST payload; two unreachable validation branches removed).
- **Git workflow:** the user executes all git commands themselves — Claude never runs `git init`/`git commit`. After finishing each stage below, Claude stops, reports the files changed, and provides a suggested commit message; the user commits before the next stage begins. (Note: `c:\Users\lokej\Projects\bankbuddy` is not currently a git repository — Stage 0 is the user running `git init` + adding a Flutter `.gitignore`.)

---

## Design tokens (new `lib/theme.dart`)

Plain `abstract final class AppColors / AppText / AppSpacing / AppMotion` static consts + `buildAppTheme()` factory. No `ThemeExtension` (single theme, setState-only app, preserves `const` constructors; migration = delete local tokens, import, rename).

| Token | Value | Replaces |
|---|---|---|
| `background` | `#ECDFC9` | `_bg #0D0D0D` |
| `surface` (cards) | `#F7EFE2` (cherry text 14.07:1) | `_surface #1A1A1A` |
| `surfacePressed` | `#EFE4D0` | `_surfaceElevated #222222` |
| `border` | `#D9C7A9` | `_border #2A2A2A` |
| `ink` (primary + text) | `#341922` | `_orange` role + `_textPrimary` white |
| `onInk` | `#F7EFE2` | white button/tooltip text |
| `textMuted` | `#6B5D4C` (≥4.5:1; `#7A6A58` failed at 3.96) | `_textSecondary #888888` |
| `positive` / candleUp | `#15803D` | `#00C076`, `Colors.greenAccent` |
| `negative` / candleDown / error | `#B3362A` | `#FF3B3B`, `Colors.redAccent` |
| `neutralCandle` | `#C9BBA4` | `_neutral #3A3A3A` |
| `gridLine` | `#E2D3B8` | `#1F1F1F` |
| `positiveTint` / `negativeTint` | positive/negative @ 12% alpha | `#1A3A1A`, `#2A1500` badges |
| `heatRamp` (5 steps) | `#BE8E6C → #9E5F49 → #7C3F36 → #552830 → #341922` | `Color.lerp(#2A1500, orange)` |
| `tooltipSurface` | `#341922` (tooltip stays dark-cherry, almond text) | `#242424` |

`buildAppTheme()`: `useMaterial3: true`, explicit `ColorScheme.light` (NOT `fromSeed` — would drift from validated values), `textTheme` (below), `appBarTheme` (almond, elevation 0, `SystemUiOverlayStyle.dark`), `elevatedButtonTheme` (cherry fill, 56px height, radius `AppSpacing.radiusMd`), `inputDecorationTheme`, `cardTheme`, `progressIndicatorTheme`, `pageTransitionsTheme` with `FadeForwardsPageTransitionsBuilder` (M3 fade-forward; upload→dashboard transition comes free — `Navigator` code at [main.dart:160-166](lib/main.dart#L160-L166) untouched).

`AppMotion`: short 200ms / medium 350ms / long 500ms / entrance 700ms; `emphasized = Curves.easeInOutCubicEmphasized`, `decel = Curves.easeOutCubic`, `heroIn = Cubic(0.2, 0.65, 0.3, 0.9)` (KokonutUI title curve).

## Typography — Fontshare pairing (not Google Fonts)

Source: [Fontshare](https://www.fontshare.com) by the Indian Type Foundry — ITF Free Font License, free for commercial use, and the community-endorsed answer to "overused Google fonts" ([Untitled UI best free fonts](https://www.untitledui.com/blog/best-free-fonts), [Fontshare review](https://madegooddesigns.com/fontshare/)). Bundled locally in `assets/fonts/` — **no `google_fonts` package, no runtime font fetching** (finance app must render offline).

- **Zodiak** (display serif, warm high-contrast editorial) — screen titles, greeting, hero money figures. Weights: 700 (Bold), 400 (Regular italic optional). Matches the cream-paper/cherry-ink editorial character.
- **Satoshi** (modernist grotesque, Fontshare's flagship — the designer favorite for premium UI) — all body, labels, buttons, chart micro-text. Weights: 400 / 500 / 700 / 900. High legibility at dashboard sizes.
- Lato retired entirely (it was referenced 51× but **never bundled** — the app silently renders Roboto today; this bug dies with the migration).
- Implementation check: verify Zodiak's numerals align acceptably in the hero money figure; if digits jitter, hero figures switch to Satoshi Black 900 with `FontFeature.tabularFigures()` — decided at Stage 2 by eye.

**textTheme mapping** (kills all 51 inline `fontFamily` refs): `displayMedium` Zodiak 40/700 −1ls (nett cashflow hero), `headlineMedium` Zodiak 28/700 (Import Statement / greeting), `headlineSmall` Zodiak 24/700, `titleMedium` Satoshi 17/700 (app bars), `bodyLarge` Satoshi 16/400, `bodyMedium` Satoshi 14/400 (1.5 line-height), `bodySmall` Satoshi 12/400, `labelLarge` Satoshi 15/700 +0.3ls (buttons), `labelSmall` Satoshi 11/700 +1.2ls uppercase (eyebrows: STATEMENT MONTH etc.). Chart micro-styles (9–10px axis/cell text) → `AppText.axisLabel / cellValue / overline` consts.

## Spacing system — Refactoring UI method

Per [Refactoring UI](https://refactoringui.com/) (Wathan/Schoger): non-linear scale, adjacent steps ≥25% apart, more whitespace around groups than within them.

- `AppSpacing`: **4, 8, 12, 16, 24, 32, 48, 64** (`xs…xxxl`). All paddings/gaps snap to this scale — no more ad-hoc 6/10/14px values.
- Radii: `radiusSm 8` (chips/pills), `radiusMd 16` (inputs/buttons), `radiusLg 24` (cards, sheet tops).
- Component heights on the 8pt grid: touch targets ≥48, inputs/buttons 56, bottom nav 64 (already compliant).
- Type sizes hand-tuned (not a blind modular scale): 11/12/14/16/17/24/28/40; display line-height ~1.15, body 1.5.
- Grouping rule applied during migration: card internal padding (16/24) < gap between cards (24/32) < screen margins (24).

---

## Stage series (in order — each compiles, `flutter analyze` clean, app runnable)

Each stage = one commit-sized unit. **After each stage Claude stops, reports changed files + a suggested commit message, and waits — the user commits on their own before the next stage starts.** Screens migrate one per stage, so the app is temporarily mixed dark/light between Stages 5–9 — acceptable, noted per stage.

**Stage 0 — `git init` (user runs this)** — user initializes the repo, adds a Flutter `.gitignore`, commits the current baseline.

**Stage 1 — fonts + pubspec** — download Zodiak (700) + Satoshi (400/500/700/900) TTF/OTFs from Fontshare into `assets/fonts/`, add `fonts:` section to `pubspec.yaml`, `flutter pub get`. No visual change yet.

**Stage 2 — `lib/theme.dart`** — all token classes + `buildAppTheme()`; wire `theme: buildAppTheme()` in [main.dart:22](lib/main.dart#L22) plus `SystemChrome` dark status-bar icons / almond nav bar. App goes light-Scaffold immediately (screens still carry local dark tokens — visibly mixed, fine). Decide the hero-numeral font here by eye.

**Stage 3 — `lib/widgets/background_paths.dart`** — the KokonutUI-inspired hero widget (not yet mounted):
- API: `BackgroundPaths(color, seed, layers)`; `WaveLayerSpec` defaults per reference spec — primary 12 paths / stroke 4–7.6 / opacity 0.15–0.39 / drift 15px @ 8s; secondary 15 / 3–6.75 / 0.12–0.34 / 10px @ 6s; accent 10 / 2–4 / 0.08–0.20 / 5px @ 4s.
- ONE `AnimationController(24s)` (LCM of 8/6/4) `.repeat()`; painter gets it via `super(repaint:)` — zero setState. Per layer per frame: triangle-mirrored phase → `Curves.easeInOut` → `canvas.translate(0, -amp·eased)` (reproduces `[0,-amp,0]` infinite-reverse from one ticker).
- Path params generated once with `Random(seed)` (3 summed sine components, quadratic amplitude envelope); `Path`s built lazily per size via Catmull-Rom→cubic bezier (tension 0.4, ~24 samples), cached with prebuilt `Paint`s. `paint()` = translate + drawPath only. `shouldRepaint` false; `isComplex/willChange` hints; honor `MediaQuery.disableAnimations` (static frame).

**Stage 4 — `lib/widgets/month_year_field.dart`** — input-look `InkWell` (56px) showing "January 2026" → `showModalBottomSheet` (radiusLg top): year stepper row + 4×3 month chip grid (48dp targets, cherry selection) + Done. Not yet mounted.

**Stage 5 — `lib/main.dart` migration** — delete local tokens (lines 38-45); body in a `Stack` with `Positioned.fill(RepaintBoundary(BackgroundPaths(color: AppColors.ink)))` behind existing content; title 1.2s fade-up (`TweenAnimationBuilder`, `heroIn`) + friendlier copy; upload zone retoned (success → `positiveTint`/`positive`, keep 150ms `AnimatedContainer` + bounce controller incl. stop at line 91); error banner → `negative` tint + `AnimatedSize` slide-in; button inherits theme, spinner → `onInk`. Swap TextField → `MonthYearField`: `_monthController` → `int? _year; _month;`; `_upload()` builds the same `'YYYY-MM'`, same `monthNames` lookup, **identical `request.fields`**; regex/range branches ([main.dart:102,109-112](lib/main.dart#L102)) removed as unreachable; `_buildHint` deleted.

**Stage 6 — `dashboard_screen.dart`** — tokens deleted; nav surface/border; shadow `black@0.4` → ink @ 12%; pill → ink @ 10%, 280→350ms `emphasized`; selected `ink` / unselected `textMuted`; spacing snapped to scale.

**Stage 7 — `summary_screen.dart`** — cards → surface/border/radiusLg; badges → tints; metric cells `blue.shade300`→`ink`, greenAccent→`positive`, redAccent→`negative`; hero figure display font + tabular digits; 8px labels → ≥10px. One 700ms entrance controller, `forward()` **only on fetch-success**; header+cards in stagger helper (`FadeTransition` + slight `SlideTransition`, `Interval(i·0.08…)` decel). IndexedStack ⇒ runs once — correct.

**Stage 8 — `candlestick_screen.dart`** (highest risk) — candle logic at lines 530-532 byte-for-byte, values remapped (`neutralCandle`/`positive`/`negative`); grid → `gridLine`; crosshair → ink @ 35%; hover-dim 0.3 → 0.45; **tooltip stays dark-cherry** with `onInk` values + muted-on-cherry labels (the `_textPrimary` refs at lines 646/655 are the #1 white-on-light trap); legend/stats HIGH `positive` / LOW `negative` / ACTIVE DAYS `ink`. Grow-in: one 800ms controller on fetch-success, single `AnimatedBuilder` around the candles layer (lines 517-606), per-candle `Interval(idx/n·0.4, +0.6)` lerping body/wick heights up from the low; at t=1 geometry identical to today. Keep `RepaintBoundary` (line 503).

**Stage 9 — `heatmap_screen.dart`** — `_cellColor` ([lines 75-81](lib/screens/heatmap_screen.dart#L75-L81)): zero → `surfacePressed` + border; income → `positiveTint` + positive border; spend → index into 5-step `heatRamp` by `(|v|/150).clamp` intensity. `_cellTextColor` (lines 83-88): the `intensity>0.5 ? white : orange` flip is wrong both ways on light — becomes ramp-index-based: steps 1-2 → `ink`, 3-5 → `onInk`. Summary card TOTAL SPENT `negative` / INCOME `positive` / PEAK DAY `ink`; legend swatches from actual ramp ends; per-row cascade entrance (≤6 rows, one controller).

**Stage 10 — polish + docs** — update Android `launch_background` / web `index.html` bg to `#ECDFC9` if hardcoded dark (kills dark first-frame flash); final grep for `Colors.white` / `_textPrimary` / `0xFFFFFFFF` / stray `fontFamily:`; update `CLAUDE.md` (theme tokens table, new files `lib/theme.dart` + `lib/widgets/`, font/spacing notes — keep ≤300 lines).

## Verification (after Stage 5, then per screen stage, full pass at 10)

1. `flutter analyze` — zero issues each stage (`withValues(alpha:)`, not deprecated `withOpacity`, in new code).
2. `flutter run --dart-define=BASE_URL=… --dart-define=SESSION_ID=…` end-to-end with a real PDF from the backend's `data/` dir (backend: `python -m uvicorn main:app --reload` in `C:\Users\lokej\OneDrive\Desktop\dev\estatement-analysis`).
3. Visual pass: waves drift at 3 speeds behind static form; title fades up once; picker produces "January 2026" and POST fields unchanged; fade-forward transition, no dark flash; nav pill glides; summary cards cascade once; candles grow in staggered, dark-cherry tooltip readable, dimmed candles visible; heatmap zero-cells bordered, ramp reads light→dark, cell text flips ink→almond between ramp steps 2-3.
4. Waves perf: `flutter run --profile` + performance overlay — UI+raster <16ms idle and interacting; `debugRepaintRainbowEnabled` confirms only the wave `RepaintBoundary` repaints on ticks.

## Risks / gotchas

- Grep `Colors.white`, `_textPrimary`, `0xFFFFFFFF` after each screen — invisible-text traps.
- Neutral candle wick @ 0.4 alpha may vanish on `surface` — verify, bump to 0.6.
- Entrance `forward()` only on fetch-success; error text renders outside staggered wrappers.
- Back buttons on candlestick/heatmap tabs pop the whole dashboard — pre-existing; restyle only, do not "fix".
- `main.dart:9-10` duplicates `config.dart` consts — out of scope, leave.
- Fontshare zips ship OTF+TTF — use TTF variants; confirm exact family names in the font files match `pubspec.yaml` declarations (`Zodiak`, `Satoshi`).
