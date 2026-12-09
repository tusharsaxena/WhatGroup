# Test and sim mode re-look — inventory (2026-12-09)

Phase 1 of `/dev-copilot:wow-test-sim-mode-data`, read-only on addon code. Frozen once the fix list
is approved.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), read from the sibling
  `../WowAddonStandards` checkout. Its HEAD `913f5eb` equals `git ls-remote origin master`, and the
  checkout is clean.
- **Library:** LibKa0s **v1.129.0** (the root `CLAUDE.md` provenance line). The Sim document is read
  at that tag: `docs/api/Sim/version-7.3.12.5-docs.md`. It matches the vendored minors: `Sim.lua` 7,
  `SimTimeline.lua` 3, `SimPanel.lua` 12, `SimPanelRender.lua` 5.
- **Clients:** `retail` (`roster_clients.py WhatGroup`). The matrix has one client column, and every
  Forever cell is out of scope.
- **Earlier answers:** no `docs/automated-tests/<run>/ANALYSIS.md` carries
  `## Preview and simulation data`. The last release, 1.6.0, is dated 2026-10-09, which is before the
  rule's commencement at v2.87.0. No earlier `docs/test-sim/` bundle exists, so nothing is carried
  forward as Deferred.
- **Focus area:** none. The whole addon is in scope.

## 1.1 What the addon draws

WhatGroup has two player-visible surfaces fed by one capture: the **group info popup** (a window,
`modules/Frame.lua` + `modules/FrameLayout.lua`) and the **chat summary**
(`core/WhatGroup.lua:854` `ShowNotification`). Around them are the Master-controls *Test mode*
checkbox, the launcher's tooltip and menu, the skin picker and `/wg diagnostics`.

### The popup (a window: title bar, body, footer)

- **Chrome:** the title bar with the brand title `WhatGroup — Group Info` (`modules/FrameSkin.lua:68`),
  its marks (lock, settings, close: `modules/FrameLayout.lua:60`), the drag on the title bar
  (`:126`), and the footer **Close** button (`:250`).
- **Rows** (`modules/FrameLayout.lua:179-185`, filled by `modules/Frame.lua:928` `PopulateFields`):
  - Group: the title.
  - Instance: `fullName`, or `Unknown` when it is empty.
  - Type: `shortName`, or the label derived from category and size (Mythic+, Dungeon, Raid,
    Raid (Current), Heroic Raid, PvP, Group: `core/Labels.lua:19`).
  - Leader.
  - Role: assigned, then applied, then offered, else the dim dash.
  - Playstyle: the server string, then the enum label, else the dim dash.
  - Teleport: the secure button, its cooldown swipe and the note beside it.
- **Teleport states** (`modules/Frame.lua:605-700`):
  - ready: armed, with a tooltip;
  - not learned: desaturated, with the note *Teleport spell not learned* and no tooltip;
  - on cooldown: a swipe, the note *On cooldown — <time>*, and the one-second ticker that re-arms
    the button at zero;
  - on cooldown with a secret reading in Retail combat: the note with no figure;
  - absent: the activity has no teleport, so the button is hidden.
- **No capture:** every row reads `No data`, or the dim dash (`:930-944`).
- **Rendering options** (schema `settings/Schema.lua`, master rows from `settings/Panel.lua:151`):
  - `frame.width` 320–700 and `frame.height` 200–520 (`modules/Frame.lua:74-75`);
  - `scale` 0.5–2 and `alpha` 0–1 (`:128-129`);
  - `locked` and the header lock mark;
  - `visibility`: always, inCombat, outOfCombat or never (`:211-223`);
  - `frame.autoShow`;
  - the skin: `skin.source`, `skin.skin`, `skin.font`, `skin.texture`, `skin.outline`,
    `skin.ignorePanel` and `skin.ignoreFonts`;
  - Reset position.
