# WhatGroup: release checklist, 2027-01-01

- Moment: check (before the bump)
- Standard: v2.154.0
- HEAD: e98e968 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 54 commits since, merges left out

Verdict: blocked by B8, B13, and by 3 open questions that change files: `BAND:tests/test_testmode.lua`, `DOCS:core/DebugLogSetup.lua:core/WhatGroup.lua`, `DOCS:tests/test_database.lua:AceDB-3.0.lua`.

Proposed version: 2.3.0 (minor), the owner confirms it

Next: releasing-§4 step 2. The owner runs PANEL-25, TEST-20, DIAG-37 and FADE-11 in game and answers the 3 questions, then `/dev-copilot:wow-pre-release WhatGroup` runs again

Blockers: 11 passed / 2 blocking / 2 owed / 3 n/a / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
