# WhatGroup: owed before the release, 2026-12-26

## The owner, a decision

- Version 2.1.1 (patch), see 03_VERSION.md (owner go-ahead for the check's proposals, 2026-12-26).
- W1: 20 older smoke checks not cleared, among them SKIN-32 failed (docs/smoke-tests.md:1240, re-opened as R3-L3).
- W2: 1 open enhancement, #2 "Validate the MapIDs and SpellIDs" (severity:medium).
- W3: screenshots (2026-12-13) older than the icon crop and title changes; fix `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B4 (battery, Step 2), B12 (Step 4), B15 (Step 1b): `/dev-copilot:bump-version 2.1.1`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` once the bump commit is on master and pushed (releasing-§4 step 6), then re-run `/dev-copilot:wow-pre-release-check commit`.
