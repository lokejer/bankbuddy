# BankBuddy — CLAUDE.md

> **Maintenance rule:** Update this file after every code change. Keep it at or under 300 lines.

---

## Overview

BankBuddy is a personal finance app for analysing UOB bank eStatements. The Dashboard is the app's root screen. The user adds a PDF statement via the "+ Add Statement" bottom sheet; the backend derives the statement month from the PDF itself, parses, cleans, and categorises every transaction, and accumulates it alongside any previously uploaded months; the Flutter frontend visualises the results as an interactive summary, OHLC candlestick chart, weekly spending heatmap, and bucketed category breakdown, switchable by month.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter ^3.11.1 (Dart), package name `estatement_app` |
| HTTP client | `package:http ^1.2.0` |
| File picker | `file_picker ^10.3.10` |
| Backend | Python, FastAPI + Uvicorn |
| PDF extraction | Camelot-py (stream flavour) + Ghostscript OCR |
| Data processing | pandas 2.3.3, numpy 2.3.4 |
| Deployment | Railway (nixpacks.toml) |

---

## Repository Layout

### Frontend — `c:\Users\lokej\Projects\bankbuddy`

```
lib/
  main.dart              # app entry point — home is DashboardScreen directly
  config.dart            # reads dart-define env vars (2 lines)
  screens/
    dashboard_screen.dart   # app root: tab host + month switcher + add-statement entry, animated bottom nav
    summary_screen.dart     # monthly cashflow cards + All/This-Month toggle
    candlestick_screen.dart # OHLC balance chart
    heatmap_screen.dart     # weekly spend grid
    categories_screen.dart  # 4-bucket spending breakdown
  widgets/
    empty_state.dart        # DashboardEmptyState — shown when a session has zero statements
    add_statement_sheet.dart # showAddStatementSheet() — PDF picker + upload bottom sheet, no month/year fields
assets/
  icon/icon.png          # 1024×1024 app icon
android/                 # flutter android platform folder
docs/
  archive/               # superseded design plans (ivory/aubergine, almond & cherry, old direction briefs) — do not build from these
pubspec.yaml
```

Chosen redesign direction: **Premium Fintech Dark** (Inter, orange accent), mocked in Figma — https://www.figma.com/design/PluZMghsLGEIUrmGqTEE3A (page 1).
Spec (source of truth for the redesign): `docs/superpowers/specs/2026-12-04-premium-fintech-dark-design.md`.

### Backend — `C:\Users\lokej\OneDrive\Desktop\dev\estatement-analysis`

```
main.py                  # FastAPI app, CORS, session store, all routes (224 lines)
process_statement.py     # two-phase PDF → DataFrame pipeline (340 lines)
analytics.py             # summary / heatmap / candlestick / categories functions (340 lines)
categories.py            # keyword-based merchant categorisation (190 lines)
requirements.txt
nixpacks.toml            # Railway build config (installs ghostscript)
CLAUDE.md                # backend-specific architecture notes
data/                    # input PDFs (apr2025.pdf … jan2026.pdf)
tables/                  # extracted CSVs (auto-generated, gitignored)
```

> For backend architecture details see the backend's own CLAUDE.md at the path above.

---

## App Workflow

