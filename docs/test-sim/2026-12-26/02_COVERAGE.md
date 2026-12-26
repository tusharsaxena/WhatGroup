# Test and sim mode re-look, 2026-12-26: coverage and the standards check

Rows are `01_INVENTORY.md`'s focus rows; rows 1 to 65 of `docs/test-sim/2026-12-16/02_COVERAGE.md` stand as marked
there (the data, the frame code they feed and the seed are unchanged). One client column (Retail). Marks: `T` test
mode, `P` a one-shot preview, `K:<file>` a headless case only, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot
apply.

## The matrix

| Row | Feature or state | Test mode | Preview (`notify`) | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| W1 | Teleport button art cropped 0.08 | T (the sample's teleport button) | P | K | M (IR-R rows, passed) | Same button, same library crop. |
| W2 | Open timer, `[TIMING]` lines | n/a | n/a | K:test_frame_timing | M (PL-R rows, passed) | Debug output, not a display; the test-mode and preview opens are bracketed too and draw the same. |
| W3 | Debug console title | n/a | n/a | K | M:WT (passed) | Not a preview surface. |
| W4 | Kept General tabs: *Test mode* row and *Test notification* button | T (the row toggles the one handler) | P (the button runs `RunTest()`) | K:test_panel, test_testmode | M | Every row on the kept tab has a refresher (the panel's KEPT TABS comment), so a test mode turned on by `/wg test` reads ticked on the click back. |

## Totals (Retail)

4 focus rows: **2** drawn by test mode or the preview (W1, W4), **0** `K` only, **0** not covered, **2** `n/a` (W2,
W3). With the 2026-12-16 matrix's 65 rows unchanged, the addon's coverage is that bundle's after its TS2-1 to TS2-3,
less the three rows it deferred (TS2-4 to TS2-6, carried below).

**Event-driven features with no step:** none new; no simulator ships.

## Fidelity, currency and coverage (preview-mode, *Kept current at every release*)

- **Coverage.** Nothing the release added or changed is a display element the sample would need to carry.
- **Currency.** The sample's content and `## Interface: 120107` are unchanged since the 2026-12-16 check; TEST-16 read
  the teleport in game.
- **Fidelity.** No data file changed; the frame code they feed changed only by the open timer's marks; the suites that
  drive every sample, state word and preview stay green.

## The standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode* (session-only, combat, options-ui-§15, launcher-§2, skinning-§10) | Compliant, unchanged. |
| preview-mode, the marker and *Where the strip sits* (anti-patterns #97, #118), *A preview that is not the test mode wears the test strip* | Compliant: the popup's test strip, the one-shot preview's amber PREVIEW strip (2026-12-16 TS2-1). |
| preview-mode, *A display fades in and out* (anti-pattern #134) | Compliant, unchanged. |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant, pinned by 2026-12-16 TS2-2's case. |
| preview-mode, *Sample characters* rules 1 to 6 (anti-pattern #128) | Compliant: the leader is `Sim.Sample("retail")`'s. |
| preview-mode, *The in-game simulator* | n/a (MAY, none shipped). |
| preview-mode, *Kept current at every release* | Nothing owed. |
| slash-commands, localization, savedvariables, testing | Compliant, unchanged. |
