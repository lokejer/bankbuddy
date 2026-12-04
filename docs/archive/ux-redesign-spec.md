# BankBuddy UX redesign

**Proposed for approval.** Polish the UOB statement demo from first launch through PDF upload and all four data views. A viewer should be able to follow which month is selected, read the most important figure at a glance, and see when an action has taken effect. This document proposes the design for approval before implementation planning or coding.

## Visual direction

Use a warm ivory canvas, white data panels, and aubergine for navigation and actions. Let large statement figures, aligned columns, and fine rules establish the hierarchy. The warm ground keeps the app frame distinct from the data surface on a shared screen. Reserve stronger color for selection, chart marks, and status so viewers can follow the presenter without searching each screen for the focal point.

| Role | Color | Application |
| --- | --- | --- |
| Canvas | `#F7F4EF` | App background and gaps between panels |
| Surface | `#FFFFFF` | Data panels, nav, sheet, and chart tooltip |
| Subtle fill | `#F0ECE6` | File tile, skeletons, bar tracks, zero-day cells |
| Rule | `#DDD6D0` | Panel borders, row dividers, passive gridlines |
| Control outline | `#8F828B` | Outlined controls where the boundary conveys meaning |
| Primary text | `#241C27` | Titles, financial figures, and chart details |
| Secondary text | `#625765` | Supporting labels, axes, and inactive tabs |
| Aubergine | `#582C61` | Primary actions with white text, selection marks, focus outlines, and category bars |
| Selected fill | `#EDE2F0` | Active month, tab, and Summary scope with aubergine foreground |
| Positive | `#146653` on `#DCEFE7` | Income and gains |
| Negative / error | `#9E3B31` on `#F8E5DE` | Losses and inline errors, paired with their existing labels or signs |
| Neutral chart mark | `#786E76` | No-activity candle |
| Heatmap spend ramp | `#F8E5DE`, `#F2C6BA`, `#E9A08E`, `#9E3B31` | Increasing spend. Use primary text for the first three tiles and white for the last. |

- **Type.** Use the repo’s Satoshi for UI and dense numerals. Set section titles at 24/30 Bold, controls at 14/20 Bold, metric values at 18/24 Bold, and labels and chart ticks at 12/16 Medium. Use Zodiak Regular at 40/46 for the leading nett cashflow and current balance amounts only. Set comparison columns, tooltips, and axis labels with tabular figures. Give every amount room to wrap into the next layout row at larger text sizes while keeping each numeric value intact.
- **Geometry.** Use 20 dp page gutters, 24 dp between sections, and 16 dp inside panels, with 16 dp panel corners and 6 dp chart-cell corners. On wide viewports, center the shell and content at a maximum width of 720 dp. Use 1 dp rules and zero shadow for data panels. Give the modal and chart tooltip a soft shadow in `#241C27` at 14% opacity, 8 dp y-offset, and 24 dp blur. Use a `#241C27` scrim at 32% opacity behind the modal.
- **States and legibility.** Give controls at least 48 × 48 dp hit areas and a 2 dp aubergine focus outline. Pair color with text, signs, shapes, or a visible selected mark. Target WCAG AA contrast for text and at least 3:1 for meaningful chart marks and control outlines. Allow section and metric layouts to grow with text scaling. Keep the Heatmap weekday order intact through horizontal scrolling when the cells need more room.

## Screen specifications

### Dashboard shell and navigation

- Place the BankBuddy wordmark at left and the aubergine **+ Add Statement** action at right in a persistent, safe-area header in the ready and empty states. Below it, place the existing chronological month pills in one horizontally scrollable row. Use a tinted fill and inset aubergine outline on the selected pill. On first load, bring the latest selected month into view. Keep subsequent selections, including months returned by upload, visible in the rail.
- Anchor an opaque white bottom bar to the safe area, with a single top rule and four equal destinations in the current order, **Summary**, **Balance**, **Heatmap**, and **Spending**. Use a compact tint behind the active icon and a bold active label. At a text size that makes the labels too wide for four columns, reflow the bar into two rows of two and stack the header action below the wordmark if needed. Keep the header, month rail, and nav fixed while the active tab scrolls, and retain tab state and scroll position when switching destinations within the same month.
- For zero statements, place the existing empty-state text and Add Statement button in a single bordered panel beneath the header and omit month controls and tab navigation until data arrives. Give a true Dashboard fetch failure a separate panel using the existing error message and Retry action. Keep tab-level failures within the active content area so the month rail and navigation stay available.

