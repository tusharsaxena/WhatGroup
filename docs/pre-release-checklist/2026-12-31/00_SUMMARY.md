# WhatGroup: release checklist, 2026-12-31

- Moment: check (before the bump)
- Standard: v2.153.1 (WowAddonStandards checkout clean at 2a41941, the same commit as its remote master)
- HEAD: e8fc90c on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 18 commits since, merges left out

Verdict: blocked by B4, B8, B13, B15, B16, B18, and by 24 open questions that change files (two of them, DC-1 and DC-2, block the release themselves). They are named in 01_CHECKLIST.md and 02_OWED.md.

Proposed version: 2.3.0 (minor), the owner confirms it

Next: releasing-§4 step 2. The owner answers the questions and runs TEST-20 and FADE-11, then `/dev-copilot:wow-pre-release WhatGroup` runs again

Blockers: 7 passed / 6 blocking / 2 owed / 3 n/a / 0 not evaluated. Warnings raised: 5 (W1, W2, W3, W6, W7).
