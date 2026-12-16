# Test and sim mode re-look: inventory (2026-12-16)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.31.2), run before the release that
follows `2.0.0-release`. Checked against the Ka0s WoW Addon Standard **v2.134.0** (fetched
2026-12-16 from `standards/STANDARDS.md` on `master`) and LibKa0s **v1.135.0** (the `CLAUDE.md`
provenance line). Roster clients: **retail** (`roster_clients.py WhatGroup`), so every table has one
client column. Branch `feat/2026-12-16-pre-release`.

The previous deep re-look is `docs/test-sim/2026-12-09/` (01 to 04 and `APPROVAL.md`, all five
approved rows landed). There is no `docs/test-sim/2026-12-14/` bundle in this repo: the 2026-12-14
collection test/sim run left WhatGroup out because its 2026-12-09 pass was fresh. The last release
answer is `docs/automated-tests/20261210-234527/ANALYSIS.md` → `## Preview and simulation data`:
**Refreshed**, citing the 2026-12-09 commits.

## What the release adds (`git log 2.0.0-release..HEAD`)

Fourteen commits, five of them feature or fix commits outside `libs/` and `tests/_kit/`. The
player-visible changes:

| Commit | Change | Surface it touches |
|---|---|---|
| `3d9cafc` | `/wg test long` and `/wg test notify long`: the held **long** sample (TS-3 of the 2026-12-09 bundle) | test mode, the one-shot preview, the chat summary |
| `3d9cafc` | Every popup value ends at the content frame's right edge on one line (LibKa0s#135 TS-SF-1) | the popup's rows |
| `3d9cafc` | *Reset all settings* re-offers the skin picker after its session sweep, so the picker's test-mode preview is not ended at once (RV130-SF-1) | the skin picker, test mode |
| `9a1ff59` | Test mode never draws the player's real name (LibKa0s#138); suite `tests/test_real_name.lua` | test mode, the one-shot preview |
| `cf72b52` | LibKa0s v1.133.0: the debug console's stock minimize mark and its fold (library-owned) | the debug console |
| `beef094` | The window fade (LibKa0s#98): **General > Window** tab (`window.fade`, `window.fadeIn`, `window.fadeOut`), the popup fades in and closes at once | the popup, the settings panel, the library windows |
| `fa2c083` | No folded mode word: the popup has no `W.Fold` (ruling D7 of the 2026-12-13 minimize rollout) | none (empty commit) |
| `807af12`, `e53b673` | LibKa0s v1.134.0 and v1.135.0 re-vendors, standard v2.133.0 and v2.134.0 | no host surface adopted |

`git diff --stat 2.0.0-release HEAD -- defaults/TeleportSpells.lua WhatGroup.toc` is empty: the
seed and the `## Interface: 120107` line are unchanged since the release, so the sample's game
content stands as TEST-16 read it in game.

## 1.1 What the addon draws

The row list is the 2026-12-09 bundle's 50 rows (its `02_COVERAGE.md`, re-read against the code
today and unchanged in meaning), plus 15 rows for what the release adds or what the standard
now asks of a surface that already existed. Rows 1 to 50 keep their numbers so the two bundles can
be compared.

### Rows 1 to 50 (carried, re-checked)

- **The popup, chrome and options (1 to 9):** window and title; title-bar marks; the test-mode
  marker; lock and drag; width 320 to 700 and height 200 to 520; master scale; master opacity;
  every skin; saved position.
- **The popup's rows (10 to 31):** Group (typical, longest); Instance (typical, `Unknown`, longest);
  Type (from `shortName`, derived); Leader (sample, nil); Role (application, leader-assigned,
  unknown); Playstyle (enum, server string, none); Teleport (ready, not learned, cooldown, secret
  cooldown, absent, tooltip placement); no capture (`No data`).
- **Modes and combat (32 to 37):** the visibility gate; Close or ESC in combat; a join in combat;
  test mode ended by combat and refused in it; stood down; `frame.autoShow` off.
- **The chat summary (38 to 47):** the full summary; each `notify.show*` toggle; Role omitted;
  Teleport tags; Teleport omitted; `Unknown` and derived Type in chat; the details link;
  `notify.enabled` off; `notify.delay`; a secret title.
- **Other surfaces (48 to 50):** the Master-controls *Test mode* checkbox; the launcher's line and
  entry; `/wg diagnostics` `testMode=`.

### Rows 51 to 65 (new in this re-look)

