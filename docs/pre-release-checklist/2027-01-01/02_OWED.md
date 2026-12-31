# WhatGroup: owed before the release, 2027-01-01

## The owner, in game

These four block (B8), because they are new since 2.2.0-release:

- PANEL-25, docs/smoke-tests.md:250, blank: the Group checkbox on the Notifications tab.
- TEST-20, docs/smoke-tests.md:641, blank: `/wg test raid`, and that the Group Finder lists The Venomous Abyss this season.
- DIAG-37, docs/smoke-tests.md:1011, blank: the new debug lines and report rows.
- FADE-11, docs/smoke-tests.md:1474, blank: hover Tool window scale, then open the debug console, its Copy window and `/wg skin`.

These seven do not block (W1), but they lost their pass marks on 2026-12-30 or 2026-12-31 because what they cover changed, so they are worth running in the same session: PANEL-2 (:125), PANEL-21 (:206), TEST-4 (:558), TEST-15 (:601), TEST-17 (:616), TEST-18 (:625) and LFG-1 (:708).

## The owner, a decision

- The version: 2.3.0 is proposed (03_VERSION.md).
- The warnings to read: W1 (20 older checks besides the seven above, SKIN-32 failed among them), W2 (#2), W3 (the screenshots).
- The 3 open questions. None blocks the release by itself, but each changes files, so each needs an answer:

- `BAND:tests/test_testmode.lua`
  - Evidence: docs/automated-tests/RESULTS.md:153
  - Should `tests/test_testmode.lua` (1169 lines) be split by verb, now that 2.3.0 is the third release running to carry it as Accepted? (automated-tests-§4 and performance-§10)
  - Recommended: Split it, but after 2.3.0 ships: answer `leave` for this release. The split changes test files only, yet doing it now would outdate the green 2.3.0 battery and need a new one.
- `DOCS:core/DebugLogSetup.lua:core/WhatGroup.lua`
  - Evidence: core/DebugLogSetup.lua:208
  - May the comment that says NS.Print is reclaimed at core/WhatGroup.lua:191 name the assignment instead, since `NS.Print = p` is now at line 193?
  - Recommended: Correct it, but after 2.3.0 ships: answer `leave` for this release. It is a comment only, yet changing a file under core/ now would outdate the green 2.3.0 battery and need a new one. If you accept the test_testmode.lua split now, accept this too, because the battery is then run again anyway.
- `DOCS:tests/test_database.lua:AceDB-3.0.lua`
  - Evidence: tests/test_database.lua:36
  - May the comment that says AceDB's logout strip is removeDefaults at AceDB-3.0.lua:134-178, run from :425, name the functions instead, since the logout handler now starts it at line 398?
  - Recommended: Correct it, but after 2.3.0 ships: answer `leave` for this release. It is a comment only, yet changing a file under tests/ now would outdate the green 2.3.0 battery and need a new one. If you accept the test_testmode.lua split now, accept this too, because the battery is then run again anyway.

## A command

- `/dev-copilot:wow-pre-release WhatGroup`, after the answers: it carries out what was accepted and evaluates this list again. An accepted change to code or tests needs a new release battery, which it runs.
- `/dev-copilot:wow-screenshot-showcase`, optional (W3).

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once the record says ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`. It needs the owner's CurseForge login.
