# 05 Summary

**LibKa0s v1.129.0 -> v1.130.0, kit revision 72 -> 73.** Base from the `CLAUDE.md` provenance line (v1.129.0), cross-checked against the last payload commit `1af7ec6` and the payload itself (01_DELTA.md 3a). Run non-interactively under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4 follow-up), with the run lead's rulings standing in for the interview.

## Per-file minors

Callout 7 -> 8, Options 40 -> 41, OptionsWidgets 47 -> 48, OptionsFlow 3 -> 4, OptionsHeader 1 -> 2, OptionsCompose 21 -> 22, OptionsComposeMaster 1 -> 2, Sim 7 -> 8, SimPanel 12 -> 13, SimPanelRender 5 -> 6, WaypointArrow 3 -> 4. No new file, no file behind, no `NEEDS_*` floor rising. Moved and consumed: Options and Sim (Sim for `Sim.Sample` alone).

## Span bundle, base correction, refresh

None. The 3h listing printed nothing; Step 0 read `ok`; the tag is pushed, so this is not a refresh.

## Delivered on the copy (class A)

- The composed *Test mode* row's own `default = false` (OptionsComposeMaster 2): byte-identical here, since the host already passed it; B2 retired the host's copy.
- OptionsFlow 4's report of a no-subgroup row after a subsection: nothing here is reported.
- The skin tooltips' location wording (OptionsCompose 22): no composed font or bar group here.
- The corrected Sim 7.3.12.5 host contract: docs only, for the simulator this addon does not run.
- Kit 73's prose gate skipping `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`.

## Contract blocker

One, fixed in the re-vendor commit `8f743f3`: Options 41 adds `O.RefuseInCombat` to the live surface (`LibKa0s/Options.lua:549` at the tag; Options 41 API page, public instance table), and `tests/test_surface_parity.lua` failed until `settings/OptionsSetup.lua`'s library-absent stub carried it, answering false (no lock without the library).

## Icons and credits

`LibKa0s icons:` line kept as written (14 Open Iconic names, `CLAUDE.md:53`). The prune removed every undeclared icon and the 362 callout sounds the copy restored; a second run removed 0 (kept 16 files). No provenance split. README credits unchanged; no dead stub mirror.

## Adopted

| # | What | Commit |
|---|---|---|
| B1 | The reset popup refuses in combat through `O.RefuseInCombat`, on the press (`Settings.ConfirmResetAll`) and in `OnAccept` (options-ui-§2, anti-pattern #132; G-37). New COMBAT-16; COMBAT-1 amended, pass mark off | `97693c9` |
| B3 | `notify.delay` leads *Notifications* unheaded as its one governing row (options-ui-§7 U-05b(c), standard v2.129.0; G-08, this addon's own gap). PANEL-2 amended, pass mark off | `015ecbc` |
| B2 | The host's `defaults.testMode` retired in favor of the composer's default; a case pins the sweep's write while off as silent (G-11) | `43a502e` |
| B4 | `docs/settings-rework/` named among the frozen stores in the Documentation map and the doc gate (G-23) | `527fe32` |
| B5 | The runner takes the secret simulator from `Kit.expose` (G-22) | `7c7d9da` |

## Declined

No GitHub issue (this run makes no GitHub writes); each is a row in `docs/adoption-declines.md` with its reason and *Revisit when*: B6 `Kit.installSecretType` (no guard-then-type site), B7 `O.PageHeader{ layout }` (no band builder), B8 `O.Section{ parent }` (no bespoke editor), B9 compose `needs` (no composed group under a switch), B10 Sim `panel.close = "session"` (no simulator). Callout and WaypointArrow stay unadopted (not consumed).

## Side finding

RV130-SF-1, in the run's `plan-data/side-findings/WhatGroup.md`: Reset all settings re-offers the first-run skin picker, whose preview enters test mode, and the host's session sweep then ends that preview at once (two chat lines, picker left without its preview). Pre-existing; found while writing B2's case. Severity low; confirm in game.

## Skipped or unreached

Nothing unreached. No Forever run: the addon is Retail-only.

## Gates

Every gate run in the foreground through `~/.claude/dev-copilot/bin/ka0s-bounded`. `luacheck .` 0 warnings / 0 errors in 79 files at every commit (`.luacheckrc` excludes `libs/` and `tests/_kit/`; the seam files, `settings/` and `tests/`, are inside the checked set).

| Commit | Headless suite |
|---|---|
| `8f743f3` re-vendor | 1176 passed, 0 failed, 1 skipped (first post-copy run: 1175 passed, 1 failed, the parity blocker) |
| `97693c9` B1 | 1179 passed, 0 failed, 1 skipped |
| `015ecbc` B3 | 1180 passed, 0 failed, 1 skipped |
| `43a502e` B2 | 1181 passed, 0 failed, 1 skipped |
| `527fe32` B4 | 1181 passed, 0 failed, 1 skipped |
| `7c7d9da` B5 | 1181 passed, 0 failed, 1 skipped |

`docs/test-cases.md` regenerated and the README `Tests` badge moved with each count (1175 -> 1176 -> 1179 -> 1180 -> 1181). Largest own file `modules/Frame.lua`, 1320 lines, under the 1500 cap. Every touched file CRLF per `git check-attr eol`.
