# Test and sim mode re-look, 2026-12-31: coverage and the standards check

Rows 1 to 66 read as in `docs/test-sim/2026-12-30/02_COVERAGE.md`. `T` test mode, `P` the one-shot preview, `K` a
headless case only, `M` a smoke row.

## The new rows

| # | Row | Covered by | Smoke |
|---|---|---|---|
| 67 | The chat summary with its Group line off | P: *Test notification* and `/wg test notify` read the live checkboxes. Also `test_notify` | PANEL-25 |
| 68 | A test-mode verb refused by the `perf` hold | n/a for a player: the addon declines the library's Perf module, so nothing takes that hold. `test_disabled` takes it by hand | none possible |

## Totals (Retail)

| | Rows | T or P | M only | K only | Not covered | n/a |
|---|---|---|---|---|---|---|
| 2026-12-30, after its fixes | 66 | 51 | 6 | 5 | 0 | 4 |
| Now | 68 | 52 | 6 | 5 | 0 | 5 |

The five `K` rows belong there, for the reasons the 2026-12-30 bundle gives.

**Event-driven features with no scenario step:** none new. No simulator ships.

## The standards check (v2.153.1)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*: session-only, ended by combat, refused in it, same render path | Compliant, unchanged |
| preview-mode, the marker and *Where the strip sits*; anti-patterns #97, #118 | Compliant, unchanged |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant, pinned for all four samples |
| preview-mode, *Sample characters* rules 1 to 6; anti-pattern #128 | Compliant; the library's Sim data did not change |
| preview-mode, *The in-game simulator*; anti-patterns #112, #126 | n/a, none ships |
| preview-mode, *Kept current*: coverage, currency, fidelity | Coverage: row 67 is drawn by the preview. Currency: current. Fidelity: no sample field and no field's reader changed |
| slash-commands-§7, *Which refusal, by hold* | Compliant from `5657b15`; the `test` verb follows it |
