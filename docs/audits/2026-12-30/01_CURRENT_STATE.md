# 01 - Current state (2026-12-30)

**Repository:** Ka0s WhatGroup, `bfaa470` on `feat/2026-12-30-pre-release`, clean tree.
**Kind:** Addon (`profile=wow`, `kind=addon`; the roster carries the row). Measured against the whole addon
rule set and the whole `AUDIT.md` playbook.
**Standard:** **v2.153.1 (2026-12-30)**.
**Source of the standard:** the sibling checkout `../WowAddonStandards` at
`2a41941c8c3a2b9353ee26bb52b428234448a5c8`. All three checks passed: `git status --porcelain` printed
nothing, HEAD equals `git ls-remote origin refs/heads/master`, and a fetched `AUDIT.md` was identical.
**Roster row** (`standards/ADDONS.md:40`): Clients `Retail`; launcher entries *Enabled, Locked, Test mode, Show
window (the group popup)*; skin picker preview `test`; sim column `none`.
**Previous audit:** `docs/audits/2026-12-08/` (v2.127.0). The ID prefix `WG-` is reused; new IDs start at WG-93.
**Newest release:** 2.2.0 (2026-12-26). No later version has been cut.

Findings are in `02_DEVIATIONS.md`, evidence in `03_EVIDENCE.md`.

| Area | What the addon does now |
|---|---|
| Layout | 28 TOC-loaded authored Lua files in `core/`, `defaults/`, `locales/`, `modules/`, `settings/`. No authored file is over 1500 lines; five are in the 1000-1500 band. The seed generator is under `tools/`, `.pkgmeta`-ignored. Root `Bindings.xml`, not in the TOC. |
| TOC | Interface 120107, `AllowLoadGameType: standard`, one SavedVariables global, `X-Curse-Project-ID` present. Load-bearing lines annotated; four of the line numbers inside those comments are stale (WG-77). |
| Libraries | Ace3 set, LibSharedMedia, LibDataBroker, LibDBIcon and the whole `libs/LibKa0s/` at **v1.150.0**, the newest tag. Test kit from the same tag. `LibKa0s icons:` names 16 icons and they match the folder; `LibKa0s forever: no.`, and the Forever files are pruned. |
| LibKa0s wiring | Descriptor plus stub in `core/CoreSetup.lua`, `SkinSetup.lua`, `MediaSetup.lua`, `EnvSetup.lua`, `DebugLogSetup.lua`, `LauncherSetup.lua`, `LifecycleSetup.lua`, and `settings/SchemaSetup.lua`, `OptionsSetup.lua`, `Slash.lua`. Stubs are held to the live surface by `tests/test_surface_parity.lua`. `LibKa0s-Perf-1.0` is declined by a register row. No console, toolkit, dispatcher or harness is hand-rolled. |
| Settings | Pages: landing, General (Master controls, Notifications, Window, Skin, Keybindings), Profiles. One write seam, the Schema runtime. |
| Slash | `/wg`, 18 verbs, dispatcher from `LibKa0s-Slash-1.0`. Five feature verbs refuse while stood down; `profile` is added to the live list. |
| Disabled state | A real teardown on one latch with the `disabled` and `perf` holds. Everything registered is unregistered (03 section C). |
| Windows | One popup, at `DIALOG` from the `LAYERS` table, with settings, lock and close marks from `W.HeaderButtons`. Carved out of the minimize mark by name (standalone-windows, ruling D7). Its title and the debug console's title carry no `Ka0s`. |
| Skins | Adopted; the owner facade paints every surface. The spell icon is edged and cropped through `Skin.IconBorder`. |
| Docs | Tier 1 complete, Tier 2 answered row by row, a four-table Documentation map. The hub is 437 lines. The Retail quirks catalog is at v2.153.1, byte-identical to the source. |
| Tests | 1226 passed, 1 declared skip. Lint 0/0 in 82 files. 15 frame-budget checks, 0 over. |
| Packaging | `.pkgmeta` ignores every development path; no `externals:`. |
| Line endings | CRLF pin, both shebang carve-outs, canonical 85-line body, 0 stray files of 1117 tracked. |

## Closed since 2026-12-08

| ID | How it was checked at HEAD |
|---|---|
| WG-85 | `core/SkinSetup.lua:390-396` arms the notice retry through `O.SkinNoticeArm` with this addon's AceTimer, and `:329` cancels it at the stand-down. |
| WG-92 | `tests/test_disabled.lua:251-281` drives the retry into `"combat"`, stands down, and asserts no timer and no write. |
| WG-90 | `tests/test_disabled.lua:355-357` asserts each `__fireUnconditional` count is at least 1, per event. |
| WG-86 | The README's supported-clients sentence gives the reason, and the hub points at the per-client statement in `docs/module-map.md`. |
| WG-87 | The hub names `db.global.skinNotice` as non-setting state. |
| WG-88 | `grep -n '<[a-z][a-z -]*>' README.md` finds only the `<br>` tags the standard allows. |
| WG-89 | The three missing Tier 2 rows are in the Documentation map. |
| WG-91 | `docs/adoption-declines.md` marks issue #12's Widgets decline superseded. |
| WG-48 | No longer filed. The newest record is the 2.2.0 release's own, the checkpoint is the release, and today's sighted run crosses no threshold (03 section A). |
