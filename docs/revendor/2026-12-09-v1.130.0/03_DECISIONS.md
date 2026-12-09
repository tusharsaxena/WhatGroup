# 03 Decisions

Non-interactive run (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, P4 follow-up). No owner is present; the run lead's ruling decides: adopt every candidate `GAPS.md` names for WhatGroup in a consumer list, plus any whose value clearly beats its cost, and decline the rest with a reason. The run makes no GitHub writes, so a decline is **not** a GitHub issue: each is recorded here and as a row in `docs/adoption-declines.md`, the addon's one home for declines. None is worth a side-findings row: each is a surface with no site here, and its *Revisit when* says what would change that.

One finding outside the candidates is worth tracking and went to the run's side findings as RV130-SF-1: Reset all settings re-offers the first-run skin picker, whose preview the session sweep then ends at once (pre-existing; found writing B2's case).

Order per Step 6: fixes a live defect, closes a recorded gap, new capability; ties by smallest blast radius.

| # | Surface | Decision | Source | Commit |
|---|---|---|---|---|
| B1 | `O.RefuseInCombat` on the reset popup's presses and `OnAccept` | **adopt** (a live defect: a reset accepted mid-pull; options-ui-§2 MUST from this re-vendor) | GAPS.md G-37 consumers (every addon with a settings-page StaticPopup) | `97693c9` |
| B3 | `notify.delay` leads *Notifications* unheaded (U-05b(c)) | **adopt** (closes this addon's own recorded gap) | GAPS.md G-08 consumers | `015ecbc` |
| B2 | Retire the host's `defaults.testMode`; reset-while-off case | **adopt** (closes G-11's consumer check; a comment that went false) | GAPS.md G-11 consumers | `43a502e` |
| B4 | Name `docs/settings-rework/` as a frozen store | **adopt** (closes G-23's consumer item) | GAPS.md G-23 consumers | `527fe32` |
| B5 | Drop the runner's hand-threaded secret keys | **adopt** (G-22's optional cleanup; three lines the kit now supplies) | GAPS.md G-22 consumers | `7c7d9da` |
| B6 | `Kit.installSecretType` | decline: no guard-then-`type()` site | lead | n/a |
| B7 | `O.PageHeader{ layout }` | decline: no band builder | lead | n/a |
| B8 | `O.Section{ parent }` | decline: no bespoke editor | lead | n/a |
| B9 | Compose `needs` | decline: no composed group under a switch | lead | n/a |
| B10 | Sim `panel.close = "session"` | decline: no simulator | lead | n/a |
| C1 | Callout (tag line) | settled decline: not consumed | lead | n/a |
| C2 | WaypointArrow (`sampleStrip`) | settled decline: not consumed | lead | n/a |
