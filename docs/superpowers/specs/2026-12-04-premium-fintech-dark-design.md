# Premium Fintech Dark: frontend redesign spec

Status: approved design, ready for implementation planning (2026-12-04).
Source of truth for visuals: Figma file `PluZMghsLGEIUrmGqTEE3A`, page "1 · Premium Fintech Dark"
(https://www.figma.com/design/PluZMghsLGEIUrmGqTEE3A). Where this document and the file disagree, this document wins and the file gets fixed.

## 1. Goal and scope

Replace the demo UI with a production-quality dark interface: black canvas, one orange accent reserved for actions, big Inter figures, lists sitting directly on the canvas with hairlines. No card grids, no filler captions. Every screen has one hero figure.

In scope:
- All four tabs (Summary, Balance, Heatmap, Categories), the Add Statement sheet, the empty state, loading and error states.
- The new header (wordmark, month switcher, add button) and the floating glass tab bar.
- The "All months" view for every tab.
- A shared theme (tokens and type) replacing per-screen colour constants.

Out of scope (see section 10): motion and animation, the 3D piggy hero, savings goals, backend changes.

The tab structure, endpoints, upload flow, `setState` state model and `IndexedStack` tab host stay as they are.

## 2. Tokens

All colours live in one place (`lib/theme/`), named exactly as below. No screen defines its own colours.

| Token | Hex | Use |
|---|---|---|
| bg | #0D0D0D | page background |
| surface | #171717 | switcher track, sheet |
| surface2 | #242424 | file tile, popover, badge circles |
| border | #2A2A2A | hairline dividers, switcher and popover strokes |
| text | #F5F2EF | primary text and figures |
| text2 | #9B9590 | labels, secondary text, inactive tabs |
| text3 | #6E6964 | weekday initials, legend, handle |
| accent | #FF6B00 | primary actions, active tab icon, checkmark |
| onAccent | #140A03 | text on accent |
| accentTint | #3A1E0A | icon circle behind file icons |
| pos | #3DD68C | saved / gained (triangles, income) |
| posTint | #0F2E1F | heatmap income day |
| neg | #FF6B5E | overspent / lost triangles |
| up / down | #2ECC85 / #FF5A4E | candle bodies |
| neutral | #4A4644 | no-activity candle |
| heat0..heat4 | #1A1A1A, #3A2312, #7A3A0F, #C2560A, #FF6B00 | heatmap intensity steps |
| cat1..cat4 | #FF6B00, #FF9548, #FFBF8F, #FFE6D3 | category ranks (donut and bars) |
| chipSel / onChipSel | #F5F2EF / #0D0D0D | selected switcher pill |
| tooltip / onTooltip / onTooltip2 | #242424 / #F5F2EF / #9B9590 | chart tooltip |
| scrim | #000000 | popover scrim at 60%, sheet scrim at 55% |

Spacing: page gutter 20. Section gap 28. Button radius 14. List rows 54 tall with a 1px `border` divider between rows (no divider above the first or below the last).

## 3. Typography

Font: **Inter**, bundled as an asset (Regular 400, Medium 500, Semi Bold 600; OFL licence file included). Lato is removed. All money figures use tabular figures (`FontFeature.tabularFigures()`) so widths do not jump.

| Role | Weight | Size / line | Tracking | Used for |
|---|---|---|---|---|
| wordmark | 600 | 28/34 | -0.8 | "BankBuddy" |
| hero | 600 | 56/60 | -2.4 | the one hero figure per screen |
| title | 600 | 24/30 | -0.6 | sheet title, empty title, donut centre |
| label | 500 | 14/20 | 0 | hero label ("Saved in November") |
| section | 500 | 14/20 | 0 | section headers ("Other months") |
| body | 400 | 16/22 | -0.2 | row names |
| value | 500 | 16/22 | -0.2 | row figures, stat values |
| caption | 400 | 13/18 | 0 | sub-lines, stat labels |
| chip | 500 | 13/18 | 0 | switcher text |
| button | 600 | 16/20 | 0 | buttons |
| link | 500 | 15/20 | 0 | "Change" |
| tip | 500 | 12/16 | 0 | tooltip |
| micro | 500 | 11/14 | 0 | heatmap day numbers, legend |
| tab / tabOn | 500 / 600 | 11/14 | 0 | tab labels |

## 4. Shared components

**Header.** Wordmark left. Right side: month switcher, 8px gap, add button (36px orange circle with a plus icon in onAccent). Padding 8 top, 12 bottom, 20 sides. The header and tab bar never move when switching tabs. On the empty state the switcher is hidden and the add button stays.

**Month switcher.** A pill track (surface fill, 1px border, radius 18, 2px inset, 36 tall) holding two 32-tall segments: `{Mon} ⌄` and `All`. The active segment gets the chipSel pill with onChipSel text; the inactive segment is text2 on the track. Behaviour:
- Tap the month segment while All is active: switch to month mode using the last selected month.
- Tap the month segment while month mode is active: open the month popover.
- Tap All: switch to All mode.

**Month popover.** 208 wide, surface2, 1px border, radius 18, 6px vertical padding, soft shadow, right-aligned to the switcher and 8px below it. One 44-tall row per uploaded month, newest first, written in full ("November 2025"). The selected month uses `value` style in text with an accent check; the others use `body` in text2. A 60% black scrim covers the page; the switcher stays above the scrim with an up chevron. Tapping a row selects it and closes; tapping the scrim closes.

**Delta.** A filled triangle followed by an amount with no sign character. ▲ in pos when the value is at least 0, ▼ in neg when below 0. Sizes: 24px beside the hero figure, 10px inline, 9px in list rows. There are no pills or tinted backgrounds anywhere for gains or losses.

**List row.** 54 tall, name in body/text on the left, figure in value on the right, optional delta, optional 16px chevron in text3 when the row is tappable.

**Glass tab bar.** A floating capsule 358x64, radius 32, inset 16 from the sides and 34 from the bottom (sits above the home indicator, respects safe area). Background blur 24 (`BackdropFilter`), fill white 14% to 5% top to bottom, 1px stroke white 32% to 6%, shadow black 45% offset y12 blur 32. Four equal tabs, 6px inner padding (8 at the ends). The active tab gets a white 12% lozenge (radius 26), accent icon and tabOn label in text; inactive tabs are text2. Page content scrolls underneath it with 110px bottom padding so the last row can clear the bar.

## 5. Screens (month mode)

**Summary.**
- Hero label: "Saved in {Month}" when nett_cashflow >= 0, otherwise "Overspent in {Month}". Below it the hero delta (24px triangle) and the absolute amount, e.g. ▲ $192.50.
- Breakdown rows: Allowance, Reimbursements, Outgoing (outgoing keeps its minus sign, in text colour).
- Section "Other months": every uploaded month except the selected one, newest first, each with an inline delta and a chevron. Tapping a row selects that month. Hidden when only one month exists.

**Balance.**
- Hero label "Balance", hero figure = close of the last day in range.
- Delta line: ▲/▼ (10px) + amount in pos/neg + "this month" in text2. Amount = last close minus first open.
- Candlestick chart as today (custom painter), restyled to tokens: up/down/neutral candles, gridlines in border, axis labels in caption/text3, tooltip per section 4 colours, clamped inside the chart with a reserved top band.
- Stats row: High, Low, Active days (days with has_transactions), caption labels over value figures.

**Heatmap.**
- Hero label "Spent", hero figure = sum of all negative day values (absolute).
- Stats row: Income (sum of positive day values, in pos), Peak day ("Sat 8 Nov"), Peak spend.
- Grid: weekday initials row (micro, text3), then one row per week, 7 cells, radius 8, 6px gaps, day number top-left in micro. Out-of-month days are blank. Colour: positive day = posTint with the number in pos; zero = heat0; spending days are bucketed by their share of the largest spend in view: up to 25% heat1, up to 50% heat2, up to 75% heat3, above that heat4. Numbers sit in text2 on heat0 to heat2 and onHeat on heat3 and heat4.
- Legend: "Less", heat1 to heat4 swatches, "More", then a posTint swatch with "Income".

**Categories.**
- Label "Top categories".
- Donut, 196px, ring thickness 20% of the radius, segments in rank order starting at 12 o'clock clockwise, small gaps between segments, coloured cat1 to cat4 by rank (largest first). Centre: total (title, text) over "{n} transactions" (caption, text2). Buckets with 0 are left out of the donut.
- Rows, sorted by amount: 40px surface2 circle badge with the category icon, name and "{n} transactions", amount on the right; below, a 4px bar on a surface2 track whose fill (matching cat colour) is proportional to the largest category. Row padding 12 top and bottom.

**Add Statement sheet.** Surface, top radius, handle (36x5, text3), title "Add statement", caption "UOB eStatement, PDF". Picked file tile: surface2, radius 16, accentTint icon circle, file name and size, "Change" link in accent. Full-width Upload button, accent, radius 14, 52 tall; while uploading the label becomes a spinner and the width is locked. Error and retry behaviour stays exactly as today (422 detail shown verbatim, file kept).

**Empty state.** Centred: 72px accentTint circle with the file icon, "No statements yet" (title), "Add a UOB eStatement to see your cashflow, balance and spending." (body, text2), then an "Add statement" accent button. Header shows wordmark and add button only.

## 6. All mode

The switcher's All segment puts every tab into All mode. No backend changes.

| Tab | All-mode behaviour |
|---|---|
| Summary | Label "Saved across {n} months" / "Overspent across {n} months" ("1 month" singular). Hero = sum of nett_cashflow. Breakdown rows show totals. Section is renamed "By month" and lists every month, newest first; tapping one switches to that month. |
| Balance | One continuous chart across all months (`months=` with every month). Delta reads "since {first month short name}" and is the last close minus the first open. Stats cover the whole range. |
| Heatmap | Every month stacked newest first, each block headed by its month name (section style). One shared intensity scale across all months. Hero and stats are totals across months. Data is fetched per month in parallel and merged in the app. |
| Categories | Bucket amounts and counts summed across months. Data is fetched per month in parallel and merged in the app. |

## 7. Loading, error and edge states

- **Loading (per tab):** hero figure area and rows show static surface2 placeholder blocks in their final positions, so nothing jumps when data lands. No spinners except inside the Upload button.
- **Error (per tab):** caption in text2 with the server message or "Couldn't load this view.", plus a "Retry" link in accent. The header and tab bar stay usable.
- **Dashboard-level states** keep today's logic (loading, empty on HTTP 404, error with Retry, ready).
- **Overspent month:** label and triangle change as in section 5; nothing else changes.
- **One uploaded month:** the switcher still shows; "Other months" is hidden in month mode.
- **Long month lists:** the popover scrolls past 6 rows.

## 8. Architecture notes for the plan

- `lib/theme/`: colour tokens, the text style roles above, spacing constants. Replaces every per-screen `static const` palette (closes the CLAUDE.md TODO).
- `lib/widgets/`: header, month switcher, month popover, delta, list row, glass tab bar, donut painter. Each screen composes these.
- Selection state in `DashboardScreen`: the selected month plus an All flag (or a small sealed type), passed down to tabs. Tab ValueKeys include both so switching modes refetches.
- Screens accept an optional `http.Client` so widget tests can inject `MockClient` (package:http/testing). Default behaviour is unchanged.
- No new state-management library. One new dependency at most is acceptable only if it replaces custom code with less code; the donut and glass are plain Flutter (`CustomPainter`, `BackdropFilter`).

## 9. Testing

- Widget test per screen, month mode and All mode, with `MockClient` responses taken from the API contract samples: asserts the hero label and figure, row values and delta direction.
- Switcher tests: mode toggling, popover open and select, last month remembered.
- Edge tests: overspent month, single month, 404 empty state, error with retry.
- `flutter analyze` clean (no new infos), existing smoke test kept.

## 10. Deferred and planned improvements

- **Motion:** deferred. The Figma "Motion notes" frames hold the intended behaviour (hero count-up, switcher pill slide, staggered rows, candle draw-in, heat wave, bar growth, sheet spring). Build with no custom motion now, keeping widgets structured so these can be added without layout changes.
- **3D glass piggy hero** on Summary, filled by progress toward a savings goal (approach: pre-rendered glass layers with a shader-driven liquid between them).
- **Savings goal:** one monthly goal stored on device first, per-month goals later.
- **Overspent piggy state:** red drain film (after the piggy exists).
- **Backend "all months" option** for heatmap and categories once sessions hold about 12 or more months.
