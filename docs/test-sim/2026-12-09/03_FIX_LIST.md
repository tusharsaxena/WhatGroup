# Test and sim mode re-look — fix list (2026-12-09)

Phase 2a: the proposal. Nothing here has been executed. Files 01 to 03 freeze once the list is
approved, and Phase 2b writes `04_PLAN.md` with its ledger. Standard v2.128.0, LibKa0s v1.129.0,
Retail only.

## The fix list

| ID | Priority | Closes (matrix) | Kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **P1** | Row 3 | standard (preview-mode, anti-pattern #97) | `modules/FrameLayout.lua` (build and dock the strip), `modules/Frame.lua` (show it in `startTestMode`, hide it in `endTestMode`), `locales/enUS.lua` (the strip's text), `tests/test_testmode.lua` | `testmode: test mode shows the amber strip under the title bar, and every end hides it`. It asserts that while test mode is on a `TestStrip` child of `WhatGroupFrame` is shown and docked with `dock = "title"`, the body moves down by `TEST_STRIP.HEIGHT`, and the title carries no mode word. After `/wg test off`, Close, ESC and combat start, the strip is hidden. `-- red under: the popup drawing the sample with no strip (today)`. A second case, `testmode: a load with no Widgets library marks test mode in the title`, asserts the title word on the degraded load | TEST-14: tick *Test mode* and an amber strip reading the localized test text spans the popup directly under the title bar. The rows sit below it, nothing is covered, and the teleport button stays beside its label. Untick it, and the strip is gone and the rows move back up. Repeat with the popup at height 200 | Retail |
| TS-2 | **P2** | Rows 13, 16 (one label), 21, 24, 29; with the notify form also 40, 42, 43 | a held **state** word | `core/TestPreview.lua` (a second builder beside `SampleInfo`), `settings/Slash.lua` (`runTest` takes the word), `modules/Frame.lua` (`startTestMode` takes which sample), `locales/enUS.lua` (the usage line), `tests/test_testmode.lua` | `testmode: /wg test sparse holds the sparse sample`. It asserts that the popup's Teleport button is hidden with no note, Role and Playstyle read the dim dash, Instance reads `Unknown`, Type reads the derived label, and pendingInfo is untouched. `-- red under: the word falling through to the usage lines (today)`. With the notify form, `testmode: /wg test notify sparse prints the sparse summary` asserts there is no Role or Teleport row and that `Instance: Unknown` prints | TEST-15: `/wg test sparse` shows the popup with an empty Teleport row (no icon), the Role and Playstyle dashes, and `Unknown` instance. `/wg test` ends it. In a group where the leader assigned you a role, Role shows that role instead | Retail |
| TS-3 | P2 | Rows 11, 14 | a held **state** word | as TS-2, plus the sample's long strings | `testmode: /wg test long holds the long sample`, asserting the rendered Group and Instance values are the long strings. `-- red under: no such word` | TEST-16: at `/wg set frame.width 320`, `/wg test long` shows the longest title and instance path. The expected result depends on SF-1's ruling | Retail |
| TS-4 | P3 | Currency (02, standards check) | **smoke** | `docs/smoke-tests.md` | none (an in-game read) | TEST-17: with test mode on, the Instance row reads *Dungeons > Mythic+ > Windrunner Spire* and the Teleport icon is *Path of the Windrunners*, never *Unknown spell* or a blank icon. Check that Windrunner Spire is in this season's Mythic+ rotation (the `+12` in the title). If it is not, the sample moves to a rotation dungeon in the seed | Retail |
| TS-5 | P3 | Row 47 | **suite-only** | `tests/test_notify.lua` | `notify: a Kit.secret title prints <secret> and raises nothing`, run under `T.installSecretValue()` with `T.secret("...")` as the title. `-- red under: the printer's issecretvalue branch removed (the plain-table case still passes)` | none | Retail |
| TS-6 | P3 | Docs for TS-1 and TS-2 | **doc** | `docs/ARCHITECTURE.md` (`docs/test-sim/` once in `## Documentation map`, as a frozen store), `docs/slash-dispatch.md:89` and `:248` (the state word), `docs/scope.md:14`, `README.md:56`, `docs/testing.md`, `docs/test-cases.md` and the README badge (regenerated when the count moves), each touched file's header | `test_doc_structure` stays green | none | Retail |

### Notes per row

- **TS-1:**
  - The strip comes from `LibKa0s-Widgets-1.0` `TestStrip` with
    `DockTestStrip(strip, { dock = "title", titleBar = …, window = f, onOffset = … })`. That surface
    is present at v1.129.0, so no upstream work is needed.
  - Combat:
    - The body moving down shifts the Teleport label, so `FrameSkin.AnchorTeleport` must re-run on
      the strip's offset callback.
    - At combat start test mode ends while the lockdown begins. The strip's hide moves the label
      back, and that anchor write queues to combat end (`teleportAnchor` is already a key of the
      combat-end queue).
    - The case must pin that no protected write happens during combat.
  - Size: the strip takes `TEST_STRIP.HEIGHT` from a body that is about 172px at the minimum height
    of 200, so the TEST-14 check at height 200 matters (POPUP-9 checks the Role row there).
  - Placement: `modules/Frame.lua` is at 1299 lines, and the `layout-§1` register row re-checks the
    file at 1450. The strip's build therefore goes in `modules/FrameLayout.lua` (280 lines), and only
    the show and hide calls go in `modules/Frame.lua`.
  - Scope: the strip marks the explicit test mode only, as the rule says. The one-shot preview
    carries none.
- **TS-2:**
  - The state is a sample variant fed through the same `previewInfo` and `PopulateFields` path. It
    is deterministic and session-only.
  - It is a held word, so `/wg test` (bare) still toggles the default sample.
  - The checkbox and the launcher read only "test mode on". The word changes which sample is held,
    not the switch.
  - A `sparse` sample gets `mapID = nil`. No other key may resolve a teleport, so the sample's
    synthetic `activityID` 990001 stays.
- **TS-3:** blocked on SF-1 (below).
  - The values have no width, so a long string runs past the popup's right edge.
  - A sample tuned to overflow at the default font and width 320 would put that render bug in front
    of the player.
  - The recommendation is to defer TS-3 until SF-1 has a ruling, carried with that reason.

## Trade-offs, and the call made

- **One data set or many states.** Test mode keeps the default sample as its resting view. Missing
  values (TS-2) and long values (TS-3) are held state words, never crowded into the default, which
  stays the realistic one players drag into place.
- **Overflow without noise.** TS-3's sample would be tuned to overflow at width 320 and the default
  font, and stay legible at 700. It is deferred behind SF-1 because today it would only exhibit a
  bug.
- **Determinism.** The default sample has no randomness, and TS-2 and TS-3 add none. Kept.
- **A scenario or a suite case.** No simulator.
  - Its one player-visible event, the join, is already shown by `/wg test notify`.
  - Every other event-driven feature either draws nothing (a dropped capture), needs real state (a
    leader's role, a spell cooldown), or happens during combat, where a session refuses.
  - A simulator would cost a Compat seam over the LFG reads, a step panel, the *Sim mode* row and
    smoke rows, all for no new pixel.
  - The edge states go to cases (already there) and to TS-2's state word.
- **Per-client scenarios.** Not applicable: Retail only, no scenarios.
- **Test churn.** These cases move:
  - TS-1 changes nothing that exists. `test_frame_header` and the layout cases read positions below
    the title bar only while the strip is hidden.
  - TS-2 adds a word, so `testmode: /wg test with an unknown word prints usage` must take a word
    other than `sparse`, and the usage case (`test_testmode:155`, three lines) gains a line.
  - The COMMANDS-row description case (`:164`) changes if the description names the word.

## Side findings (reported, left alone)

- **SF-1, PLAUSIBLE: the popup's values have no width.**
  - Where: `modules/FrameLayout.lua:166-169` gives each value FontString a single `TOPLEFT` anchor
    and no width or right anchor.
  - Effect: a value wider than the body runs past the popup's right edge instead of truncating or
    wrapping.
  - At width 320 the body leaves about 214px for a value, and the sample's own
    `Dungeons > Mythic+ > Windrunner Spire` comes close to that.
  - Next step: confirm in game at width 320. This is a render defect for `/dev-copilot:review`, not
    this command.
- **SF-2: two frozen bundles marked the strip *Not applicable*.**
  - `docs/revendor/2026-11-16-v1.105.0/02_CANDIDATES.md:20` reads "#88 (no test strip)". The
    2026-12-08 audit did not grade anti-pattern #97 either.
  - Both are frozen. This bundle records the correction (TS-1).
- **SF-3: a decline reason goes stale with TS-1.**
  - `docs/adoption-declines.md:24` declines WidgetsDragPlace `place.width` because there is "no
    drag handle and no docked strip".
  - After TS-1 there is a docked strip, though a title-docked one and still no placed handle. The
    decline stands, and its reason wants one clause in the TS-1 change.

## Upstream items

None. `TestStrip` and `DockTestStrip` with `dock = "title"` ship in v1.129.0, and
`Sim.Sample("retail")` is already the leader's source. No LibKa0s issue and no standard gap.

## Deferred carry-overs

None from earlier: this is the first `docs/test-sim/` bundle, and no release answer exists. The next
release (the first after v2.87.0) owes `## Preview and simulation data` in its `ANALYSIS.md`. This
bundle and its Phase 2b commits are the evidence for a *Refreshed* answer there.

## Open decisions, each with a recommendation

1. **Take TS-2, and spell its word.**
   - Recommendation: take it now, spelled **`sparse`**.
   - Also take the notify form, `/wg test notify sparse`, so the chat half shows the dropped rows
     through the same sample.
2. **TS-3.** Recommendation: **defer** until SF-1 is ruled on, then take it with the word
   **`long`**.
3. **TS-4 and TS-5.** Recommendation: take both now. They are small, and TS-4 is the only currency
   check this run can make.
4. **TS-1 scope.** Recommendation: the strip marks **test mode only**. The one-shot preview's
   sample title already names the test, and the rule binds the explicit test mode alone.

Everything else is Claude's call, recorded above: the strip's file, the degraded title word, no
simulator, and no smoke sign-off filled.