| # | Row | Source |
|---|---|---|
| 51 | **The one-shot preview's marker**: `/wg test notify [sparse\|long]` and the panel's *Test notification* button put the sample on the popup outside test mode | `core/TestPreview.lua:128-136` (`RunTest`), `modules/Frame.lua:1182-1233` (`ShowFrame(preview)`), preview-mode *A preview that is not the test mode wears the test strip* (v2.129.0) |
| 52 | The one-shot preview's marker on a load with no Widgets library (the title word) | `modules/FrameSkin.lua:80` (`MarkTest`), `modules/FrameLayout.lua:144-152` |
| 53 | The popup fades in on every real show (test mode, the one-shot, a real join) | `modules/Frame.lua` `fadeShow`, `showPopup` (`beef094`) |
| 54 | The popup closes at once, never fading out (protected frame) | `modules/Frame.lua` `fadeHide`, `hidePopup` |
| 55 | A double toggle mid-fade closes at once; a third press fades in afresh | `onScreen()` → `fadeShown()` |
| 56 | Fade-in 0 s, and the fade off: an instant show | `profile.window` through `W.RegisterFade` (`core/WhatGroup.lua` `OnInitialize`) |
| 57 | The fade ends at the master opacity; an opacity write mid-fade is where it ends | `restingAlpha()`, `ApplyFrameAlpha` |
| 58 | A close in combat mid-fade-in stays invisible (resting alpha 0 while soft-hidden) | `restingAlpha()`; combat |
| 59 | The **General > Window** tab's three rows | `settings/Panel.lua` (`O.FadeRows`), options-ui-§24 |
| 60 | The library's own windows (debug console, copy window, skin picker) fade per the Window tab | library-owned, registered by `W.RegisterFade` |
| 61 | `/wg test notify long` prints the whole title and instance path in chat | `core/WhatGroup.lua` `ShowNotification` on the long sample |
| 62 | No test-mode route draws the player's real name | `tests/test_real_name.lua` (`9a1ff59`) |
| 63 | *Reset all settings* re-offers the skin picker after the sweep, its test-mode preview up | `settings/Schema.lua` `Helpers.RestoreAllDefaults`, `core/WhatGroup.lua` `reloadProfile` |
| 64 | The debug console folds to its title bar (stock minimize mark, library-owned) | LibKa0s v1.133.0 DebugLogWindow 6 |
| 65 | No sample's synthetic id (`activityID` 990001) reaches a client read | `core/TestPreview.lua:48-49`, `:92-93`; preview-mode *MUST NOT hand an invented game-content id to the client* (v2.129.0) |

### Event-driven features

Unchanged from the 2026-12-09 list (the join, the details link, a dropped application, leaving the
group, a leader-assigned role, a combat edge, a teleport cooldown expiring, a profile switch,
`notify.delay`). The release adds two event-shaped behaviors, both with a vehicle a player can use:

- **The fade** runs on every show and hide. Test mode and the one-shot preview are its vehicle
  (FADE-2 to FADE-7 drive it through `/wg test`).
- **The picker's re-offer after *Reset all settings*** runs on the reset itself, which the player
  triggers (TEST-10, SKIN-45).

## 1.2 The inventory

Discovery commands from the spec, over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
The name pattern finds `core/TestPreview.lua`, `tests/test_testmode.lua`, `tests/test_skin_picker.lua`
and the showcase media; the switch grep finds the rest below.

### A. Test mode

- **Switch and handler.** The `sessionOnly` schema row `state.testMode`, written through
  `Helpers.Set` by every surface: `/wg test` and `on|off` (`settings/Slash.lua`, `TEST_MODE_VERBS`
  and `runTest`), the Master-controls *Test mode* row (`settings/Panel.lua`, composed), the launcher's
  *Test mode* entry (`core/LauncherSetup.lua` → `SlashToggleTestMode`), and the skin picker's eye
  (`core/SkinSetup.lua`, `mode = "test"`). The mode itself is `startTestMode` / `endTestMode` in
  `modules/Frame.lua` (`:1081` and `:1102`).
- **What ends it.** Its own switch; the strip's *End test mode*; Close or ESC; an explicit show
  (`ShowFrame`, including `/wg test notify`); *Reset all settings*; `PLAYER_REGEN_DISABLED`
  (`EndTestModeForCombat`). Refused in combat.
- **Data sets.** `WhatGroup:SampleInfo(variant)` (`core/TestPreview.lua:111-115`):
  - **default** (`defaultSample`, `:76-109`): Windrunner Spire +12, map 2805, the DAMAGER role, the
    FunSerious playstyle, three members.
  - **sparse** (`sparseSample`, `:41-58`): empty optional fields, no `mapID`, no role.
  - **long** (`longSample`, `:64-68`, new since `2.0.0-release`): the default with the longest title
    and instance path.
  - All three are deterministic (no PRNG) and session-only (`previewInfo`, a file local of
    `modules/Frame.lua:51`; never `pendingInfo`, never SavedVariables). The read path is
    `shownInfo()` → `PopulateFields`, the same as a live capture.
- **State words.** `/wg test sparse` and `/wg test long` hold their sample
  (`WhatGroup:HoldTestSample`, `modules/Frame.lua:1138`); a bare `/wg test` toggles the
  default.
- **Marker.** `f.testStrip`, the library's amber `TestStrip` docked `dock = "title"`, built on test
  mode's first start (`modules/FrameLayout.lua:130-152`); with no Widgets library, the title word
  (`FrameSkin.MarkTest`). Text `L["TEST MODE: sample group info, not a real group."]`, right-click
  *End test mode*.

### B. The unlock preview

None. Unlocking only frees the drag; the popup is not drawn by the lock (`/wg unlock` is an alias of
the Lock frame row).

### C. The simulator