- **States per surface:**
  - Amount: no capture (`No data`) or one capture. The popup has no list, so "full" is every row
    filled. "Overflow" is a value wider than the body: the values have no width
    (`modules/FrameLayout.lua:166-169`).
  - Values: a long title, a long instance path, a nil leader, an empty `fullName`, an empty
    `shortName`, an unknown role, playstyle `None`.
  - Variety: the seven type labels, the three roles.
  - Time: teleport ready, on cooldown, mid-countdown and expiring live.
  - Mode:
    - locked and unlocked;
    - test mode on;
    - the one-shot preview (`/wg test notify`);
    - stood down;
    - every skin the picker offers.
  - Combat:
    - test mode ends at `PLAYER_REGEN_DISABLED` and is refused during combat;
    - Close and ESC during combat soft-hide the popup (alpha 0, with the hide owed);
    - a join during combat defers the first show to combat end;
    - a secret cooldown pair.

### The chat summary

- `You have joined a group!`, then `Group:` and the rows Instance, Type, Leader, Role, Playstyle and
  Teleport (`core/WhatGroup.lua:828-850`). Each is gated by its `notify.show*` flag. Role, Playstyle
  and Teleport drop out when they resolve empty. The green details link (`:887`) follows.
- Teleport tags: `(not learned)` and `(on cooldown)` (`:797-816`).
- `notify.enabled` off prints nothing. `notify.delay` delays the notice and the popup on a real join.
- A secret or unprintable value degrades to `<secret>` through the printer.

### Other surfaces

- The Master-controls *Test mode* checkbox (`settings/Panel.lua:173`, its note at `:198`).
- The launcher tooltip's `Test mode` line and the right-click *Test mode* entry
  (`core/LauncherSetup.lua:194-195`).
- The skin picker's eye and its preview, `mode = "test"` (`core/SkinSetup.lua:250-306`).
- `/wg diagnostics`: `testMode=` (`modules/Diagnostics.lua:74`) and the popup snapshot (`:199`).

### Event-driven features

These are what a scenario step could exercise and a static test mode cannot:

- An application is captured, and a join prints the summary and auto-opens the popup.
- A click on the details link opens the popup.
- A declined, canceled, timed-out or failed application drops its capture.
- Leaving the group clears the capture.
- The leader assigns a role.
- The visibility gate is re-asked on each combat edge.
- A teleport cooldown expires while the popup is open.
- A profile switch applies size, scale and opacity.
- The notify delay.

## 1.2 The inventory of test and sim data

Discovery ran both of the command's greps over the tracked files outside `libs/`, `tests/_kit/` and
`docs/`. The name grep listed `core/TestPreview.lua`, `tests/frame_fixture.lua`,
`tests/mock_menu.lua`, `tests/test_database.lua`, `tests/test_testmode.lua` and
`tests/wow_mock.lua`. The switch grep found test mode and the Sim sample read only. No
`LibKa0s-Sim-1.0` session, `NewSeam`, `RunVerb` or `TestStrip` call exists in addon code.

### A. Test mode

- **Switch and handler:** the one setter is `TEST_MODE_CHECKBOX` (`modules/Frame.lua:1069`), routed
  from `state.testMode` by `settings/Schema.lua:441`. It is reached by:
  - the Master-controls row (`settings/Panel.lua:173`);
  - `/wg test`, `/wg test on` and `/wg test off` (`settings/Slash.lua:366-382`, through `H.Set`);
  - the launcher entry (`core/LauncherSetup.lua:195` to `SlashToggleTestMode`,
    `settings/Slash.lua:545`);
  - the skin picker's eye (`core/SkinSetup.lua:264-278`).
- **Start:** `startTestMode` (`modules/Frame.lua:1031`) refuses during combat with one gray line.
- **End:** `endTestMode` (`:1050`). It runs:
  - at combat start (`core/WhatGroup.lua:1076-1077`, `EndTestModeForCombat`, `modules/Frame.lua:1084`);
  - from its own switch;
  - from Close, ESC and the launcher's Show window (`dismissPopup`);
  - from `/wg show`, the details link and `/wg test notify` (`ShowFrame`, `:1122`);
  - from *Reset all settings* (`settings/Panel.lua:185`, the `sessionOnly` sweep);
  - at the stand-down (`NS.FrameStandDown`).

  Re-locking does not end it.
