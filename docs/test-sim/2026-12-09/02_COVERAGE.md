# Test and sim mode re-look — coverage and standards check (2026-12-09)

Standard v2.128.0, LibKa0s v1.129.0, Retail only. The rows come from `01_INVENTORY.md` §1.1.

## 1.3 The coverage matrix

**Sources:**
- **T** is test mode, the `SampleInfo()` data set (`core/TestPreview.lua:37`). Test mode has no
  state words.
- **P** is the one-shot preview (`/wg test notify` and the *Test notification* button), on the
  same sample.
- **U** (the unlock preview) and **S** (a scenario) never apply here. There is no unlock preview
  and no simulator, so both columns are left out.
- **T (player)** means the sample draws the state only when the playing character is in it, for
  example a teleport the character has learned or has on cooldown.

| # | Row | T | P | K | M | Status |
|---|---|---|---|---|---|---|
| **The popup: chrome and options** | | | | | | |
| 1 | Window, title bar, brand title | T | P | `test_testmode` | TEST-2 | covered |
| 2 | Title-bar marks: lock, settings, close | T | P | `test_frame_header` | POPUP-13 | covered |
| 3 | **Test-mode marker on the popup** (preview-mode) | — | — | — | — | **gap (TS-1)** |
| 4 | Locked or unlocked drag, and the lock mark's art | T | P | `test_testmode:297` | POPUP-5, POPUP-14 | covered |
| 5 | Width 320–700, height 200–520 | T | P | `test_frame` | POPUP-9 | covered |
| 6 | Master scale 0.5–2 | T | P | `test_frame` | — | covered |
| 7 | Master opacity 0–1 | T | P | `test_frame` | — | covered |
| 8 | Every skin the picker offers | T (picker, skinning-§10) | P | `test_skin_picker` | SKIN-* | covered |
| 9 | Saved position, Reset position | T | P | `test_frame` | POPUP-6 | covered |
| **The popup: rows** | | | | | | |
| 10 | Group, a typical title | T | P | `test_testmode` | TEST-2 | covered |
| 11 | Group, the longest title at the minimum width (overflow) | — | — | — | — | **gap (TS-3)** |
| 12 | Instance, a typical path | T | P | `test_frame` | POPUP-1 | covered |
| 13 | Instance, empty `fullName`, so `Unknown` | — | — | `test_frame:159` | — | K only (TS-2) |
| 14 | Instance, a long path at the minimum width (overflow) | — | — | — | — | **gap (TS-3)** |
| 15 | Type from `shortName` | T | P | `test_frame:166` | POPUP-1 | covered |
| 16 | Type derived (Dungeon, Raid, Raid (Current), Heroic Raid, PvP, Group) | — | — | `test_frame:173`, `test_labels` | — | K only (TS-2) |
| 17 | Leader, the sample person | T | P | `test_testmode:536` | TEST-13 (owed) | covered |
| 18 | Leader nil | — | — | `test_notify:536` | — | K only |
| 19 | Role from the application | T | P | `test_frame:892` | TEST-12 | covered |
| 20 | Role assigned by the leader | T (player) | P | `test_frame` | TEST-12 | covered |
| 21 | Role unknown, so the dim dash | — | — | `test_frame:909` | — | K only (TS-2) |
| 22 | Playstyle from the enum | T | P | `test_frame:187` | POPUP-1 | covered |
| 23 | Playstyle from the server string | — | — | `test_frame:180` | — | K only |
| 24 | Playstyle `None`, so the dim dash | — | — | `test_frame:197` | — | K only (TS-2) |
| 25 | Teleport ready: armed, with a tooltip | T (player) | P | `test_frame` | TELE-1 | covered |
| 26 | Teleport not learned | T (player) | P | `test_frame` | TELE-2 | covered |
| 27 | Teleport on cooldown, the ticker, live expiry | T (player) | P | `test_frame` | TELE-3, TELE-4, TELE-6 | covered |
| 28 | Teleport cooldown read as secret (Retail combat) | n/a: test mode ends during combat | n/a | `test_frame:487/515/539` (secrets) | — | K only, combat-only (correct) |
| 29 | Teleport absent: no teleport for the activity, button hidden | — | — | `test_frame:581` | — | K only (TS-2) |
| 30 | Teleport tooltip placement | T (player) | P | `test_frame_tooltip` | TELE-9, TELE-10 | covered |
| 31 | No capture, so every row reads `No data` | — | — | `test_frame:141` | POPUP-12 (`/wg show` with nothing captured) | M only (a real verb shows it) |
| **The popup: modes and combat** | | | | | | |
| 32 | Visibility gate, each of the four values | T overrides it | P meets it | `test_frame_visibility` | TEST-5, COMBAT-* | covered |
| 33 | Close or ESC during combat (soft hide, hide owed) | n/a: test mode ends during combat | — | `test_frame_secure` | COMBAT-* | M only, combat-only |
| 34 | A join during combat, first show deferred to combat end | n/a | — | `test_frame` | COMBAT-* | M only, combat-only |
| 35 | Test mode ends at combat start and is refused during combat | — | — | `test_testmode:139/326/342` | TEST-7, TEST-8 | M only, combat edge |
| 36 | Stood down: no popup, chat preview only | — | — | `test_disabled` | STATE-* | M only |
| 37 | `frame.autoShow` off: notice without a popup | — | — | `test_notify` | — | K only (real join only) |
| **The chat summary** | | | | | | |
| 38 | The full summary at the default toggles | — | P | `test_notify` | POPUP-1 | covered |
| 39 | Each `notify.show*` toggle off | — | P (reads the live toggles) | `test_notify` | — | covered |
| 40 | Role row omitted when no role is known | — | — | `test_notify:600` | — | K only (TS-2) |
| 41 | Teleport row tags `(not learned)` and `(on cooldown)` | — | P (player) | `test_notify` | TELE-3 | covered |
| 42 | Teleport row omitted when there is no teleport | — | — | `test_notify:379` | — | K only (TS-2) |
| 43 | Instance `Unknown`, derived Type, in chat | — | — | `test_notify:345/361` | — | K only (TS-2) |
| 44 | The details link opens the popup | — | P | `test_notify` | POPUP-3 | covered |
| 45 | `notify.enabled` off prints nothing | — | P | `test_notify` | — | covered |
| 46 | `notify.delay` | — | — | `test_notify:84` | — | K only (real join only) |
| 47 | A secret title degrades to `<secret>` | — | — | `test_notify:520` (plain-table stand-in) | — | K only (TS-5) |
| **Other surfaces** | | | | | | |
| 48 | The Master-controls *Test mode* checkbox, showing the live state | T | — | `test_testmode` | TEST-1 | covered |
| 49 | The launcher tooltip's `Test mode` line and menu entry | T | — | `test_launcher` | LAUNCH-* | covered |
| 50 | `/wg diagnostics` `testMode=` | T | — | `test_diagnostics:63` | — | covered |

