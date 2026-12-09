# Test and sim mode re-look 2026-12-09: plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run on `03_FIX_LIST.md` as approved in
`APPROVAL.md`. Checked against the Ka0s WoW Addon Standard v2.128.0 and LibKa0s v1.129.0, Retail
only. `01_INVENTORY.md`, `02_COVERAGE.md`, `03_FIX_LIST.md` and `APPROVAL.md` are frozen; only the
ledger below moves.

**Branch.** No branch is created. The run lead's fence puts this work on
`feat/2026-12-09-addon-polish`, already checked out, in place of the command's
`feat/<date>-test-sim`.

**Baseline** (before any fix): `luacheck .` 0 warnings / 0 errors in 79 files; `lua tests/run.lua`
1166 passed, 0 failed, 1 skipped; the seed contract's unittest OK.

## The approved fix rows

- **TS-1 (P1).** The amber `TestStrip`, docked under the title bar (`dock = "title"`), while test mode
  is on; the body moves down by the strip's offset and the teleport button re-anchors. A load with no
  Widgets library marks test mode with a title word instead. Right-click on the strip ends test mode.
  SF-3's decline clause rides this change.
- **TS-2 (P2).** The held state word `sparse`: `/wg test sparse` holds the sparse sample in test mode,
  `/wg test notify sparse` runs the one-shot preview on it.
- **TS-4 (P3).** Smoke row TEST-17, the sample's ids read in game.
- **TS-5 (P3).** Case: a `Kit.secret` title prints `<secret>` and raises nothing.
- **TS-6 (P3).** Docs for TS-1 and TS-2, the `docs/test-sim/` store in the Documentation map, the
  inventory and badge.

## The owner's answers

As `APPROVAL.md` records them: TS-2 taken with `sparse` and the notify form; TS-3 deferred behind
SF-1; TS-4 and TS-5 taken; the strip marks test mode only.

## Rows left for later

| Row | Why |
|---|---|
| TS-3 | Deferred behind SF-1 (the values have no width). The word `long` stays reserved. |

## Side findings

SF-1 is recorded in the run's side findings
(`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/WhatGroup.md`). SF-2
needs no action. SF-3 is closed by TS-1.

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-1 | done (TEST-14 owed; SF-3 closed) | this commit |
| TS-2 | done (TEST-15 owed; TEST-4 re-opened) | this commit |
| TS-4 | done (smoke row TEST-16, not the fix list's TEST-17: TS-3 and its TEST-16 are deferred, so no number is left unused) | this commit |
| TS-5 | done (falsified by a call-site `..` mutation, reverted) | this commit |
| TS-6 | pending | |