- **Data set:** one, `WhatGroup:SampleInfo()` (`core/TestPreview.lua:37-71`), a fresh table on every
  call:
  - title `Test Group — Windrunner Spire +12`;
  - `mapID` 2805 (Windrunner Spire), so the teleport `1254400` Path of the Windrunners resolves
    through `defaults/TeleportSpells.lua:164`;
  - a synthetic `activityID` 990001;
  - `shortName` `Mythic+`;
  - the enum playstyle FunSerious, with `playstyleString` empty;
  - role `DAMAGER`;
  - the leader from `Sim.Sample("retail")`.

  It is deterministic, with no PRNG at all. Its store is the file-local `previewInfo`
  (`modules/Frame.lua:48`), which is session-only and never `pendingInfo` or SavedVariables. The
  read path is `shownInfo()` (`:49`), so the sample goes through `PopulateFields`, the live render
  path.
- **State words:** none. `/wg test` takes only `on`, `off` and `notify`. Any other word prints the
  usage (`settings/Slash.lua:378-381`).
- **What it fills:** the popup only. The chat summary is not printed by test mode; that is the
  one-shot preview's job (D).

### B. The unlock preview

Not applicable. Unlocking only allows the drag. The popup has an explicit test mode, so the
preview-mode exception for an unlocked view does not apply.

### C. The simulator

None. No setup file wraps `NS.Compat` and no session is built. The roster's sim column is `none`
(audit `docs/audits/2026-12-08/01_CURRENT_STATE.md:13`). `docs/adoption-declines.md:29` declines
the Sim panel members because "the addon runs a simulation" has not happened. preview-mode, *The
in-game simulator*, is a MAY.

### D. One-shot previews and showcases

- **`/wg test notify` and the panel's *Test notification* button:** `WhatGroup:RunTest()`
  (`core/TestPreview.lua:85-94`). It sends the same `SampleInfo()` through `ShowNotification`
  (honoring every live `notify.*` toggle) and through `ShowFrame(sample)` as a one-shot preview. The
  preview ends when the popup is put away (`modules/Frame.lua:981`). While the addon is stood down
  it runs the chat half only. It meets the visibility gate like a real show.
- **The skin picker:** while it is up over a hidden popup it enters test mode (A).
- No `debug hold` verb exists, and none is owed: there is no value to hold.

### E. Sample people

- The group leader is `Mockshield-Mockrealm`, the Retail tank row of `Sim.Sample("retail")`, found
  by role (`core/TestPreview.lua:25-32`). A load without the Sim major draws `Unknown`.
- The addon keeps no `Sample…` or `Mock…` person literal outside `tests/`, and it uses no real realm.
  `tests/test_testmode.lua:590` asserts the absence of such literals.
- `Test Group — Windrunner Spire +12` is a group title, not a person. It is data under rules 1 to 5.

### F. Suites

- `tests/test_testmode.lua` holds 31 cases. The ones that open the popup read the rendered Group value
  through `groupText(mock)`, so they go red if the sample stops reaching the popup. They cover:
  - the toggle, `on`/`off` and the usage;
  - the row placement and the tooltip;
  - session-only;
  - pendingInfo untouched;
  - the gate override;
  - every way it ends (combat, Close, ESC, `/wg show`, Reset all, notify);
  - the lock;
  - the one-shot preview's lifetime, during combat and under the gate;
  - the sample being a fresh table;
  - the shared tank;
  - `Unknown` without Sim;
  - no person literal outside `tests/`.
- **`tests/test_frame.lua`** has the per-state cases that test mode cannot show:
  - `:141` No data;
  - `:152` and `:197` the playstyle dash;
  - `:159` Unknown instance;
  - `:173` the derived type;
  - `:180` the server playstyle string;
  - `:581` no teleport;
  - `:909` the unknown role;
  - `:487`, `:515` and `:539` the secret cooldown, under `T.installSecretValue()`.
- **`tests/test_notify.lua`** covers the same states in chat:
  - `:345` Unknown;
  - `:361` the derived type;
  - `:369` playstyle skipped;
  - `:379` teleport skipped;
  - `:446` and `:465` the secret cooldown;
  - `:520` the secret-like title, which uses a plain `{}` stand-in;
  - `:536` the nil leader;
  - `:600` role omitted.