### Add Statement sheet

- Use a white bottom sheet with 24 dp top corners, a 36 × 4 dp drag handle, 24 dp horizontal padding, and the existing title and helper text. Place the PDF picker in a full-width outlined tile. After selection, retain the tile and show a PDF icon, filename, and the existing affordance to choose another file. Ellipsize the visible filename if needed and expose the full filename to assistive technology. Let the sheet body scroll when scaled text or an error exceeds the available height, with the action anchored above the bottom safe area.
- Keep **Upload** full width with a minimum height of 52 dp. Give it a disabled state until a PDF is selected. While the request is pending, keep the filename and button footprint stable, lock the picker and submit controls, and show an indeterminate indicator within the button. Keep native picker cancellation at the current sheet state.
- On failure, leave the sheet open and keep the selected PDF. Place the existing error text in a wrapping, softly tinted banner between the picker and the action. Present the backend's `detail` verbatim when supplied. On success, close the sheet and select the month derived from the PDF when the refreshed month list is ready. Reload all four data views, including when the PDF replaces the selected month. Keep the active tab.

### Summary

- Keep the existing greeting and subheading together in a compact text block. Place the **All / This Month** segmented control immediately below. **All** continues to show every available month. **This Month** follows the Dashboard selection.
- Give the first visible statement a white panel with the month and existing **Saved / Overspent** status on the top line. Place **NETT CASHFLOW** above the large Zodiak amount and separate the existing Allowance, Reimburse, and Outgoing figures with a horizontal rule. Read those three metrics left to right when they fit and in stacked label/value rows when space is limited.
- In **All**, show the remaining month panels in the current order with the same information hierarchy and use 28/34 Satoshi Bold for their nett cashflow values. Preserve signed nett cashflow and the current outgoing display convention. Surface status in the chip and arrow while leaving the headline amount in primary ink.

### Balance (Candlestick)

- Place **Current Balance** and the existing month-to-date change directly above the plot within one bordered panel. Align the delta beside the headline amount when it fits and below it on narrower layouts. Give the plot a 220 dp default height, subtle horizontal rules, readable value ticks, and the existing start and end date labels. Keep the selected month visible in the shared rail.
- Draw up candles with teal outlines and down candles filled in brick. Draw no-activity candles as slate ticks and match the existing legend to the mark shapes. Keep the current OHLC values, scale, and transaction-day logic. Place **High / Low / Active Days** in a single divided row below the panel, stacking the stats at larger text sizes.
- On hover or touch scrub, snap a thin aubergine guide to the active date and show the existing date and OHLC values in a compact tooltip. Keep its edges inside the chart area, flipping it to the opposite side of the guide when space runs out. Keep the value column tabular and the date labels stationary. Clear the inspection state on exit, release, or gesture cancellation and restore vertical scrolling after a scrub.

### Heatmap

- Put **Total Spent** in the lead position above **Income** and **Peak Day** within one metrics strip. Keep the existing calculations. Place the weekday-by-week grid on one white panel directly below, with week labels aligned along the left edge, 6 dp tile corners, and 4 dp gaps. Use short weekday headers and keep the compact signed day values as the second cue alongside tile color.
- Map negative days to four spend tints using the existing absolute-value normalization against 150. Apply ramp colors at normalized values below 0.25, 0.50, and 0.75, and the darkest color at 0.75 and above. Use mint for positive days and the neutral fill for zero. Keep the existing **Low Spend**, **High Spend**, **Income**, and **No Activity** labels in a compact key immediately below the grid, with the spend swatches in ramp order.
- Keep values readable without clipping digits. Widen columns and allow the grid to scroll horizontally at large text sizes, keeping weekday headers aligned with the cells. Give each cell an accessible weekday and value and keep the grid informational.

### Categories (Spending)

- Replace four separate cards with a single ruled panel in the existing **Leisure, Drinks, Food, Necessities** order. Place each label left and its existing currency amount right in matching rows at least 64 dp high. Keep the month in the rail above. Give all four rows the same ink and spacing.
- Put a 4 dp aubergine comparison bar beneath each row on a common track. Set the fill fraction to the category magnitude divided by the largest of the four displayed magnitudes for the selected month. Zero amounts get empty tracks. Preserve the existing empty message when all four are zero. These bars compare the four returned buckets, which cover a subset of outgoing spend. Keep the rows informational and use the existing dollar values as the precise readout.

## Motion and feedback

