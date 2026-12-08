# WhatGroup review 2026-12-08 — in-client smoke tests

Headless suites already ran in the review's measurement block. After the changes land, re-run once:
`lua tests/run.lua` and `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (expect 0/0 and the new
pass count).

## Pre-flight

- Retail client, `## Interface: 120105`. Only WhatGroup plus its OptionalDeps enabled for S-01..S-04;
  the full roster for S-10.
- `/console scriptErrors 1`. BugSack/BugGrabber if available, so `ADDON_ACTION_BLOCKED` is captured.
- A character near a target dummy (combat on demand), with at least one dungeon teleport learned.
- `/wg debug on` before each test; `/wg debug` opens the console.

## S-01 — evidence for F-001 (run BEFORE applying C-01)

- **Setup:** current build (C-01 not applied). `locked` off, *General visibility* = Always.
- **Steps:**
  1. `/wg test notify`; drop combat if needed; the popup is on screen.
  2. Attack the dummy (in combat), keep the popup visible.
  3. Press and drag the popup's title bar.
- **Expected (records the client's answer):** either an `ADDON_ACTION_BLOCKED` naming WhatGroup
  (`WhatGroupFrame:StartMoving()`) and no movement — F-001 confirmed — or the popup moves with no error,
  in which case F-001 is withdrawn and C-01 is skipped.
- **Pass / Fail:** this is an observation; record which outcome occurred.

## S-02 — C-01: drag refused in combat

- **Setup:** C-01 applied; same as S-01.
- **Steps:** repeat S-01 steps 1–3; then drop combat and drag again.
- **Expected:** in combat — no movement, no error, console shows `[Frame] popup drag refused: in combat`.
  Out of combat — the popup drags; `/reload` keeps the new position.
- **Pass:** no `ADDON_ACTION_BLOCKED` at any step, and the out-of-combat drag persists.

## S-03 — C-03: a solo roster tick keeps the outstanding application

- **Setup:** solo, not in a group. Premade Group Finder open on a dungeon listing that has a
  teleport you know.
- **Steps:**
  1. Apply as one role (e.g. DPS only).
  2. Before being invited, take a portal or hearth (loading screen).
  3. Accept the invite when it arrives.
- **Expected:** console carries no `[Capture] wiped` line between apply and accept; on join, chat
  shows `Role:` (assigned, or the role you offered) and `Teleport:` with the spell link; the popup's
  Role and Teleport rows are filled.
- **Pass:** both rows present; no stale capture after leaving the group (`/wg show` then answers
  "No group info available").

## S-04 — C-04: skin notice after combat, no poll

- **Setup:** a fresh account-wide notice state (`/run WhatGroupDB.global.skinNotice = nil`, `/reload`
  out of combat first to confirm the notice shows; dismiss it; repeat the `nil` edit).
- **Steps:** attack the dummy; while in combat, `/reload`; stay in combat 20 s; drop combat.
- **Expected:** nothing appears during combat; the notice (or picker) appears once at combat end; no
  repeated `[Skin]`/notice lines every 5 s in the console during combat.
- **Pass:** exactly one appearance, after combat.

## S-05 — C-07: preview role

- **Setup:** in a party with an assigned role of Tank (or Healer).
- **Steps:** `/wg test notify`.
- **Expected:** chat `Role:` row and popup Role row read **Damage** (the sample's), not your role.
- **Pass:** sample role shown.

## S-06 — C-08: corrupt window point

- **Steps:** `/run WhatGroupDB.global.windows = { popup = { point = "MIDDLE", relPoint = "MIDDLE", x = 0, y = 0 } }`,
  `/reload`, `/wg test`.
- **Expected:** the popup opens at the shipped anchor with no Lua error; `/run print(WhatGroupDB.global.windows.popup)` prints `nil`.
- **Pass:** no error, default anchor.

## S-07 — C-05/C-06/C-09 text

- **Steps:** `/wg help`; `/wg test bogus`; `/wg debug bogus`; `/wg reset`; `/wg debug on`, `/wg debug off`.
- **Expected:** the help row for `debug` names `/wg debug diagnostics`; the usage blocks print as
  before (enUS wording unchanged); the ON/OFF ack reads `debug logging ON` / `OFF`.
- **Pass:** wording as listed, no `nil` or raw key.

## Regression suite

- `/reload` clean; login → no Lua errors through `PLAYER_ENTERING_WORLD`.
- INSTALL-3/INSTALL-4 (`docs/smoke-tests.md`): GameMenu **Logout** works on a clean boot and after
  opening the popup (taint guard for the lazy build).
- COMBAT-13 and COMBAT-14 (`docs/smoke-tests.md:376,384`): soft-hidden controls mouse-dead; reopen in
  combat restores them; no `ADDON_ACTION_BLOCKED`.
- A real Premade Group Finder join: chat summary, popup auto-shows, teleport button casts out of combat.
- `/wg disable` then `/wg enable`: popup goes and returns per settings; `/wg config` opens while disabled.
- Profile switch on the Profiles page: size/scale/alpha apply, lock mark repaints.

## Taint-specific

- After S-02 in combat, press an action-bar ability and open the game menu (Esc) → no
  `Interface action failed because of an AddOn`.
- Settings open from `/wg config` and from Esc → Options → AddOns → Ka0s WhatGroup.

## Cross-addon (in-client half)

With every roster addon enabled: type each addon's root slash (`/wg` here) and confirm it reaches its
own addon; open Settings → AddOns and confirm each addon appears exactly once, and each multi-page
addon's pages appear once each.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| S-01 (F-001 evidence) | | | |
| C-01 / S-02 | | | |
| C-02 | headless | | |
| C-03 / S-03 | | | |
| C-04 / S-04 | | | |
| C-05 | headless/read | | |
| C-06 / S-07 | | | |
| C-07 / S-05 | | | |
| C-08 / S-06 | | | |
| C-09 / S-07 | | | |
| Regression | | | |
| Cross-addon | | | |