None. No `LibKa0s-Sim-1.0` session, no seam setup file, no `sim` verb, no *Sim mode* row. The Sim
major is used only for `Sim.Sample("retail")` (the leader). The Sim API document's host contract
H1 to H10 therefore does not bind; preview-mode *The in-game simulator* is a MAY.

### D. One-shot previews and showcases

- **The one-shot preview.** `WhatGroup:RunTest(variant)` (`core/TestPreview.lua:128-136`), reached
  from `/wg test notify [sparse|long]` and the panel's *Test notification* button (Notifications tab,
  no variant). It prints the join summary on the sample and opens the popup through
  `ShowFrame(preview)`, holding the sample in `previewInfo` until the popup is put away
  (`endPreview`, `modules/Frame.lua:1026-1031`). Stood down, it is the chat summary only. **It draws
  no strip** (`modules/FrameLayout.lua:107-108`: "The strip marks the explicit test mode only").
- **The skin picker's preview.** `core/SkinSetup.lua`'s `PREVIEW` spec enters test mode
  (skinning-§10), so it is marked by the test strip.
- **Showcase.** `media/screenshots/showcase.json` and its captures: static images, no code path.

### E. Sample people

One: the group leader, `Mockshield-Mockrealm`, read at call time from `Sim.Sample("retail")` by role
TANK (`core/TestPreview.lua:26-33`). With the Sim major absent it reads `Unknown`. No `Sample…` or
`Mock…` literal outside `tests/`; no real realm. `tests/test_real_name.lua` wraps every test-mode
route in the kit's real-name guard.

### F. Suites

| File | What it pins for test and preview | Red if the data stopped reaching the renderer? |
|---|---|---|
| `tests/test_testmode.lua` | the mode's lifetime, the checkbox and verb, the state words `sparse` and `long`, the strip (shown, docked, every end hides it, right-click, built on first start, absent with no library), the sample leader | yes: the cases read the rendered fields and the strip's shown state |
| `tests/test_frame.lua` | each row's rendering, including the long sample's one-line cut (`3d9cafc`) | yes |
| `tests/test_notify.lua` | the chat summary on the samples, the secret title through `Kit.secret` | yes |
| `tests/test_real_name.lua` | no route names the player | yes (the kit's guard) |
| `tests/test_skin_picker.lua` | the picker's test-mode preview and the reset's re-offer after the sweep | yes |
| `tests/test_frame_fade.lua` | eleven fade cases, each with `-- red under:` | yes |
| `tests/test_diagnostics.lua`, `tests/test_launcher.lua`, `tests/test_disabled.lua` | `testMode=`, the launcher line and entry, the stand-down refusal | yes |

**No case asserts that the one-shot preview carries a marker** (row 51), and **no case asserts that
`activityID` 990001 never reaches `C_LFGList.GetActivityInfoTable` or a spell read** (row 65).

### G. Smoke rows

TEST-1 to TEST-18, FADE-1 to FADE-8, POPUP-1 (`/wg test notify`), SKIN-45, DIAG-34. Every Result is
signed off except **TEST-13** (the sample leader), whose `Result:` is still blank.

### H. Docs

`docs/frame.md` (`## Test mode`, `## One-shot preview`, `## Fade`), `docs/slash-dispatch.md:248`,
`docs/scope.md`, `README.md`'s usage lines, `docs/testing.md`, `docs/test-cases.md`,
`docs/smoke-tests.md`. `docs/test-sim/` is already registered in `docs/ARCHITECTURE.md`'s
Documentation map (`:358`).

## 1.4 The client split

Retail only. No Forever column, no client gate on any sample. Every id the samples hand to a client
read is Retail's: map 2805 → spell 1254400 (*Path of the Windrunners*), validated in the 2026-11-15
seed (`defaults/TeleportSpells.lua:164`), unchanged since `2.0.0-release`, read in game by TEST-16.
`activityID` 990001 is synthetic and keys only the addon's own `TeleportSpells` table
(`core/WhatGroup.lua:772-780`); row 65 is the suite gap that pins it there.

## 1.5 Secret values and combat

Unchanged in substance from 2026-12-09. Test mode ends at combat start and refuses during it; the
one-shot preview requested in combat is deferred and replayed as the preview at combat end. The
combat-only values are the teleport cooldown pair (driven with `Kit.secret`, `tests/test_frame.lua`)
and the chat title (`Kit.secret`, `tests/test_notify.lua`, TS-5). The release adds one combat path:
**a close in combat mid-fade-in** (row 58), pinned by `tests/test_frame_fade.lua` and FADE-7. The
fader's own combat refusal is the library's.

A one-shot preview can also reach the screen in combat by the alpha-only re-show of a soft-hidden
popup. Any marker it gains (TS2-1) must show and hide there with no protected write: the strip is a
plain child frame, and the teleport button's re-anchor already queues to combat end.

## 1.7 The baseline

Run 2026-12-16 on `feat/2026-12-16-pre-release` at `96094ed`, through
`~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Gate | Retail |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 81 files |
| `lua tests/run.lua` | 1202 passed, 0 failed, 1 skipped (1203) |
| `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | 26 tests, OK |

Green: Phase 2 may run on it.
