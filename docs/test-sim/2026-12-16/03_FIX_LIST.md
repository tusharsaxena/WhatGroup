# Test and sim mode re-look: fix list (2026-12-16)

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. Nothing here is executed yet. Standard v2.134.0,
LibKa0s v1.135.0, Retail only. Files 01 to 03 freeze once Phase 2b starts; Phase 2b writes
`04_PLAN.md` with its ledger.

## Owner approval

The owner's request for this run, relayed by the run lead (Ka0sAddonsCommonTasks
`feat/2026-12-16-pre-release`, `84c330f PR-PLAN`):

> "update test/sim mode data (we'll be releasing changes soon) for all addons that support it"

Under the run's rule, the request approves every **P1** row and every **P2/P3** row that closes a gap
on a feature changed since `2.0.0-release` (test-mode data, a held state word, a scenario or step, a
characterization case, a smoke row, a doc line). Rows only about older, unchanged features are
**DEFERRED** for the owner to rule on.

| ID | Priority | Decision | Why |
|---|---|---|---|
| TS2-1 | P1 | **APPROVED** | P1: a MUST marker finding on a preview surface |
| TS2-2 | P3 | **APPROVED** | Pins the invented-id rule on the samples, including the `long` sample added since `2.0.0-release` |
| TS2-3 | P3 | **APPROVED** | The doc, inventory and badge lines for TS2-1 and TS2-2 |
| TS2-4 | P3 | DEFERRED | Leader nil (row 18): an old, unchanged path |
| TS2-5 | P3 | DEFERRED | Derived Type other than Dungeon (row 16a): old, unchanged |
| TS2-6 | P3 | DEFERRED | Playstyle from the server string (row 23): old, unchanged |

## The fix list

| ID | Priority | Closes | Kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients |
|---|---|---|---|---|---|---|---|
| TS2-1 | **P1** | Rows 51, 52; row 3's P cell | **standard** (preview-mode, *A preview that is not the test mode wears the test strip*; anti-pattern #97) | `modules/FrameLayout.lua` (a second, preview strip, built on the first one-shot preview; `placeBody` takes the offset of whichever strip shows), `modules/Frame.lua` (show it when `ShowFrame(preview)` puts a preview up, hide it in `endPreview` and on every hide), `modules/FrameSkin.lua` (the no-Widgets title word for the preview), `locales/enUS.lua` (the strip text and its end label), `tests/test_testmode.lua` | `testmode: the one-shot preview wears the amber strip naming the preview, and every end hides it`. It asserts that after `/wg test notify` (and `notify sparse`, `notify long`, and the *Test notification* button's `RunTest()`), the popup's preview strip is shown, `kind == "test"`, docked under the title bar, its text the localized `PREVIEW: …` line, the title free of a mode word, and the body moved down by its offset. After Close, ESC, `/wg show`, the details link, the stand-down, and a gate hide, it is hidden. `-- red under: the one-shot preview drawing the sample with no strip (today)`. Second case: `testmode: the preview strip's right-click ends the preview` (`onEnd` closes the popup through the Close button's path, `previewInfo` cleared). Third: `testmode: a one-shot preview on a load with no Widgets library marks the title` | **TEST-19**: `/wg test notify` → an amber strip reading the localized preview line spans the popup under its title bar, the rows sit below it, and the title has no mode word. Right-click it → **End preview** closes the popup. Repeat with the panel's *Test notification* button, `notify sparse` and `notify long`. Tick *Test mode* while the preview is up → the test strip replaces it, never both. **POPUP-1** and **TEST-9** gain the strip in their expected result, so their Results are cleared and owed again | Retail |
| TS2-2 | P3 | Row 65 | **suite-only** | `tests/test_testmode.lua` (or `tests/test_frame.lua`, beside the teleport cases) | `testmode: no sample hands its synthetic activityID to the client`. Spies on `C_LFGList.GetActivityInfoTable` and the spell reads `NS.Compat` wraps; runs test mode and `notify` on `default`, `sparse` and `long`, opens the teleport tooltip; asserts no call took 990001, and that the only spell id read is 1254400. `-- red under: a sample read routed through Compat.GetActivityInfoTable(info.activityID)`; falsify once by that mutation and revert | none | Retail |
| TS2-3 | P3 | Docs for TS2-1, TS2-2 | **doc** | `docs/frame.md` (`## One-shot preview` gains the strip; `## Test mode`'s marker bullet), `docs/slash-dispatch.md:248`, `README.md` usage line for `/wg test notify`, `docs/testing.md` suite rows, `docs/test-cases.md` and the README Tests badge (regenerated), the header comment of each touched file (`modules/FrameLayout.lua:100-110` drops "the strip marks the explicit test mode only") | `test_doc_structure` and `test_docmap` stay green | none | Retail |
| TS2-4 | P3 | Row 18 | data in the `sparse` sample | `core/TestPreview.lua` | `testmode: /wg test sparse shows Leader Unknown` | TEST-15 amended | Retail |
| TS2-5 | P3 | Row 16a | a held **state** word (`raid`) | `core/TestPreview.lua`, `settings/Slash.lua`, `locales/enUS.lua` | `testmode: /wg test raid holds a raid sample` | a new TEST row | Retail |
| TS2-6 | P3 | Row 23 | data in the `long` sample (`playstyleString`) | `core/TestPreview.lua` | `testmode: /wg test long reads the server playstyle string` | TEST-17 amended | Retail |

