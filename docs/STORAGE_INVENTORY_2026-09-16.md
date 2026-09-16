# Storage inventory — 2026-09-16

This inventory records the current source of truth from the working tree. It does not claim runtime migration verification.

| Key/domain | Owner | Backend | Read locations | Write locations | Current status |
|---|---|---|---|---|---|
| `credits` | `StorageService` / `CreditLedger` | SharedPreferences through `StorageService` | `StorageService.getCredits`, billing ledger | `setCredits`, `addCredits`, purchase ledger | Unified for Home and billing; runtime migration not verified |
| `credits.processedPurchases` | `CreditLedger` | SharedPreferences through `StorageService` | `processedPurchaseIds` | purchase processing | Single owner; receipt verification remains server-side unresolved |
| `pro.*` entitlement state | `ProService` | SharedPreferences through `StorageService` | billing/settings | entitlement activation methods | Local entitlement is not production billing proof |
| `history.entries.v1` | `HistoryService` | Versioned JSON in SharedPreferences | `HistoryService.all/visible`, Home | `HistoryService.record/delete/clear` | Unified for Home and generated outputs; legacy `history` compatibility remains read-only debt |
| `history` | `StorageService` legacy API | SharedPreferences | `StorageService.getHistory` only | `StorageService.addHistory` | No longer used by Home; retained for backward compatibility and requires future migration cleanup |
| `settings` | settings services | Hive and selected SharedPreferences values | settings screens/services | settings services | PARTIAL: multiple legacy Hive keys remain; no destructive migration performed |
| `haptics` | `HapticsService` | Hive box `settings` | `haptics_service.dart` | `haptics_service.dart` | Legacy Hive key; migration pending |
| model files | `ModelManager` | app support/cache filesystem | model manager/native bridges | verified atomic `.part` rename | Source-level checksum/atomicity only; device/download not runtime verified |
| exports | `ExportService` / `HistoryService` | app filesystem + versioned history metadata | Editor/Home/History | export and history record | Source-level only; output write not runtime tested in this environment |

## Migration policy

No user data is deleted by the current changes. `HistoryService` accepts old entries that contain only `path`, `operation`, and `createdAt`, and enriches new records without requiring a destructive rewrite. A future migration may copy legacy `history` entries into `history.entries.v1` after a backup and a version bump; that migration has not been executed here.

## Remaining storage issue

Settings still have Hive consumers beside the `StorageService` abstraction. This is documented rather than silently removed because changing the backend without a runtime migration test could lose user preferences.
