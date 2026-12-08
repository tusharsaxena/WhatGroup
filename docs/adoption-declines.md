# LibKa0s adoption declines

**A new adoption decline is a row in this table, never a GitHub issue.** One home for every LibKa0s
module or surface WhatGroup has decided not to take, so a re-vendor reads the answer instead of
re-deriving it. A Tier 3 doc (see
[ARCHITECTURE.md → Documentation map](./ARCHITECTURE.md#documentation-map)). The closed issues linked
under *Source* are the historical records; they stay closed and are not edited. A decline that is
also a standards deviation keeps its row in
[ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations), the single home
for those, and this table points at it.

| Module or surface | Status | Reason | Decided | Source | Revisit when |
|---|---|---|---|---|---|
| `LibKa0s-Perf-1.0` (the wiring; the files load with the vendored folder) | Declined | No hot path to measure (zero `OnUpdate`, one popup-bounded countdown ticker), and `suspend` would stop a capture addon capturing | 2026-08-06 | The `performance-§12` row in [ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations); [#7](https://github.com/tusharsaxena/WhatGroup/issues/7) (LIBKA0S-15) | The register row's own re-check trigger |
| `LibKa0s-Bus-1.0` | Declined | There is no message bus for it to wrap: one shell plus one feature module, below `architecture-§4`'s threshold | 2026-09-23 | [#21](https://github.com/tusharsaxena/WhatGroup/issues/21); `docs/revendor/2026-09-23-v1.55.0/03_DECISIONS.md` | A second feature module, or a second consumer of the join data, appears |
| `LibKa0s-Item-1.0` | Declined | The addon handles LFG metadata and spell IDs, never an item link, ID or quality | 2026-08-25 | [#13](https://github.com/tusharsaxena/WhatGroup/issues/13) | The addon starts handling items |
| `LibKa0s-Pool-1.0` | Declined | The popup is a one-shot singleton with a fixed field set, repopulated in place; the panel's variable widgets are AceGUI's own pool | 2026-08-25 | [#14](https://github.com/tusharsaxena/WhatGroup/issues/14) | A surface draws a variable-length list of plain widgets |
| `Helpers.InlineButton` (Options' `InlineButtonPair`) | Declined, host-owned | The library lays two buttons at 0.492 width each and cannot express one fixed 160 px left-aligned button | 2026-08-06 | [#9](https://github.com/tusharsaxena/WhatGroup/issues/9) (LIBKA0S-09); [settings-panel.md](./settings-panel.md) | Options grows a single fixed-width button |
| `Helpers.RestoreAllDefaults` (Options' row-by-row form) | Declined, host-owned | The host's is one `db:ResetProfile()` (`options-ui-§12`), which drops keys a removed or renamed row left behind | 2026-08-06 | [#10](https://github.com/tusharsaxena/WhatGroup/issues/10) (LIBKA0S-08) | The library's member becomes a profile reset |
| DebugLog console position persistence | Not available (library gap) | `LibKa0s-DebugLog-1.0` exposes no geometry hook, so the console no longer persists its position | 2026-08-06 | [#11](https://github.com/tusharsaxena/WhatGroup/issues/11) (LIBKA0S-05); [module-map.md](./module-map.md) | DebugLog grows a position hook |
| `LibKa0s-Widgets-1.0` | **Superseded: adopted** | Declined on 2026-08-24 (no control wanted it); since adopted for the popup's title-bar marks, `W.HeaderButtons` and the lock mark's `SetArt` in `modules/FrameLayout.lua` (LibKa0s#86, AD-86-WG) | 2026-08-24 (declined); adopted later | [#12](https://github.com/tusharsaxena/WhatGroup/issues/12); [frame.md → Title-bar marks](./frame.md#title-bar-marks) | Nothing: the decline no longer holds |
| DebugLog's report seam, `D:Report` / `Serialize` (LibKa0s#79) | **Awaiting the owner's decision** | Owed at adoption: the addon makes no `:Report(` call and has no `DevTools_Dump`; the degraded stub's report arm is already pinned by `tests/test_libka0s.lua` | Undecided | `docs/audits/2026-12-08/02_DEVIATIONS.md` (*Owed at adoption*) | The owner decides; a decline becomes this row's status |
