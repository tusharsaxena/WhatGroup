# Test and sim mode re-look: coverage and standards check (2026-12-16)

Standard v2.134.0, LibKa0s v1.135.0, Retail only. Rows from `01_INVENTORY.md` §1.1.

## 1.3 The coverage matrix

**Sources.** **T** is test mode on its three held samples (default, `sparse`, `long`). **P** is the
one-shot preview (`/wg test notify [sparse|long]` and the *Test notification* button). **K** names a
headless case, **M** a smoke row. **U** and **S** never apply (no unlock preview, no simulator), so
their columns are left out. **T (player)** draws the state only when the playing character is in it.

### Rows 1 to 50, carried from 2026-12-09

Only rows whose status moved since the 2026-12-09 bundle's after-totals, or whose sign-off is owed,
are written out. Every other row reads as that bundle's `02_COVERAGE.md` with its 2026-12-09
Phase 2b marks (`04_PLAN.md`, *Matrix totals*), re-checked against the code today.

| # | Row | T | P | K | M | Status |
|---|---|---|---|---|---|---|
| 3 | Test-mode marker on the popup | T (amber strip) | **—** (see row 51) | `test_testmode` strip cases | TEST-14 | covered for T |
| 11 | Group, the longest title at width 320 | T (`long`) | P (`notify long`) | `test_frame` (the one-line cut, `3d9cafc`), `test_testmode` | TEST-17 | **covered (new since 2.0.0)** |
| 14 | Instance, the longest path at width 320 | T (`long`) | P (`notify long`) | as row 11 | TEST-17 | **covered (new since 2.0.0)** |
| 17 | Leader, the sample person | T | P | `test_testmode`, `test_real_name` | TEST-13 (**Result blank**) | covered, sign-off owed |
| 18 | Leader nil | — | — | `test_notify` | — | K only (old) |
| 16 | Type derived: Dungeon | T (`sparse`) | P | `test_frame` | TEST-15 | covered |
| 16a | Type derived: Raid, Raid (Current), Heroic Raid, PvP, Group | — | — | `test_frame`, `test_labels` | — | K only (old; counted inside row 16 in 2026-12-09) |
| 23 | Playstyle from the server string | — | — | `test_frame` | — | K only (old) |
| 28 | Teleport cooldown read as secret | n/a (combat) | n/a | `test_frame` (`Kit.secret`) | — | K only, combat-only (correct) |
| 37 | `frame.autoShow` off | — | — | `test_notify` | — | K only (real join only) |
| 46 | `notify.delay` | — | — | `test_notify` | — | K only (real join only) |
| 47 | A secret title degrades to `<secret>` | — | — | `test_notify` (`Kit.secret`, TS-5) | — | K only, combat path (correct) |

### Rows 51 to 65, the release's additions and the new rules

