# BankBuddy

Do you remember how much you spent on boba last week? I definitely don't... so I made BankBuddy, an Android app that lets you upload an eStatement and see where your money went. Within seconds.

Tap **+** to add a statement. BankBuddy reads the month from the PDF itself. Add more months and switch between them, or tap **All** to see them together. Then, BankBuddy tells you:

* **Summary**: what you saved that month (net cashflow, e.g. ▲ $99.32), broken down into allowance, reimbursements and outgoing expenses.
* **Balance**: a daily candlestick chart of your balance. Green means you gained money that day, red means you spent more. Tap and drag across the chart to see a day's open, close, high and low balance.
* **Heatmap**: a calendar of the month shaded by how much you spent each day, with your peak day and income days marked.
* **Categories**: your spending split into food, leisure, drinks and necessities, as a donut and ranked bars.

Now you know what you spend the most on, which days you tend to spend more, and how much money you've *actually* saved.

## Screens
| Summary | Balance | Heatmap | Categories |
|---|---|---|---|
| <img src="docs/screenshots/summary.jpg" width="200" alt="Summary tab"> | <img src="docs/screenshots/balance.jpg" width="200" alt="Balance tab with a day selected"> | <img src="docs/screenshots/heatmap.jpg" width="200" alt="Heatmap tab"> | <img src="docs/screenshots/categories.jpg" width="200" alt="Categories tab"> |

| Add a statement | All months | Scrubbing the balance chart |
|---|---|---|
| <img src="docs/screenshots/add-statement.jpg" width="200" alt="Add statement sheet"> | <img src="docs/screenshots/balance-all-months.jpg" width="200" alt="Balance across all months"> | <img src="docs/screenshots/balance-scrub.gif" width="200" alt="Dragging across the balance chart"> |

## Architecture
```
Flutter App (Mobile)
       │
       │  HTTP (REST)
       ▼
FastAPI Backend (Railway)
       │
       │  camelot PDF extraction
       ▼
pandas pipeline → JSON response
```

* FastAPI Backend: Processes uploaded eStatements (PDF → CSV), works out the statement month, cleans and categorises the transactions, and generates analytics (summary, candlestick, heatmap, categories).

* Railway: Makes the FastAPI backend publicly accessible so the Flutter client can retrieve data.

* Flutter App (Dart): Makes API calls and displays the information with interactive elements.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile Frontend | Flutter / Dart |
| Chart Rendering | Hand-built with `CustomPainter` (candlestick, donut), no chart library |
| Backend | Python, FastAPI, camelot-py (PDF extraction) |
| Data Processing | pandas, numpy |
| State Management | Flutter `setState` + `IndexedStack` |

## Known Limitations
1. Outgoing minus reimbursements on Summary may not always equal Spent on Heatmap. Working to fix this ASAP.
2. Categories only counts four buckets (food, leisure, drinks, necessities), so its total is lower than your total spend by design.
3. Only supports UOB eStatement PDF format (camelot table extraction is tuned to UOB's layout).
4. Session data is in-memory, so restarting the backend clears all uploaded data.
5. On some Samsung phones, a PDF saved by another app (e.g. Google Drive) can't be opened from the Downloads view. Pick it from Documents instead.