```
1. App launches straight into DashboardScreen(sessionId: sessionId) — no upload gate.
2. DashboardScreen fetches GET /summary in initState to populate the month list:
     - HTTP 200 with ≥1 month → _DashState.ready; _selectedMonth defaults to the
       MOST RECENT month if currently null or no longer present in the list.
     - HTTP 404 ("no data found for session_id") → _DashState.empty — this is the
       "zero statements" signal, not an error.
     - any other failure/exception → _DashState.error (Retry button re-runs the fetch).
3. body swaps on _state: loading → spinner, empty → DashboardEmptyState (own
   "Add Statement" button), error → message + Retry, ready → month pills + 4 tabs.
   A persistent "+ Add Statement" pill lives in the header above the month pills,
   visible in both empty and ready states.
4. Tapping "+ Add Statement" opens showAddStatementSheet() (widgets/add_statement_sheet.dart):
   PDF picker only (no month/year fields) → POST /upload (fields: file, session_id).
   On HTTP 200 the sheet pops with the derived month string (e.g. "2026-01").
   On any failure (non-200 incl. 422, or connection exception) the sheet stays open,
   the picked file is preserved, and the backend's `detail` is shown verbatim for 422s.
5. Backend: PyPDF2 reads the statement's "Period: ... to ..." line to derive the
   month/year itself (see backend CLAUDE.md) → Camelot Phase 1 → Phase 2 feature
   engineering → single-month DataFrame, accumulated into the session store
   (replaces any existing rows for that derived month, including BALANCE B/F).
6. On sheet close with a non-null month: DashboardScreen re-runs the month fetch,
   sets `_selectedMonth` to the returned month, and increments `_refreshToken`.
7. Each tab fetches its own data, keyed off `_selectedMonth`:
   Tab 0 Summary    → GET /summary?session_id=...
   Tab 1 Balance    → GET /candlestick?session_id=...&months=...
   Tab 2 Heatmap    → GET /heatmap?session_id=...&month=2026-01
   Tab 3 Categories → GET /categories?session_id=...&month=2026-01
   ALL FOUR tabs (including Summary) are keyed with
   `ValueKey('${_selectedMonth}_$_refreshToken')` so every successful upload — a new
   month OR a re-uploaded/replaced month — disposes/recreates all four tabs' State
   and forces a refetch, even when `_selectedMonth` text itself hasn't changed.
```

---

## API Contract

Base URL injected at Flutter build time via `--dart-define BASE_URL=<url>`.
All requests include `session_id` (build-time constant or user-generated string).

### `POST /upload`
- Content-Type: `multipart/form-data`
- Fields: `file` (PDF bytes), `session_id` (str) — **no month/year fields**; the
  statement month is derived from the PDF itself (see backend CLAUDE.md).
- Response: `{"status": "ok", "session_id": "...", "rows": <int>, "month": "2026-01"}`
- Errors: `422` with a human-friendly `detail` if the period can't be extracted or
  resolves to more than one month; `500` for genuinely unexpected failures.
- Uploading a statement for a month already present in the session **replaces**
  that month's rows (not a duplicate-append).

### `GET /summary?session_id=`
```json
{
  "2025-08": {
    "allowance": 800.0,
    "reimbursements": 42.5,
    "outgoing": -650.0,
    "nett_cashflow": 192.5
  }
}
```

### `GET /candlestick?session_id=&months=` (comma-separated months, optional)
```json
{
  "2025-11": {
    "2025-11-01": {
      "open": 7387.3, "high": 7587.3, "low": 7387.3, "close": 7508.15,
      "has_transactions": true
    }
  }
}
```

### `GET /heatmap?session_id=&month=YYYY-MM`
```json
{
  "Week_2026-01-27": {
    "Monday": -45.0, "Tuesday": 0.0, "Wednesday": -12.5,
    "Thursday": 0.0, "Friday": -88.0, "Saturday": -30.0, "Sunday": 0.0
  }
}
```

### `GET /categories?session_id=&month=YYYY-MM`
Response is bucketed down to exactly 4 keys (`leisure`, `drinks`, `food`, `necessities`) via `BUCKET_MAP` in the backend's `analytics.py`. These 4 buckets intentionally don't reconcile to total outgoing spend — several raw categories (retail, fintech, cash, miscellaneous, transfer_in/out, balance, uncategorised) are dropped by design.
```json
{
  "leisure": {"amount": -131.8, "count": 4},
  "drinks": {"amount": -89.45, "count": 24},
  "food": {"amount": -551.45, "count": 40},
  "necessities": {"amount": -22.0, "count": 3}
}
```

---

## Frontend Architecture

### Screens

| Screen/Widget | File | Role |
|---|---|---|
| DashboardScreen | `screens/dashboard_screen.dart` | App root: animated bottom-nav tab host (IndexedStack), month pill switcher, header "+ Add Statement" entry, loading/empty/error/ready state machine |
| DashboardEmptyState | `widgets/empty_state.dart` | Shown when a session has zero uploaded statements (HTTP 404 from /summary) |
| showAddStatementSheet | `widgets/add_statement_sheet.dart` | Modal bottom sheet: PDF picker + upload, no month/year input |
| SummaryScreen | `screens/summary_screen.dart` | Monthly cashflow metric cards + All/This-Month toggle |
| CandlestickScreen | `screens/candlestick_screen.dart` | OHLC chart (custom-painted, hover tooltip) |
| HeatmapScreen | `screens/heatmap_screen.dart` | Day-of-week × week grid, colour-coded by spend |
| CategoriesScreen | `screens/categories_screen.dart` | 4-bucket spending breakdown (Leisure/Drinks/Food/Necessities) |

