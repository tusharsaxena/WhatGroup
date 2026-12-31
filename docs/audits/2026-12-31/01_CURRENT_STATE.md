# 01 - Current state (2026-12-31)

**Repository:** Ka0s WhatGroup, `ae08d73` on `feat/2026-12-30-pre-release`, clean tree.
**Kind:** Addon (`profile=wow`, `kind=addon`; the roster carries the row). Measured against the whole addon
rule set and the whole `AUDIT.md` playbook.
**Standard:** **v2.154.0 (2026-12-31)**.
**Source of the standard:** network fetch from `master` (`AUDIT.md`, `STANDARDS.md`, `ADDONS.md`, `CHANGELOG.md` and all
33 section files). The sibling `../WowAddonStandards` is clean at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60`, equal to
`origin/master`, and its section files are identical to the fetched ones.
**Roster row** (`standards/ADDONS.md:40`): Clients `Retail`; launcher entries *Enabled, Locked, Test mode, Show
window (the group popup)*; skin picker preview `test`; sim column `none`.
**Previous audit:** `docs/audits/2026-12-30/` (v2.153.1, at `bfaa470`). The ID prefix `WG-` is reused; new IDs start at WG-97.
**Newest release:** 2.2.0 (2026-12-26). No later version has been cut.

**What the standard changed since that audit:** only the save box rule (`standalone-windows`, `options-ui-§36`, anti-pattern
#151) and a count in the LibKa0s text.

Findings are in `02_DEVIATIONS.md`, evidence in `03_EVIDENCE.md`.

| Area | What the addon does now |
|---|---|
| Layout | `core/`, `defaults/`, `locales/`, `modules/`, `settings/`. No authored file is over 1500 lines; three are in the 1000-1500 band. The seed generator is under `tools/`, `.pkgmeta`-ignored. |
| TOC | Interface 120107, `AllowLoadGameType: standard`, one SavedVariables global, `X-Curse-Project-ID` present. Load-order comments name the addon's symbols, not line numbers. |
| Libraries | Ace3 set, LibSharedMedia, LibDataBroker, LibDBIcon and `libs/LibKa0s/` at **v1.152.0**, the newest tag; the test kit from the same tag (revision 84). 16 declared icons, and they match the folder. `LibKa0s forever: no.`, and the Forever files are pruned. |
| LibKa0s wiring | Descriptor plus stub for Core, Skin, Media, Env, DebugLog, Launcher, Lifecycle, Compat, Schema, Options and Slash. Perf is declined by a register row, Bus because there is no bus. Nothing is hand-rolled. |
| Settings | Pages: landing, General (Master controls, Notifications, Window, Skin, Keybindings), Profiles. One write seam. Settings coverage and the panel review have run: `docs/settings/2026-12-30/` and `2026-12-31/`, both closed, with a 14-row *Fixed by design* register. |
| Slash | `/wg`, 18 verbs, dispatcher from `LibKa0s-Slash-1.0`. A feature verb is refused by hold: the disabled line, or the perf line. |
| Disabled state | A real teardown on one latch with the `disabled` and `perf` holds (03 section C). |
| Windows | One popup, at `DIALOG`, with settings, lock and close marks. It has no text box, so the save box rule has nothing to bind to. |
| Skins | Adopted; the owner facade paints every surface. |
| Docs | Tier 1 complete, Tier 2 answered row by row, a four-table Documentation map. The hub is 439 lines. The Retail quirks catalog is at v2.154.0, byte-identical to the source. |
| Tests | 1251 passed, 0 failed, 1 declared skip. Lint 0/0 in 86 files. 15 budget checks, 0 over. Highest CCN 15. |
| Packaging | `.pkgmeta` ignores every development path; no `externals:`. |
| Line endings | CRLF pin, both shebang carve-outs, 0 stray files of 1175 tracked. |

## Closed since 2026-12-30

| ID | How it was checked at HEAD |
|---|---|
| WG-93 | `settings/Slash.lua:275` and `:278` choose the refusal by hold (`isEnabled`, `isPerfHeld`). |
| WG-94 | `tests/test_disabled.lua:511` runs each feature verb under the perf hold alone, and `skin` is in the disabled loop. |
| WG-95 | `tests/test_libka0s.lua` and `tests/test_panel.lua` are split; neither is in the band. |
| WG-96 | `docs/ARCHITECTURE.md:359` names `docs/pre-release-checklist/`. |
| WG-77 | The TOC's comments name the addon's own files and symbols, with no line numbers. |
