# WhatGroup: pre-release check, 2026-12-26

- Standard: v2.142.0 (fetched from the standard repo's master; sibling WowAddonStandards checkout clean, HEAD 10ff37b = origin/master)
- HEAD: 961c18a "Release 2.2.0" on master, 0 ahead / 0 behind origin/master (the re-version to 2.2.0, merged and pushed; it sits on 8234a8e, the earlier record of the 2.1.1 re-check)
- Last release: 2.1.0-release (2026-12-17), 40 commits since (no merges)
- Run as releasing-§4 step 7, the re-run after the bump and the CurseForge sync, with `interface=120107` (owner-confirmed Live Retail number, B5's evidence). This rewrites the 2.1.1 re-check's record (8234a8e) for the current HEAD.

Verdict: ready

Proposed version: 2.2.0, the owner's ruling for every addon (2026-12-26, "for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now"); written by 961c18a. releasing-§3's own proposal is 2.1.1 (patch: fixes, perf work and wording only; no commit adds a player surface); see 03_VERSION.md

Next: releasing-§4 step 7, push this record commit on the owner's ask; then step 8, tag `2.2.0-release` on the owner's ask

Blockers: 13 passed / 0 blocking / 0 owed / 3 n/a (B7, B10, B11) / 0 not evaluated. Warnings raised: 3 (W1, W2, W3).
