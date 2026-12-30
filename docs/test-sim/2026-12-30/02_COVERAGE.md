# Test and sim mode re-look, 2026-12-30: coverage and the standards check

Rows are numbered as in `docs/test-sim/2026-12-16/02_COVERAGE.md`. A row not written here reads as it does there, with
that bundle's TS2-1 to TS2-3 landed. `T` test mode, `P` the one-shot preview, `K` a headless case only, `M` a smoke row.

## The rows that move, and the new one

| # | Row | Before | After this run | Smoke |
|---|---|---|---|---|
| 16a | Type worked out for a raid | K (`test_frame`, `test_labels`) | T, P (`raid`) | TEST-20 |
| 18 | Leader missing from the listing | K (`test_notify`) | T, P (`sparse`) | TEST-15 |
| 23 | Playstyle from the server's own text | K (`test_frame`) | T, P (`long`) | TEST-17 |
| 66 | *Tool window scale* | n/a: the library's windows, not the popup | n/a | FADE-9, FADE-11 |

Row 16a now draws `Raid (Current)`. `Raid`, `Heroic Raid`, `PvP` and `Group` stay `K`: they are the same row with
another word in it, and `test_labels` covers each.

## Totals (Retail)

| | Rows | T or P | M only | K only | Not covered | n/a |
|---|---|---|---|---|---|---|
| Before | 66 | 49 | 6 | 7 | 0 | 4 |
| After | 66 | 51 | 6 | 5 | 0 | 4 |

Row 16a is a part of row 16 and is not counted on its own, as in 2026-12-16. The five left as `K` belong there: a secret
cooldown (28) and a secret title (47) exist only in combat, *Open on join* off (37) and the join delay (46) only on a
real join, and the made-up activity id (65) has nothing to draw.

**Event-driven features with no scenario step:** none new. No simulator ships, and the 2026-12-16 reasons stand.

## The standards check (v2.153.1)

preview-mode changed twice since v2.142.0, both times in *Kept current at every release*: when the re-look runs, and
who asks. No rule on what a preview draws moved.

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*: session-only, ended by combat, refused in it, same render path | Compliant |
| preview-mode, the marker and *Where the strip sits*; anti-patterns #97, #118 | Compliant; the new `raid` preview wears both strips (`test_testmode`) |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | Compliant; the spy case now covers `raid` too |
| preview-mode, *Sample characters* rules 1 to 6; anti-pattern #128 | Compliant; `raid` reads its leader from the library, `sparse` names nobody |
| preview-mode, *The in-game simulator*; anti-patterns #112, #126 | n/a, none ships |
| preview-mode, *Kept current*: coverage, currency, fidelity | Coverage: the three `K` rows above. Currency: current. Fidelity: every sample field is one a live capture holds |
| standalone-windows, *A window that shows samples says so* (v2.152.0) | n/a: WhatGroup exports nothing |
| slash-commands, localization, savedvariables, events-frames-taint | Compliant; the new line goes through `L`, nothing is stored or sent |
