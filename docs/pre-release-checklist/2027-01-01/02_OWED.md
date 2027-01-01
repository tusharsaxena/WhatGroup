# WhatGroup: owed before the release, 2027-01-01

## A command

- B4, the one blocker left: the commit gate at HEAD, as CLAUDE.md writes it. `/dev-copilot:wow-release-checklist commit retail=120107` runs it and rewrites this record. This run was told to run no suite. The 2.3.0 battery still holds and does not need to run again.
- `/dev-copilot:wow-screenshot-showcase`, optional (W3).

## The owner, a decision

- The version: 2.3.0 is proposed (03_VERSION.md).
- W1, which does not block: 27 older smoke checks are still open in docs/smoke-tests.md, SKIN-32 (:1275, failed) among them. The list is in 01_CHECKLIST.md. Your word of 2027-01-01 is recorded on the four release checks only. If you meant these too, say so.
- W2: enhancement #2, "Validate the MapIDs and SpellIDs".
- W3: the settings page changed after the screenshots were taken. The popup in them did not.

## Left for after this release

The owner answered `leave` to these:

- `BAND:tests/test_testmode.lua`: split the 1169-line test file.
- `DOCS:core/DebugLogSetup.lua:core/WhatGroup.lua`: a stale line number in a comment.
- `DOCS:tests/test_database.lua:AceDB-3.0.lua`: stale line numbers in a comment.
- `WG-76`: the length of docs/ARCHITECTURE.md.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the record says ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump commit`. The apply needs the owner's CurseForge login.