### Notes per row

- **TS2-1.**
  - **One strip or two (Claude's call: two).** The library's `TestStrip` fixes its right-click label
    (`opts.L.END_TEST`) and `onEnd` at birth (`libs/LibKa0s/Widgets.lua:550-586`). A second strip,
    `f.previewStrip`, built lazily on the first one-shot preview like the test strip (AT-SF-1, the
    perf case `combatGateFlipping`), keeps each its own text, end label (*End preview*) and end. Only
    one ever shows: a preview ends test mode (`ShowFrame` → `endTestMode`) and a test-mode start
    takes the popup from the preview. `placeBody` reads the offset of the strip that is shown. If
    the title dock refuses a second strip on one window in Phase 2b, the fallback is one strip whose
    `strip.text` (a documented return) is re-set per mode and whose `onEnd` dispatches, labeled
    with the generic *End test*; that is recorded in `04_PLAN.md`, never patched in `libs/`.
  - **Text (Claude's call).** `L["PREVIEW: sample group info from a test notification, not a real group."]`
    and `L["End preview"]`, appended to `locales/enUS.lua` after the test-mode lines. The rule asks
    for the flavor word first (`PREVIEW: …`).
  - **Combat.** A one-shot preview can come back in combat by the alpha-only re-show of a
    soft-hidden popup, and one asked for in combat replays at combat end. The strip is a plain child
    frame; `placeBody` re-anchors `content` (plain) and `Look.AnchorTeleport` already queues to
    combat end. The first case also pins that no protected write runs when the preview strip shows
    under a mocked lockdown.
  - **Supersedes Q4 of the 2026-12-09 approval** ("the strip marks test mode only"), which was right
    under v2.128.0. v2.129.0 binds the one-shot preview from the addon's first release after it; the
    2026-12-10 release missed it, so it is owed now.
  - **Test churn.** `test_testmode`'s strip cases read `f.testStrip` by name and stay as they are.
    `tests/perf.lua`'s `combatGateFlipping` must still build no strip in a session that never
    previews. POPUP-1 and TEST-9 lose their sign-off (their expected result changes).
- **TS2-2.** The rule's MUST is met today. The case is the conformance SHOULD, and the `long` sample
  (new since `2.0.0-release`) is the reason it is approved now rather than deferred.
- **TS2-4 to TS2-6.** Each is a K-only state of a feature unchanged since before `2.0.0-release`.
  Cheap, but the run rule leaves them to the owner.

## Trade-offs, and the call made

- **One data set or many states.** No new state word in the approved rows. The release's new
  data (`long`) already arrived as a held word; the deferred TS2-5 would be the next one.
- **Overflow without noise.** The `long` sample is tuned to cut off at width 320 and the default font
  and to read further at 700 (TEST-17). Unchanged.
- **Determinism.** All three samples are literal tables; the preview strip adds no data. Kept.
- **A scenario or a suite case.** Still no simulator. The release's event-shaped additions (the fade,
  the picker's re-offer) are visible through test mode and the reset itself; a scenario would add a
  seam, a step panel and a *Sim mode* row for nothing new on screen. Row 65 is a suite case because an
  id that must never reach the client has nothing to draw.
- **Per-client scenarios.** n/a: Retail only, no scenarios.
- **Test churn.** As in TS2-1's notes; TS2-2 only adds a case. The inventory and badge move by three
  or four cases.

## Side findings (reported, left alone)

- **SF2-1: TEST-13's Result is blank.** `docs/smoke-tests.md` TEST-13 (the sample leader,
  `Mockshield-Mockrealm`) has `Result:` with nothing after it, though the R9-SMOKE commit (`fa928c4`)
  marked the checks since `2.0.0-release` passed. TEST-18 (signed off 2026-12-16) checks the same
  leader string. The owner may mark it; this run never fills a Result.
- **SF2-2: FADE-3's vehicle.** FADE-3 drives the double toggle through the *Show window* binding,
  which opens the real capture or `No data`, not the sample; it is fine as written, noted only
  because row 55 is T only by way of a capture or test mode being up first.

## Upstream items

None. `TestStrip` with `dock = "title"`, its `onEnd` and `L.END_TEST` ship in v1.135.0, and
`strip.text` is a documented return. No LibKa0s issue and no standard gap.

## Deferred carry-overs

- From 2026-12-09: TS-3 (`long`) was deferred behind SF-1; both landed in `3d9cafc`. Nothing carried.
- From this bundle: TS2-4, TS2-5 and TS2-6, DEFERRED above for the owner, each an old K-only state.

## Open decisions, decided

The run has no one to ask, so each is decided here and recorded:

1. **TS2-1's shape:** a second, lazily built preview strip, with the one-strip fallback named above.
2. **TS2-1's wording:** `PREVIEW: sample group info from a test notification, not a real group.` and
   `End preview`.
3. **The new smoke row's id:** TEST-19 (next free in the TEST range); POPUP-1 and TEST-9 amended.
4. **TS2-2's home:** `tests/test_testmode.lua`, beside the state-word cases.
5. **TS2-4 to TS2-6:** deferred to the owner under the run rule.