### Totals (Retail; there is no Forever column)

| Rows | Covered by T or P | M only (a real verb or combat) | K only | Not covered (—) | n/a rows |
|---|---|---|---|---|---|
| 50 | 28 | 5 | 14 | 3 | 0 |

Two of the K-only rows are correct as they stand and need no fix:
- Row 28 is combat-only and is driven with the kit's secrets.
- Row 46 is a real-join timing that no static mode can show.

### Event-driven features with no scenario step

WhatGroup ships no simulator (preview-mode, *The in-game simulator*, is a MAY), so none of these has
a step. Each one, with why not or what stands in:

| Feature | Stands in today | Why no scenario |
|---|---|---|
| Join: summary plus auto-open popup | P, `/wg test notify`, plays the join's output once | A sim would need the seam over the LFG and roster reads, plus the step panel, for one event the one-shot already shows |
| Details link click | P prints a live link | Already player-visible |
| Declined, canceled, timed-out or failed application drops the capture | K `test_capture:407-478` | Nothing to see: the outcome is the absence of a popup |
| Leaving the group clears the capture | K, plus the hint line `/wg show` prints | Same: nothing is drawn |
| The leader assigns a role | T (player) in a group, TEST-12 | Needs a real group; covered in game |
| Visibility re-asked on a combat edge | K, COMBAT rows | Combat-only: a session refuses during combat |
| Teleport cooldown expiring while the popup is open | T (player), TELE-6 | Real spell state, covered in game |
| A profile switch applies size, scale and opacity | T: switch profiles with test mode on | Already player-visible |
| `notify.delay` | K | Real-join timing |

The recommendation is no simulator for this addon (see `03_FIX_LIST.md`, trade-offs).

