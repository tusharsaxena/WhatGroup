# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. This run's `docs/test-sim/2026-12-09/` and
`docs/settings-rework/2026-12-09/` bundles have ended (their ledgers are settled), so they are frozen
(documentation-§3), and this pass records its outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list or member rows name WhatGroup, the clusters that reach it by
category, and the *Late rows* table.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-08 | Optional: drop the one-row *Timing* subgroup so `notify.delay` leads *Notifications* unheaded under U-05b(c); keep the path; update `docs/settings-panel.md` and the smoke row | Done by the re-vendor: B3, `015ecbc` (`settings/Schema.lua`, `docs/settings-panel.md`, `docs/common-tasks.md`, `README.md`, PANEL-2 amended with its pass mark off, a characterization case in `tests/test_panel.lua`). This pass also fixes the one place B3 missed: the drawn sketch at the top of `settings/Schema.lua` still showed a `-- Timing --` heading over the row, and now shows it unheaded. The settings rework's frozen gap row (`docs/settings-rework/2026-12-09/APPROVAL.md` C3) closes here: resolved upstream in v2.129.0. |
| G-11 | Pick up the fix on re-vendor; check the bound test-mode set is value-based; add a *Reset all settings ends test mode* case | Done by the re-vendor: B2, `43a502e`. The composer owns `default = false`; `tests/test_testmode.lua` holds the reset case and a new case that the sweep's write while off is silent. The pre-existing picker interaction it surfaced is side finding RV130-SF-1. |
| G-22 | Optional cleanup: drop the runner's hand-threaded secret keys now that `Kit.expose` carries them | Done by the re-vendor: B5, `7c7d9da`. |
| G-23 | Pick up kit 73; name `docs/test-sim/` and `docs/settings-rework/` in the Documentation map's out-of-scope sentence | Done by the re-vendor: kit 73 in `8f743f3`, and B4, `527fe32`. `tests/prose_waivers.lua` never carried a `skipDirs` waiver, so nothing to delete. |
| G-37 (by category) | Every other addon with a settings-page StaticPopup: refuse it in combat through `O.RefuseInCombat` | Done by the re-vendor: B1, `97693c9` (press and `OnAccept`; new COMBAT-16, COMBAT-1 amended). |
| G-02 (late row) | AbsorbTracker joins G-02: the Sim API document's stale host contract | Nothing owed. WhatGroup runs no simulator and reads `Sim.Sample` alone (01_DELTA.md 3e); the fix is library docs only. |
| G-48 (late row) | Standard: the simulator refusal under preview-mode's unlock-is-preview Exception | Nothing owed. WhatGroup has no simulator and its test mode is not an unlocked view. |

Category-wide consumer rows that reach every addon: G-01 and G-06 (re-vendor the standard to
v2.129.0) are done by the standards refresh below. G-12's widened anti-pattern #80 check, G-15's
*Kept current* re-look and G-30's options-ui-§22 bullet are owed at the next audit or release, not
now. G-29's `needs` is a SHOULD with no site here (declined as B9: no composed group under a feature
switch). G-39's OptionsFlow report names no row here (01_DELTA.md 3g).

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`;
  v2.129.0 is not on `master` yet). `STANDARDS.md` plus the 32 section files its Sections list links
  were fetched with `curl -fsSL`.
- 3a, the three-place reference: the TOC `## X-Standard:` URL (`WhatGroup.toc:14`), the bare README
  badge (`README.md:6`) and the `CLAUDE.md` *Standards compliance (read first)* block (stop-and-flag
  and the two-way classification intact) all match documentation-§6. No edit; none carries a version.
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 1 hit,
  `docs/test-sim/2026-12-09/02_COVERAGE.md:3`, a pointer to that bundle's own `01_INVENTORY.md §1.1`
  (not a standards citation) inside a frozen store: left standing.
- Range check of every `filename-§N` outside the frozen stores against the fetched files' `### N.`
  heading counts: nothing out of range or malformed. The two unknown hits are the literal placeholder
  `filename-§N` (`CLAUDE.md:19`, `docs/midnight-quirks.md:6`).
- 3c doc set: root `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` plus `LICENSE`; no retired
  `docs/complexity.md`, `docs/file-index.md`, `docs/conventions.md` or `docs/agent-context.md`.
- 3d quirks: roster Clients `retail` (`scripts/roster_clients.py WhatGroup`), so
  `docs/midnight-quirks.md` alone. Its vendored block's content was already byte-identical to
  client-quirks at v2.129.0; the stamp moves v2.127.0 -> v2.129.0. Nothing promoted to prune, no
  misfiled entry, no `docs/forever-quirks.md`.
- 3f: `docs/testing.md` and `docs/automated-tests/README.md` already name both checkpoints. The
  `docs/automated-tests/RESULTS.md` lead-in is runner-generated (`tests/_kit/run-automated-tests.sh`)
  and is not swept here.
- 3g: `.gitattributes` matches line-endings-§5's client body (CRLF pin, `*.sh` and `*.py`
  carve-outs, binaries marked). Straggler count 0 from the line-endings-§7 loop; no renormalization
  run or owed.
