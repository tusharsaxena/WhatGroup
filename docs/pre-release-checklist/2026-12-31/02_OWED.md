# WhatGroup: owed before the release, 2026-12-31

## The owner, in game

These two block (B8), because they are new since 2.2.0-release:

- TEST-20, docs/smoke-tests.md:630, blank: `/wg test raid`, and that the Group Finder lists The Venomous Abyss this season.
- FADE-11, docs/smoke-tests.md:1451, blank: hover Tool window scale, then open the debug console, its Copy window and `/wg skin`.

These four do not block (W1), but the sample data they cover changed on 2026-12-30, so they are worth running in the same session:

- TEST-4, docs/smoke-tests.md:547: `/wg test` and its usage lines, which now name `raid`.
- TEST-15, :590: `/wg test sparse`, with Leader reading Unknown.
- TEST-17, :605: `/wg test long`, with Playstyle reading Beat the timer.
- TEST-18, :614: no sample shows your character's name.

## The owner, a decision

- The version: 2.3.0 is proposed (03_VERSION.md).
- The warnings to read: W1 (20 older checks besides the four above, SKIN-32 failed among them), W2 (#2), W3 (the screenshots), W6 (four Low deviations), W7 (seven debug rows).
- The 26 open questions, the two that block the release first:

- `DEBUG:unsafe:core/WhatGroup.lua:dropApplication` **(blocks the release)**
  - Evidence: core/WhatGroup.lua:1195
  - Stop four debug lines building their text while logging is off (DC-1)?
  - Recommended: Yes. The cost is far too small to notice, but the rule has no exception, so it blocks the release.
- `DEBUG:missing:core/WhatGroup.lua:OnInitialize:OnProfileDeleted` **(blocks the release)**
  - Evidence: core/WhatGroup.lua:370
  - Write a debug line when a profile is deleted (DC-2)?
  - Recommended: Yes. Deleting stored data is one of the things the standard says a log must show.
- `WG-93`
  - Evidence: settings/Slash.lua:273
  - Should `/wg show`, `test`, `lock`, `unlock` and `skin` print the performance-capture line instead of "WhatGroup is disabled" when only a capture holds the addon down, with the missing test added (WG-94)? (05_EXECUTION_PLAN.md row 1, slash-commands-§7, Low, a MUST)
  - Recommended: Yes. Two lines and one test case, and the disabled behavior does not change.
- `WG-95`
  - Evidence: docs/automated-tests/RESULTS.md:152
  - Should `tests/test_libka0s.lua` (1144 lines) and `tests/test_panel.lua` (1140) be split, now that both have been carried as Accepted for three or more releases? (05_EXECUTION_PLAN.md row 2, performance-§10 and automated-tests-§4, Low, a MUST)
  - Recommended: Yes, split them. The other way to meet the rule is a register row with an owner, but both files grow with most library updates.
- `WG-96`
  - Evidence: docs/ARCHITECTURE.md:359
  - Should the Documentation map in `docs/ARCHITECTURE.md` name the `docs/pre-release-checklist/` folder? (05_EXECUTION_PLAN.md row 3, documentation-§3, Low, a MUST)
  - Recommended: Yes. One phrase.
- `WG-77`
  - Evidence: WhatGroup.toc:78
  - Should the comments in `WhatGroup.toc` name symbols instead of line numbers, since four of the nine numbers are wrong? (05_EXECUTION_PLAN.md row 4, toc-file-§5, Info)
  - Recommended: Yes. Comments only.
- `WG-76`
  - Evidence: docs/ARCHITECTURE.md:1
  - Should `docs/ARCHITECTURE.md` be cut further, now that it is 437 lines against a guideline of about 400? (05_EXECUTION_PLAN.md row 5, documentation-§3, Low, a SHOULD)
  - Recommended: Leave it. Look again at 500 lines.
- `SETTINGS:gap:core/WhatGroup.lua:group-line`
  - Evidence: core/WhatGroup.lua:888
  - Add a Group checkbox to the chat summary, so its title line can be turned off like the other lines (D-1)?
  - Recommended: Yes. It is one checkbox, and it is the only line without one.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`
  - Evidence: docs/settings/2026-12-30/03_PROPOSAL.md (Fixed by design, draft)
  - Record the 14 things that stay fixed, such as the popup always showing every row and staying up until you close it, in a Fixed by design table (D-2)?
  - Recommended: Yes, all 14. Name any row you would rather have as a setting.
- `SETTINGS:words:General/Notifications`
  - Evidence: settings/Schema.lua:167
  - Rename Delay after joining (seconds) to Notification delay (seconds), and state the default in all twelve tooltips on General > Notifications (D-3)?
  - Recommended: Yes. Wording only.
- `SETTINGS:words:LibKa0s/Window tab`
  - Evidence: libs/LibKa0s/OptionsWindowTab.lua:192
  - Report on LibKa0s two gaps in the shared Window tab's tooltips (D-4)?
  - Recommended: Yes, report it. It does not hold up this release.
- `SEED:retail:candidate:467546`
  - Evidence: tools/seeds/retail_rulings.json:6
  - Should the teleport list keep leaving out spell 467546, Path of the Waterworks, whose own data names two different places?
  - Recommended: Yes, keep it out. Nothing confirms that a player can own it, and Cinderbrew Meadery already has its teleport.
- `DEBUG:missing:core/WhatGroup.lua:CaptureGroupInfo`
  - Evidence: core/WhatGroup.lua:678
  - Say in the log when the client has no data for the activity you applied to (DC-3)?
  - Recommended: Yes.
- `DEBUG:missing:modules/Frame.lua:logTeleportState`
  - Evidence: modules/Frame.lua:758
  - Say in the log when a teleport has no spell name, which leaves the button doing nothing (DC-4)?
  - Recommended: Yes.
- `DEBUG:missing:core/WhatGroup.lua:LFG_LIST_APPLICATION_STATUS_UPDATED:role`
  - Evidence: core/WhatGroup.lua:1249
  - Name the captured role in the line for an accepted invite (DC-5)?
  - Recommended: Yes.
- `DEBUG:missing:diagnostics:pending`
  - Evidence: modules/Diagnostics.lua:150
  - Add the role, type and playstyle of the captured group to the diagnostics report (DC-6)?
  - Recommended: Yes.
- `DEBUG:missing:modules/FrameBinding.lua:OnClick`
  - Evidence: modules/FrameBinding.lua:40
  - Write a debug line when the popup key is pressed while the addon is off (DC-7)?
  - Recommended: Yes. Every other refusal of the popup has its line.
- `DEBUG:noise:modules/Frame.lua:preparePopup`
  - Evidence: modules/Frame.lua:1061
  - Stop the log saying "popup shown" for a popup that General visibility kept off screen (DC-8)?
  - Recommended: Yes. It is one line fewer, and the log stops contradicting itself.
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`
  - Evidence: core/SkinSetup.lua:340
  - Leave the skin picker and the one-time skin notice waiting their turn out of the log, on purpose (DC-9)?
  - Recommended: Yes. Logging is off at login, when this runs, so a line could rarely land, and the report shows whether the picker was closed.
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
  - Evidence: libs/LibKa0s/DebugLogTiming.lua:121
  - Report on LibKa0s that the open timer builds its log text while logging is off (L-1)?
  - Recommended: Yes, one low-severity issue for all addons; others raised the same one today. Nothing changes in this addon.
- `DOCS:tests/test_surface_parity.lua:core/DebugLogSetup.lua`
  - Evidence: tests/test_surface_parity.lua:92
  - May the comment that says the DebugLog instance is built at core/DebugLogSetup.lua:162 name the symbol instead, since line 162 is now inside the library-absent stub?
  - Recommended: Yes: name the lib:New call and drop the line number, so it cannot go stale again (comment only).
- `DOCS:tests/test_surface_parity.lua:settings/OptionsSetup.lua`
  - Evidence: tests/test_surface_parity.lua:133
  - May the comment that says the Options instance is built at settings/OptionsSetup.lua:233 name the symbol instead, since the lib:New call is now at line 252?
  - Recommended: Yes: name the lib:New call and drop the line number (comment only).
- `DOCS:tests/test_libka0s.lua:libs/LibKa0s/OptionsCompose.lua`
  - Evidence: tests/test_libka0s.lua:986
  - May the comment that cites libs/LibKa0s/OptionsCompose.lua:105 and :628 for the Master controls name drop its line numbers, since the vendored file now has them at 117 and 688?
  - Recommended: Yes: name the MASTER_GROUP local and O.MASTER_GROUP without line numbers, because every re-vendor moves them (comment only).
- `DOCS:tests/perf.lua:seven calls per edge`
  - Evidence: tests/perf.lua:243
  - May the comments in tests/perf.lua that give the flipping combat gate as seven calls per edge be corrected to the 7.5 it has measured since the window fade arrived?
  - Recommended: Yes: correct the comment and the message text, and leave the assertion (at most 8) as it is.
- `DOCS:tests/perf.lua:tabMasterControls ceiling`
  - Evidence: tests/perf.lua:375
  - May the tabMasterControls ceiling in tests/perf.lua be re-pinned, since the library now keeps that tab and the click back costs 37176 bytes and no widgets against a ceiling of 708600 bytes and 20 widgets?
  - Recommended: Yes: re-pin it to the measured figure plus 2% and 0 widgets, so a rebuilt tab trips it again.
- `README:Tool window scale`
  - Evidence: README.md:63
  - Should the README's Usage say that the Window tab also has Tool window scale, which sizes the debug console, its copy window and the skin picker?
  - Recommended: Yes. One sentence, about 25 words, and Usage stays far under its limits.

## A command

- `/dev-copilot:sync-docs`: the four lines missing from docs/debug.md's trace table (docs/debug.md:170-190, B13).
- `/dev-copilot:wow-pre-release WhatGroup`, once the questions are answered. It carries out the accepted ones: `/dev-copilot:wow-debug-coverage fix` for DC-1 and DC-2 (B18) and any W7 row you accept, `/dev-copilot:sync-docs` for the `DOCS:` items (B13), `/dev-copilot:wow-readme apply` for README.md:63 (B16), and `/dev-copilot:wow-apply-fixes` for the WG rows. It then records the battery for the release (B4, B15) and runs this checklist again.
- `/dev-copilot:wow-screenshot-showcase`, if you want the screenshots refreshed (W3).

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this checklist reads ready. `/dev-copilot:wow-release` runs it.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