## 1.6 The standards check (v2.128.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test mode: a mode of its own, session-only, ended by combat, refused during combat, not cleared by re-locking | `modules/Frame.lua:1031-1084`; the stored row is session-only (`test_testmode:213`) | **compliant** |
| preview-mode and options-ui-§15: the *Test mode* checkbox in Master controls, composed | `settings/Panel.lua:173`; `test_testmode:178` | **compliant** |
| preview-mode and launcher-§2: the launcher's *Test mode* entry drives the same handler, and is grayed while disabled | `core/LauncherSetup.lua:194-195` to `SlashToggleTestMode`, `settings/Slash.lua:545` | **compliant** |
| preview-mode and skinning-§10: the picker enters test mode and puts it back | `core/SkinSetup.lua:250-306` (`mode = "test"`, matching the roster) | **compliant** |
| preview-mode: the same render path as live data | `shownInfo()` to `PopulateFields`, `modules/Frame.lua:49`, `:928` | **compliant** |
| preview-mode: clears and returns to live data when turned off | `endTestMode` refills from `pendingInfo` (`:1050-1063`); `test_testmode:265` | **compliant** |
| **preview-mode, *A test mode MUST say so on the display*, and *Where the strip sits* (MUST, binding from the re-vendor of `LibKa0s v1.103.0`)** | The popup is a window: it has a title bar. While test mode is on it draws placeholder data and carries **no marker**. There is no `TestStrip` (no call outside `libs/`), and the title stays `WhatGroup — Group Info` (`modules/FrameSkin.lua:68-72`). The rule's own example is this popup: "a group popup whose placeholder content reads *Test Group — …* is a window, and carries the strip as well". The addon vendors v1.129.0, so the grace period has ended | **non-compliant, anti-pattern #97 (P1, TS-1)** |
| anti-pattern #118: a strip placed by hand | No strip at all, so nothing is misplaced. TS-1 must dock it with `dock = "title"`, never anchor it by hand | n/a until TS-1 |
| preview-mode, *One marker per mode on screen* | The title carries no mode word today. After TS-1 it must stay word-free while the strip shows, and carry the word only on a load with no Widgets library | n/a until TS-1 |
| preview-mode, *The in-game simulator* (MAY); anti-patterns #47, #112 and #126 | No simulator, no *Sim mode* row, no `sim` verb | **n/a** |
| preview-mode, *Sample characters*, rules 1 to 5 | `Mockshield-Mockrealm`: a fictional name, `Mockrealm`, the Retail `Name-Realm` shape, names never localized (`core/TestPreview.lua:25-32`) | **compliant** |
| preview-mode, *Sample characters*, rule 6; anti-pattern #128 (binding from `LibKa0s v1.113.0`) | Read from `Sim.Sample("retail")`. With the library absent the leader reads `Unknown`. No literal outside `tests/` (`test_testmode:590`) | **compliant** |
| preview-mode, *Kept current*, coverage | Matrix above: 3 rows not covered, 14 K-only | gaps TS-1 to TS-3 |
| preview-mode, *Kept current*, currency | Map 2805 and spell 1254400 are in the validated 12.1.5 seed. The season rotation for the `+12` title cannot be checked offline | smoke row owed (TS-4) |
| preview-mode, *Kept current*, fidelity | Every `SampleInfo` field is read: `title`, `fullName`, `shortName`, `leaderName`, `role` and `generalPlaystyle` by `PopulateFields` and the notify rows; `mapID` and `activityID` by `GetTeleportSpell`. The others (`numMembers`, `age`, `categoryID`, `maxNumPlayers`, the raid flags) feed `GetGroupTypeLabel` or diagnostics, or mirror the capture shape (`core/WhatGroup.lua:604-645`). No step and no removed option | **compliant** |
| preview-mode, *Kept current*, the release record | No release since the rule commenced. The next `/dev-copilot:bump-version` owes `## Preview and simulation data` | owed at the next release |
| slash-commands-§3 and §7: the `test` verb row, refused while disabled | `settings/Slash.lua:45`, `:366`; `test_disabled` | **compliant** |
| events-frames-taint-§11: nothing sent under test mode | Test mode and the one-shot print locally only. No chat send exists in the addon | **compliant** |
| localization: new labels through `L`, names never | The test-mode lines go through `L` (`modules/Frame.lua:1035`, `:1043`). The leader is data | **compliant**. TS-1 adds one `L` key for the strip's text |
| savedvariables: session-only stores | `previewInfo` is a file-local; `state.testMode` is never in `db.profile` (`test_testmode:213`) | **compliant** |
| testing-§5 and §12: a case inventory, cases that can fail | The render-reading cases fail if the sample stops reaching the popup | **compliant** |
| client-quirks-§2: secret values on a combat path | The cooldown pair is driven with `Kit.secret`. The title case uses a plain table (TS-5) | compliant, with P3 depth |
| documentation-§3: where this re-look is recorded | `docs/test-sim/` is not yet in `docs/ARCHITECTURE.md` → `## Documentation map` | owed in Phase 2b (TS-6) |

**Why the strip finding was not raised earlier.**
- `docs/revendor/2026-11-16-v1.105.0/02_CANDIDATES.md:20` recorded "#88 (no test strip)" as *Not
  applicable*.
- The 2026-12-08 audit graded preview-mode through its skinning and Master-controls checks and did
  not grade #97.
- Both bundles are frozen and stay unedited. The finding is new here.
