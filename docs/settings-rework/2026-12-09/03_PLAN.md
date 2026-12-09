# Settings rework 2026-12-09: plan

Phase 2b of `/dev-copilot:wow-settings-rework`, run on `02_PROPOSAL.md` as approved in `APPROVAL.md`
(decision **approve-amended**). Checked against the Ka0s WoW Addon Standard v2.128.0 and LibKa0s
v1.129.0. `01_INVENTORY.md`, `02_PROPOSAL.md` and `APPROVAL.md` are frozen; only the ledger below moves.

**Branch.** No branch is created. The run lead's fence puts this work on
`feat/2026-12-09-addon-polish`, already checked out, in place of the command's
`feat/<date>-settings-rework`.

## The approved layout

No row moves. Every `page`, `group`, `subgroup`, `solo` and declaration order stays as
`02_PROPOSAL.md` section 2 draws it, and every schema path, default and stored value is unchanged.
What changes:

- **Nine tooltip tails** (proposal section 2, *The word changes, exactly*; amendment 3): the seven
  `notify.show*` rows end `Needs Print to chat.`, and `frame.width` / `frame.height` end
  `Multiplied by Master scale on General > Master controls.` (D1). Pinned exactly by a new case.
- **Seven `disabledIf` predicates** (D2, amendment 1): each `notify.show*` row is drawn disabled
  while `notify.enabled` is false. The predicate reads `notify.enabled` through `Helpers.Get` at call
  time, never a captured value, and it is a function, because a bare path would dim the rows while
  the master is on. *Print to chat* and the three *Popup window* rows carry none.
- **S1 fixed** (amendment 2), in its own commit: `MAIN_LOGO_SIZE` and the `logoSize` line go from
  `settings/Panel.lua`, so the landing logo takes `lib.LAYOUT.LANDING_LOGO` (options-ui-§5, §8).

## The owner's answers

| Q | Answer |
|---|---|
| D1 | Yes: the Master scale tail on *Width (px)* and *Height (px)*; PANEL-21 is re-opened. |
| D2 | Yes, in this rework: `disabledIf` predicates on the seven line toggles, the tails kept. |
| D3 | No: the labels stay *Width (px)* and *Height (px)*. |
| C3 | *Timing* stays a one-row subsection; recorded as a standard gap (already in the run's `plan-data/gaps/WhatGroup.md`), not a register row. |
| C4 | *Width* and *Height* stay on Notifications. |
| S1 | Fixed here, as its own commit; already recorded in the run's `plan-data/side-findings/WhatGroup.md`. |
| S2 | No action: the tails stay English literals under the registered localization-§1 row. |

## Claude's calls

- **The predicate is one shared local** (`printToChatOff`) in `settings/Schema.lua`, so the test can
  check the seven rows carry the same function and the truth table runs once.
- **The new smoke step goes on PANEL-21,** the Notifications wording row that D1 already re-opens,
  so the rework owes one sign-off rather than two.
- **An existing case pinned the old ending.** `tests/test_panel.lua` (the "one noun per output"
  case) checked that *Width* and *Height* end on the Test mode sentence; proposal section 4 read it
  as a `find` and expected it to stay green. It now checks the Test mode sentence is still present
  and the new case pins the ending.
- **No Defaults tooltip changes:** no row changes page, so General's reset set is unchanged.
- **No strip-order case is added:** the strip does not change, and the existing case pins the
  Notifications declaration order.

## Side findings left alone

None beyond those the approval rules on. S2 stays as the localization-§1 register row covers it.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Branch and plan (no branch: the run's fence) | done | `db7c05f` |
| 2 | S1: drop the host `logoSize` copy, test pins `nil` (amendment 2) | done | `db4ec21` |
| 3 | Words: nine tooltip tails, exact-tail case (D1, amendment 3) | done | `ae56ff4` |
| 4 | Rows: seven `disabledIf` predicates, case (D2, amendment 1) | done | `32b3995` |
| 5 | Tests: case inventory and badge regenerated with each step (amendment 4): 1164, then 1165, then 1166 | done | `ae56ff4`, `32b3995` |
| 6 | Docs: settings-panel.md, ARCHITECTURE.md, schema comments, smoke PANEL-21 (re-opened, owes a sign-off) and its owed note | done | `db4ec21`, `ae56ff4`, `32b3995` |
| 7 | Gate: luacheck 0/0 in 79 files, `lua tests/run.lua` 1166 passed, 0 failed, 1 skipped; seed tests 26 OK; no file near the 1500-line cap; CRLF kept on every touched file | done | every commit |
