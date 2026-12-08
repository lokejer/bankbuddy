# BankBuddy — CLAUDE.md

> **Maintenance rule:** Update this file after every code change. Keep it at or under 300 lines.

---

## Overview

BankBuddy is a personal finance app for analysing UOB bank eStatements. The Dashboard opens an Add Statement sheet for PDF uploads. The backend derives the month from the statement, parses and categorises the transactions, and stores them alongside previously uploaded months. Summary, Balance (`balance_screen.dart`), Heatmap, and Categories show the results for a selected month or all uploaded months.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter with Dart ^3.11.1, package name `estatement_app` |
| HTTP client | `package:http ^1.2.0` |
| File picker | `file_picker ^10.3.10` |
| Backend | Python, FastAPI + Uvicorn |
| PDF extraction | Camelot-py (stream flavour) + Ghostscript OCR |
| Data processing | pandas 2.3.3, numpy 2.3.4 |
| Deployment | Railway (nixpacks.toml) |

---

## Repository Layout

### Frontend — this repository

```
lib/
  main.dart                  # builds the app theme and opens DashboardScreen
  config.dart                # reads dart-define values
  core/
    api_client.dart          # backend requests and ApiException
    format.dart              # date and money formatting
    selection.dart           # month and All selections
  models/
    balance.dart
    categories.dart
    heatmap.dart
    summary.dart
  screens/
    dashboard_screen.dart    # header, month selection, and tab host
    summary_screen.dart      # cashflow and month breakdown
    balance_screen.dart      # OHLC balance chart
    heatmap_screen.dart      # weekly spend grids
    categories_screen.dart   # category donut and ranked bars
  theme/
    app_colors.dart
    app_text.dart
    app_theme.dart
  widgets/
    add_statement_sheet.dart
    app_header.dart
    async_view.dart
    balance_chart.dart
    delta.dart
    donut_chart.dart
    empty_state.dart
    glass_tab_bar.dart
    hero_block.dart
    list_row.dart
    month_popover.dart
    month_switcher.dart
    primary_button.dart
    stat_row.dart
    tab_page.dart
    view_states.dart
assets/
  fonts/                     # Inter font files and license
  icon/icon.png              # 1024×1024 app icon
test/
  core/
  models/
  screens/
  theme/
  widgets/
  support/fake_api.dart       # fake API for widget tests
android/                 # flutter android platform folder
docs/
  agents/
  superpowers/
    specs/
    plans/
  screenshots/           # app screenshots and gif used by README.md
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
1. MyApp opens DashboardScreen(api: api), using config.dart to build the default ApiClient.
2. DashboardScreen fetches GET /summary in initState to populate the month list.
   A nonempty list enters the ready state and defaults _month to the newest month
   when the previous selection is missing. An empty list or HTTP 404 enters the
   empty state. Other failures enter the error state with a Retry action.
3. The header shows the wordmark and add button in the empty and ready states.
   When ready, the header switcher lets you choose a single month or view all
   uploaded months. The floating glass tab bar navigates the four tabs.
4. Tapping the add button opens showAddStatementSheet() (widgets/add_statement_sheet.dart):
   PDF picker only (no month/year fields) → POST /upload (fields: file, session_id).
   If the picker itself throws (Samsung refuses PDFs saved by other apps, such as
   Google Drive, when picked from the Downloads view), the sheet shows a hint to
   pick the file from Documents instead.
   On HTTP 200 the sheet pops with the derived month string (e.g. "2026-01").
   On any failure (non-200 incl. 422, or connection exception) the sheet stays open,
   the picked file is preserved, and the backend's `detail` is shown verbatim for 422s.
5. Backend: PyPDF2 reads the statement's "Period: ... to ..." line to derive the
   month/year itself (see backend CLAUDE.md) → Camelot Phase 1 → Phase 2 feature
   engineering → single-month DataFrame, accumulated into the session store
   (replaces any existing rows for that derived month, including BALANCE B/F).
6. On successful upload, DashboardScreen refreshes the month list, sets _month
   to the returned month if the refreshed list contains it, clears _allMode,
   and increments _refreshToken.
7. Each tab receives api, selection, and months. All mode loads every month.
   Summary uses GET /summary and aggregates the returned months in All mode.
   Balance sends the selected months as a comma-separated list to GET /candlestick.
   Heatmap and Categories call GET /heatmap and GET /categories respectively,
   sending one request per selected month in parallel in All mode.
   Each tab uses ValueKey('<tab>_<selection.key>_<refreshToken>') to reload on
   selection changes and successful uploads, including replacements.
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
Week keys use pandas weekly periods, such as `"2026-01-27/2026-02-02"`. The Flutter parser also accepts the legacy `Week_` prefix.

```json
{
  "2026-01-27/2026-02-02": {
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
| DashboardScreen | `screens/dashboard_screen.dart` | Header, Month / All switcher, and IndexedStack with floating glass tab bar |
| DashboardEmptyState | `widgets/empty_state.dart` | Shown when /summary returns HTTP 404 or an empty month list |
| showAddStatementSheet | `widgets/add_statement_sheet.dart` | Modal bottom sheet: PDF picker + upload, no month/year input |
| SummaryScreen | `screens/summary_screen.dart` | Cashflow metrics, deltas, and selectable month rows |
| BalanceScreen | `screens/balance_screen.dart` | Custom-painted OHLC chart with a scrub tooltip |
| HeatmapScreen | `screens/heatmap_screen.dart` | Weekly grids with a shared spend scale and stacked months in All mode |
| CategoriesScreen | `screens/categories_screen.dart` | Four spending buckets shown in a donut and matching ranked bars |

### State Management
- Stateful widgets use `setState()`. The four tabs are `StatelessWidget`s and load through `AsyncView`, which handles loading, errors, and retry.
- `IndexedStack` in DashboardScreen preserves tab state across switches.
- DashboardScreen holds `_months`, the remembered `_month`, the `_allMode` flag,
  the active `_tabIndex`, and the upload `_refreshToken`. Its `_state` determines
  whether to show loading, empty, error, or ready content.

### Navigation
- Dashboard is the app's home. The four tabs switch within that screen.
- Add Statement opens with `showModalBottomSheet`. The anchored month popover opens with `showGeneralDialog`.
- No deep linking or URI-based routing.

### HTTP Calls
- All backend calls go through `ApiClient` (`lib/core/api_client.dart`), which accepts an injectable `http.Client`.
- HTTP and connection failures raise `ApiException`. HTTP error messages use the backend's `detail` when present.
- Each tab loads typed data through `AsyncView`.

### Theme Tokens

See `lib/theme/app_colors.dart` for colour tokens and the [redesign spec](docs/superpowers/specs/2026-12-04-premium-fintech-dark-design.md) for their intended use.

`lib/theme/app_text.dart` defines typography. Inter (400, 500, 600) is bundled from `assets/fonts/`. Money styles use tabular digits. The balance and donut charts are custom-painted.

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
- **All mode request volume.** Heatmap and Categories make one request per month. Consider a backend all-months option past about 12 months.
- **Sync PDF processing:** Camelot extraction is synchronous and can be slow on large statements.

---

## Issue tracking and agent docs

### Issue tracker

Issues live in GitHub Issues on lokejer/bankbuddy, managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Triage: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix. Work phases: phase-a/b/c. The redesign is tracked in issue #15 (sub-issues #2 to #14). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repo root, created lazily when terms or decisions get settled. See `docs/agents/domain.md`.
