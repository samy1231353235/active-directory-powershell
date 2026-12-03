# Historical authorization test matrix

Five original validation files (May 24, 2026). The headers identify the principal as sa; the role names follow the filenames and documented plan, not verified session identity. No fresh execution.

| Test | Sales | Managers | HR | DBA | Application |
|---|---|---|---|---|---|
| T1 — Read public catalogue view | Allowed | Allowed | Denied | Allowed | Allowed |
| T2 — Read raw product cost | Denied | Allowed | Denied | Allowed | Denied |
| T3 — Read order detail view | Allowed | Allowed | Denied | Allowed | Allowed |
| T4 — Read HR salaries | Denied | Denied | Allowed | Allowed | Denied |
| T5 — Execute new order procedure | Allowed | Denied | Denied | Allowed | Denied |
| T6 — Execute stock update procedure | Denied | Allowed | Denied | Allowed | Denied |
| T7 — Read bonus function result | Denied | Denied | Allowed | Allowed | Denied |

35 recorded outcomes. No row-level customer or employee data reproduced.