### State Management
- `setState()` only — no BLoC, Provider, Riverpod, or any external library.
- Each screen owns `_data`, `_isLoading`, `_error` as local state.
- `IndexedStack` in DashboardScreen preserves tab state across switches.
- Data passed between screens via constructor parameters.
- `DashboardScreen` has no `month` constructor field. `_selectedMonth` is `String?`
  (null until the first successful `/summary` fetch resolves a month list),
  `_months` is `List<String>` (init `[]`). `_state` (`_DashState`: loading/empty/
  error/ready) drives which body is shown. `_refreshToken` (int, init 0) is bumped
  on every successful upload so the ValueKey on all 4 tabs changes even when
  `_selectedMonth` text is unchanged (re-uploading the currently selected month).

### Navigation
- No upload-gate screen or pushed routes for the main flow — Dashboard is `MyApp.home` directly.
- `showModalBottomSheet` for Add Statement — no GoRouter or auto_route.
- No deep linking or URI-based routing.

### HTTP Calls
- All calls use `package:http` directly inside `initState()` — no service layer abstraction.
- Error handling: HTTP 200 = success; any other status shows `response.body` as error text.
- Network exceptions caught and displayed as "Connection error: $e".

### Theme Tokens (hardcoded as `static const` in each screen — intentional duplication for now)

| Token | Value | Usage |
|---|---|---|
| `_bg` | `#0D0D0D` | Page background |
| `_surface` | `#1A1A1A` | Card/container |
| `_surfaceElevated` | `#222222` | Elevated areas |
| `_border` | `#2A2A2A` | Container borders |
| `_orange` | `#FF6B00` | Primary accent (buttons, highlights) |
| `_textPrimary` | `#FFFFFF` | Main text |
| `_textSecondary` | `#888888` | Muted text |
| `_errorRed` | `#FF3B3B` | Errors / down candles |
| `_candleUp` | `#00C076` | Up candles (balance gain) |
| `_neutral` | `#3A3A3A` | No-activity candle |

Font: Lato (set in `ThemeData`). Charts are fully custom-painted — no `fl_chart` or similar library.

---

## Configuration

### Flutter build-time env vars (required)
```
--dart-define BASE_URL=https://your-backend.railway.app
--dart-define SESSION_ID=some-unique-string
```

### Backend runtime
- Start locally: `python -m uvicorn main:app --reload` → `http://localhost:8000`
- Ghostscript must be installed for Camelot OCR to work.
- Session store is in-memory (`dict[str, pd.DataFrame]`) — restarting the server clears all sessions.

---

## Known Limitations / Production TODOs

- **No auth:** CORS is `allow_origins=["*"]`; session_id is not cryptographically secured.
- **Session persistence:** In-memory store lost on backend restart; needs Redis or DB.
- **Hardcoded allowance detection:** `is_allowance` only flags transfers from "wei keen" ≥ $100 — not flexible.
- **Dropped rows:** Cashback ("Misc CR-Debit Card") and Interest Credit rows are dropped in `process_statement.py` lines 247-253 — must be reconsidered before production.
- **No typed models:** Flutter uses `Map<String, dynamic>` throughout — consider adding model classes for larger feature sets.
- **Color token duplication:** Same palette constants repeated in every screen — consider centralising in a `theme.dart`.
- **Sync PDF processing:** Camelot extraction is synchronous and can be slow on large statements.

---

## Issue tracking and agent docs

### Issue tracker

Issues live in GitHub Issues on lokejer/bankbuddy, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Triage: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. Work phases: phase-a/b/c. The redesign is tracked in issue #15 (sub-issues #2 to #14). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, created lazily when terms or decisions get settled. See `docs/agents/domain.md`.
