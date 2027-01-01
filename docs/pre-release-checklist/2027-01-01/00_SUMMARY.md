# WhatGroup: release checklist, 2027-01-01

- Moment: check (before the bump)
- Standard: v2.154.0
- HEAD: 6551375 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 57 commits since, merges left out

Verdict: blocked by B4. Its battery half holds; its other half, the commit gate at HEAD, was not run, because this run was told to run no suite. No question is open.

Proposed version: 2.3.0 (minor), the owner confirms it

Next: releasing-§4 step 1, finish the check. Run `/dev-copilot:wow-release-checklist commit retail=120107` with the commit gate allowed. If the gate is green, nothing else found here blocks the bump

Blockers: 12 passed / 0 blocking / 2 owed / 3 n/a / 1 not evaluated (B4, which blocks). Warnings raised: 3 (W1, W2, W3).

This is the day's second run and replaces the first, which was blocked by B8, B13 and three questions. The owner has since passed the four smoke checks and answered the questions.