| # | Row | T | P | K | M | Status |
|---|---|---|---|---|---|---|
| 51 | **The one-shot preview's marker** on the popup | n/a (test mode has its own) | **—** | **—** | POPUP-1, TEST-9 name no marker | **gap (TS2-1)** |
| 52 | The one-shot preview's marker with no Widgets library (title word) | n/a | **—** | **—** | — | **gap (TS2-1)** |
| 53 | The popup fades in on a show | T | P | `test_frame_fade` | FADE-2 | covered |
| 54 | The popup closes at once | T | P | `test_frame_fade` | FADE-2 | covered |
| 55 | A double toggle mid-fade | T (player: a capture or test mode, then the binding) | — | `test_frame_fade` | FADE-3 | covered |
| 56 | Fade-in 0 s; the fade off | T | P | `test_frame_fade` | FADE-4, FADE-5 | covered |
| 57 | The fade ends at the master opacity | T | P | `test_frame_fade` | FADE-6 | covered |
| 58 | A close in combat mid-fade-in stays invisible | n/a (combat ends test mode; FADE-7 uses that edge) | — | `test_frame_fade` | FADE-7 | M only, combat edge |
| 59 | The General > Window tab | n/a (a panel, not a display) | n/a | `test_settings`, `test_panel` | FADE-1 | n/a |
| 60 | The library's windows fade out | n/a (library-owned) | n/a | — | FADE-8 | n/a |
| 61 | `notify long` prints the whole title and path | — | P | `test_testmode` | TEST-17 | covered |
| 62 | No route names the player | T | P | `test_real_name` | TEST-18 | covered |
| 63 | *Reset all settings* re-offers the picker after the sweep | T (the picker's preview) | — | `test_skin_picker` | TEST-10, SKIN-45 | covered |
| 64 | The debug console folds (library mark) | n/a (library window, library marker) | n/a | the vendored kit | DIAG-34 | n/a |
| 65 | No synthetic id reaches a client read | — | — | **—** | — | **gap (TS2-2, suite-only by nature)** |

### Totals (Retail)

| | Rows | Covered by T or P | M only | K only | Not covered (—) | n/a |
|---|---|---|---|---|---|---|
| 2026-12-09, after its Phase 2b | 50 | 37 | 5 | 6 | 2 | 0 |
| Today, rows 1 to 50 | 50 | 39 | 5 | 6 | 0 | 0 |
| Today, rows 51 to 65 | 15 | 8 | 1 | 0 | 3 | 3 |
| **Today, all** | **65** | **47** | **6** | **6** | **3** | **3** |
| After the approved rows (TS2-1, TS2-2) | 65 | 49 | 6 | 7 | 0 | 3 |

Rows 11 and 14 closed with `3d9cafc` (TS-3, the deferred row of 2026-12-09). Row 16a splits out the
derived types other than Dungeon, which 2026-12-09 counted under row 16; it stays K only and is not
in the totals as a separate row. Row 65 moves to K, which is its right home: an id that must never
reach the client has nothing to draw.

### Event-driven features with no scenario step

No simulator, as 2026-12-09 recommended and its approval confirmed. The release's two event-shaped
additions both have a player-visible vehicle:

| Feature | Stands in | Why no scenario |
|---|---|---|
| The fade on every show and hide | T and P (FADE-2 to FADE-7 run on `/wg test`) | Every show already plays it; a step would add nothing a toggle does not |
| The picker re-offered after *Reset all settings* | The reset itself (TEST-10, SKIN-45) | A player-triggered act, not a game event |

The 2026-12-09 table (the join, the details link, a dropped application, leaving, a leader-assigned
role, a combat edge, a cooldown expiring, a profile switch, `notify.delay`) stands unchanged.

## 1.6 The standards check (v2.134.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, test mode: a mode of its own, session-only, ended by combat, refused in it, not cleared by re-locking | `modules/Frame.lua:1081`, `:1102`; `test_testmode` | compliant |
| preview-mode, *Placement outranks a visibility rule out of combat* (v2.129.0) | test mode overrides `visibility = never` and `autoShow` off; TEST-5 | compliant |
| preview-mode, *A display fades in and out*; standalone-windows *Fading in and out*; anti-pattern #134 (binding at the re-vendor of `LibKa0s v1.134.0`) | `fadeShow` / `fadeHide` (`beef094`), the test strip a region of the window and not faded separately | compliant |
| options-ui-§24, the Window tab | `settings/Panel.lua` `O.FadeRows{ base = "window" }`; FADE-1 | compliant |
| preview-mode, *A test mode MUST say so on the display*; *Where the strip sits* (window: under the title bar); anti-patterns #97, #118 | `f.testStrip`, `dock = "title"`; TEST-14 | compliant for test mode |
| **preview-mode, *A preview that is not the test mode wears the test strip* (v2.129.0, binds from the addon's first release after v2.129.0); anti-pattern #97 (from v2.129.0 a one-shot preview included)** | The one-shot preview draws the sample on the popup, a window, with no strip. `modules/FrameLayout.lua:107-108` limits the strip to the explicit test mode, which was Q4 of the 2026-12-09 approval under v2.128.0. v2.129.0 reverses that: the sample title (*Test Group — …*) "does not stand in for the strip" in a window | **finding, P1 (TS2-1)** |
| preview-mode, *One marker per mode on screen* | Title word only on a no-Widgets load; none while the strip shows | compliant for test mode; TS2-1 must keep it for the preview |
| preview-mode, *A minimized window keeps a marker* (the fold's own from `LibKa0s v1.134.0`) | The popup has no `W.Fold` (ruling D7; `fa2c083`) | n/a |
| preview-mode, *MUST NOT hand an invented game-content id to the client* (v2.129.0) | `activityID` 990001 keys only `TeleportSpells` (`core/WhatGroup.lua:772-780`); `GetActivityInfoTable` is called only in the capture path (`:678`); `/wg diagnostics` reads `pendingInfo`, never `previewInfo` | compliant |
| the same rule's *Conformance (testing)*: a suite SHOULD assert it | No case | **P3 (TS2-2)** |
| preview-mode and options-ui-§15, the Master-controls row; launcher-§2, the menu entry; skinning-§10, the picker | unchanged since 2026-12-09; the picker's preview now survives *Reset all settings* (`3d9cafc`) | compliant |
| preview-mode, same render path; clears on its switch | `shownInfo()` → `PopulateFields`; `endTestMode`, `endPreview` | compliant |
| preview-mode, *Sample characters* rules 1 to 6; anti-pattern #128 | `Sim.Sample("retail")` tank, `Mockshield-Mockrealm`; `test_real_name` | compliant |
| preview-mode, *The in-game simulator* (MAY); anti-patterns #112, #126 | no simulator | n/a |
| preview-mode, *Kept current*, coverage | Matrix above: 3 gaps, all approved | TS2-1, TS2-2 |
| preview-mode, *Kept current*, currency | map 2805 and spell 1254400, seed and `## Interface` unchanged since `2.0.0-release`; TEST-16 signed off 2026-12-10 | current |
| preview-mode, *Kept current*, fidelity | Every sample field is still read (2026-12-09's list); the `long` sample adds only `title` and `fullName`, both rendered; no step, no removed option | current |
| preview-mode, *Kept current*, the release record (automated-tests-§5) | the next `/dev-copilot:bump-version` writes `## Preview and simulation data`; this bundle and its Phase 2 commits are the evidence for *Refreshed* | owed at the release |
| slash-commands: the `test` verb, its words and the stood-down refusal | `settings/Slash.lua` `TEST_MODE_VERBS`, `testUsage`; `test_disabled` | compliant |
| events-frames-taint-§11: nothing sent | prints only, no chat send | compliant |
| localization: labels through `L`, names never | state-word lines and the strip text through `L`; the leader is data | compliant; TS2-1 adds `L` keys |
| savedvariables: session-only stores | `previewInfo`, `testSample` file locals; `state.testMode` `sessionOnly` | compliant |
| testing-§5, §12: inventory and badge; no test that cannot fail | the cases read rendered state | compliant; TS2-1 and TS2-2 move the count |
| client-quirks-§2, events-frames-taint-§8: secrets on combat paths | cooldown pair and chat title through `Kit.secret` | compliant |
| documentation-§3: `docs/test-sim/` in the Documentation map | `docs/ARCHITECTURE.md:358` | compliant |