- **Other suites:**
  - `tests/test_labels.lua` covers every type label;
  - `tests/test_skin_picker.lua` covers the picker entering test mode;
  - `tests/test_launcher.lua` covers the Test mode entry and line;
  - `tests/test_diagnostics.lua` covers `testMode=`.

### G. Smoke rows

| ID | What | Client | Results |
|---|---|---|---|
| TEST-1 to TEST-12 | The checkbox, the sample, the verb, the gate override, Close/ESC, combat end, combat refusal, notify takeover, reset and reload, real join during test mode, the sample role | Retail | pass (owner-marked 2026-10-10; TEST-12 owner, 2026-10-02) |
| TEST-13 | The sample leader `Mockshield-Mockrealm` | Retail | **blank** (owed) |
| POPUP-1, POPUP-3, POPUP-9, POPUP-12, POPUP-13 | One-shot preview flow, test link, minimum height, `No data` and colors, title-bar marks | Retail | signed off except POPUP-12 and POPUP-13 |
| TELE-1 to TELE-4, TELE-6, TELE-9, TELE-10 | Teleport states through `/wg test notify` | Retail | TELE-1 to TELE-6 pass; TELE-9 and TELE-10 blank |
| SKIN-* (picker rows) | The picker entering test mode | Retail | per row |

No row checks a test-mode marker, because none is drawn.

### H. Docs

- `docs/slash-dispatch.md:89` and `:248`: the verb.
- `docs/scope.md:14`: the test affordance.
- `docs/ARCHITECTURE.md:81` and `:139`: the schema row and the verb.
- `README.md:56` and `:74`: usage and FAQ.
- `docs/smoke-tests.md` → *Test mode*.
- `docs/testing.md` lists the suites.

## 1.4 The client split

Retail only. The sample's ids, map 2805 and spell 1254400, are rows of the validated seed
(`docs/seed-research/2026-11-15-retail/`, build 12.1.5.70783), and the TOC `## Interface: 120105`
names that patch. The ids are current.

Whether Windrunner Spire is in the **current Mythic+ rotation**, for the `+12` in the title, cannot
be checked offline: the seed records teleports, not the rotation. That makes it a smoke check
(TS-4), not an assumed pass. The identity shape is Retail `Name-Realm`, which matches the client.

## 1.5 Secret values and combat

- **Values that arrive secret on Retail during combat:** the teleport's cooldown pair
  (`client-quirks-§2`; WG-01).
  - The pair is read by `NS.Compat.GetSpellCooldownRemaining`.
  - It is rendered by `applyTeleportNote`, the ticker and the chat Teleport tag.
  - It is driven with secrets in `tests/test_frame.lua:487/515/539`, `tests/test_notify.lua:446/465`
    and `tests/test_compat.lua:108/120`. That is `K` with secrets, which is correct for a
    combat-only state.
- **The LFG fields** (title, leader and the rest) are not listed as secret in `client-quirks-§2`.
  The printer still routes them through the secret-safe seam (WG-23). The only case for that path,
  `tests/test_notify.lua:520`, feeds a plain table rather than `Kit.secret`, so the
  `issecretvalue` branch of the seam is not exercised (TS-5).
- **The combat transitions:**
  - test mode ending at combat start: `tests/test_testmode.lua:342` and TEST-7;
  - test mode refused during combat: `:139`, `:326` and TEST-8;
  - the one-shot preview during combat and under the gate: `:432`, `:446` and `:466`;
  - Close and ESC during combat (the soft hide) and the deferred first show: `tests/test_frame*.lua`
    and the COMBAT rows.

  No simulator exists, so no simulated combat edge does either.
- **No restriction model** beyond the secure teleport button. Its combat deferral is covered by
  `K` and the COMBAT rows.

## 1.7 The baseline

Run once, output to the scratchpad:

| Check | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 79 files |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | 1166 passed, 0 failed, 1 skipped, 1167 total |
| `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | OK |
| Forever profile | not run: the addon is Retail-only |

The baseline is green.