Use ease-out for entrances and indicator moves, ease-in for exits, and linear timing for opacity-only swaps. Respond to input in the next frame. Rapid repeated selections should retarget the indicator and render the latest selection. Keep displayed values bound to the current month and refresh state together. Apply each content reveal once when data arrives and allow users to interact while it plays.

| Interaction | Treatment |
| --- | --- |
| Press a pill, tab, upload control, or Retry | Apply an inset state overlay in 70 ms and release in 110 ms. Use aubergine at 10% opacity on pale controls and white at 16% on solid aubergine. Keyboard activation gets the same feedback. |
| Switch month | Animate the old and new pill fills over 150 ms and scroll the active pill into view in 180 ms if clipped. Clear outgoing values and chart marks as soon as the pill changes. Crossfade the neutral panel frame into the incoming view over 150 ms with a 4 dp horizontal slide toward the newly selected pill. If a loading shape has appeared, use the standard 160 ms load reveal in place of the month content transition. |
| Switch tab | Slide the active icon tint to the next destination in 180 ms and crossfade tab content in 140 ms. Keep the shell stationary and preserve the destination’s scroll position. |
| Open or dismiss Add Statement | Open with a 240 ms upward sheet slide and a scrim fade. Dismiss with a 180 ms downward slide and fade. The native document picker uses system motion. |
| Pick a PDF | Crossfade the empty picker tile into the selected file tile in 120 ms within the same footprint. |
| Submit PDF | Swap the Upload label to an indeterminate indicator over 100 ms in the fixed-height button. Keep that indicator tied to the actual request lifetime. |
| Upload fails | Reveal the inline banner in 150 ms with a fade and a 4 dp upward motion. Restore the Upload action and announce the error once. |
| Upload succeeds | Use the standard 180 ms sheet exit. As the refreshed rail selects the returned month, fade a 2 dp aubergine outline on that pill in for 100 ms and out over 300 ms. Replay the outline for a replacement upload even when the selected month stays the same. The success cue belongs to the pill and respects reduced motion. |
| Initial load or data refresh | Keep the shell in place. After 120 ms of waiting, show static shapes for the expected panel, candlestick plot, heatmap grid, or four category rows. For a first-load Dashboard request, reserve the header and a statement-panel placeholder while ready versus empty resolves. Replace placeholders with real content or the relevant empty/error state via a 160 ms fade. Fast responses skip the placeholder. |
| Change Summary scope | Move the segment indicator in 150 ms and crossfade the panel stack in 150 ms. Keep the control fixed and display the returned figures directly. |
| Inspect a candle | Fade the guide and tooltip in over 90 ms. Snap to each new date immediately during scrubbing, including the OHLC readout. Fade both out in 100 ms on release, exit, or cancellation. |
| Heatmap and category data arrive | Reveal heatmap fills and category bars with their panel’s 160 ms fade. Keep geometry fixed and reveal numeric values in the same frame as the final chart encodings. |

Honor the system reduced-motion setting by replacing slides and scrolling animations with immediate position changes, using opacity-only transitions of at most 80 ms, and keeping skeletons static. In that mode, use a static busy icon and a programmatically announced busy state for upload. Announce the completed month selection and errors through assistive technology.

## Review walkthrough

- Start with an empty session, open Add Statement, return from the native picker both with and without a PDF, and check the pending and failure states with the same visible filename. Upload successfully and confirm that the derived month appears selected. Repeat with a replacement PDF for that month and confirm that the same pill provides feedback and the displayed data refreshes.
- Switch between two populated months and all four destinations. Confirm that the shell stays stable, Summary scope is understandable from its selected segment, and loading never presents the previous month’s values as the new month’s. Check the candlestick tooltip near both chart edges, a heatmap with positive and negative days, and Categories with both mixed values and all zeros.
- Review at a narrow phone width of 320 dp, at 200% text scaling, and with reduced motion enabled. Confirm readable amounts, reachable controls, a usable Heatmap grid, stable focus, and visible feedback for success and failure.

## Non-goals

- Copy and tone work are out of scope. Existing user-facing wording, including the greeting, button and tab labels, and backend error details, supplies the interface copy.
- Illustration, new artwork, and logo work are out of scope. Humanisation in this pass means transitions, loading behavior, press feedback, and clear responses to user actions.
- Functional rework is out of scope. The existing single-PDF flow, automatic statement month detection, month replacement semantics, routes, data contracts, and financial calculations define the demo.
