# Test and sim mode re-look, 2026-12-31, second run: coverage and the standards check

Every row reads as in `docs/test-sim/2026-12-31/02_COVERAGE.md`.

## Totals (Retail)

| | Rows | T or P | M only | K only | Not covered | n/a |
|---|---|---|---|---|---|---|
| Before and now | 68 | 52 | 6 | 5 | 0 | 5 |

**Event-driven features with no scenario step:** none new. No simulator ships.

## The standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode, every row of the first run's table | Same status: compliant, or n/a for the simulator. Neither the section nor the code it grades changed |
| options-ui-§36 and the save box rule in standalone-windows (both new in v2.154.0); anti-pattern #151 | n/a: no text row, and no text box in the popup, so no preview owes a save state |
| slash-commands, skinning, launcher, localization, savedvariables, events-frames-taint | Compliant, unchanged |
