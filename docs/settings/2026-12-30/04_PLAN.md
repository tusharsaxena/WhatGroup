Status: closed
Lenses: coverage, layout, words

# 04 - Plan (2026-12-30)

## Rulings

The owner ruled all four on 2026-12-31, each "yes, as recommended". The answers are in
`docs/pre-release-checklist/attempt.json`, under the `settings` step.

| Decision | Ruling |
|---|---|
| D-1 | build the *Group* checkbox, with the tab's widget ceiling at 38 |
| D-2 | fixed, all fourteen rows |
| D-3 | fix the words |
| D-4 | report both on LibKa0s; the main session filed them |

## Final layout

Every answer follows the recommendation, so this is the proposal's target panel. No existing row changes tab or section.

| General > tab | Section | Rows, in order | Count |
|---|---|---|---|
| Notifications | (no heading) | Notification delay (seconds) | 1 |
| Notifications | Chat summary | Print to chat; Group, Instance; Type, Leader; Role, Playstyle; Teleport spell, Details link | 9 of 12 |
| Notifications | Popup window | Open on join; Width (px), Height (px); the Test notification button | 3 of 12 |

The other tabs, the landing page and *Profiles* stay as they are.

## Claude's calls

- The popup always showing every row is a settled scope decision, so it goes on the fixed list and is not its own question.
- The fourteen fixed values are one question, because a yes changes one document and no code.
- `/wg list` prints every setting, so D-1 adds one line to it. Its offline ceiling (`reportList` in `tests/perf.lua`) goes
  from 38 calls and lines to 39, which the proposal did not say. It is re-pinned under the owner's standing ruling of
  2026-12-28 on explained counts, and recorded with the tab's in `docs/ARCHITECTURE.md`'s deviations table.
- Test mode gained a raid sample (`/wg test raid`) after the draft was written, so the D-2 row on samples names it too.
- Library findings that another addon's review already asks about in this run are listed in `02_FINDINGS.md` and not asked
  again.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | build | `defaults/Profile.lua`, `settings/Schema.lua`, `core/WhatGroup.lua`, `tests/perf.lua` | `tests/test_notify.lua`, `tests/test_settings.lua`, `tests/test_panel_rows.lua` | PANEL-25, PANEL-2 amended | done | 6465b1f |
| D-2 | SC-2 | fixed | `docs/settings-panel.md` | none, documents only | none | done | c1c418f |
| D-3 | SR-1 to SR-3 | fix | `settings/Schema.lua`, `README.md`, the docs that name the old label | `tests/test_panel_rows.lua` | PANEL-21 amended | done | ef5fbef |
| D-4 | SR-4, SR-5 | report | none here | none | none | handed off to LibKa0s | |
