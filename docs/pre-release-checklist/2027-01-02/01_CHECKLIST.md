# WhatGroup: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 68 commits since, merges included. HEAD e8a43858 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:56 v1.152.0 = newest remote tag v1.152.0; byte identity proved by the vendor suite in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `X-Standard`, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD e8a43858, in a clone of that commit: Total: 0 warnings / 0 errors in 86 files; Retail 1251 passed, 0 failed, 1 skipped, 1252 total (4 shards). The battery, docs/automated-tests/20270101-021458 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | WhatGroup.toc:1 `120107` with standard / camelot load types (Retail only, as the roster); 120107 is the Live Retail number this chain was started with (`retail=120107`); README badge Midnight 12.1.7, `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.154.0; no docs/forever-quirks.md, and none expected |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | pass | `smoke.blocking` is empty: all 7 checks new or changed since 2.2.0-release are cleared. PANEL-25 (docs/smoke-tests.md:250), TEST-20 (:641), DIAG-37 (:1011) and FADE-11 (:1474) read `pass (the owner's word, 2027-01-01)`, recorded in 6551375 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/WhatGroup --state open --label bug` with `severity:critical`, then `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: `NS.SCHEMA_VERSION` 2 at the tag and at HEAD (core/Database.lua:27), no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed since 2.2.0-release; the files are judged below. No capture exists, and the addon does not claim the performance-§12 exemption (docs/ARCHITECTURE.md:421) |
| releasing-§2.B12 | Version named everywhere | owed | after the bump: `/dev-copilot:bump-version 2.3.0` |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-021458/ANALYSIS.md has `## Preview and simulation data`, answer Current; docs/test-sim/2026-12-31-3/03_FIX_LIST.md has nothing to fix |
| releasing-§2.B16 | README passes the wow-readme check | pass | No finding. Its changed lines were read against the code. 137 lines, Usage 900 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31/02_DEVIATIONS.md (standard v2.154.0): no High or Medium row; read at e98e968 |
| releasing-§2.B18 | The log can explain a bug, and no line is unsafe | pass | `holds --step debug` prints `holds`; docs/debug-coverage/2026-12-31-2 has nothing to fix; read at e98e968 |
| releasing-§2.W1 | Older smoke debt | warn | 27 checks not new and not cleared: 26 blank, not run or only reported, and 1 failed (SKIN-32). The owner's word of 2027-01-01 is recorded on the four B8 checks only, and these still read as they did; listed below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements 1: #2 "Validate the MapIDs and SpellIDs" (severity:medium) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest commit under media/screenshots/ is ef6e1d5 (2026-12-27); e4703d6, 6465b1f and ef5fbef changed the settings page since. The popup in the pictures is unchanged. Showcase: captured at ccfb244 (2026-12-13), 27 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false |
| releasing-§2.W5 | Seed lists checked against the current build | pass | `python3 tools/seeds/teleports.py status --flavor retail` prints `CURRENT 12.1.7.71586 (2026-12-30-retail)` |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none open. WG-97, the newest audit's one MUST row, was closed by ef081aa: docs/ARCHITECTURE.md:359 names the three stores and :439 gives the right line count; read at e98e968 |
| releasing-§2.W7 | Noisy debug output, and small gaps | pass | no row open. Lines: 115 in a normal session, 0 over 100 unchanged passes, 50 in the report (docs/debug-coverage/2026-12-31-2/02_COVERAGE.md:52); read at e98e968 |

## What changed since the last record (2027-01-01, at 8562a124)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- e8a4385 Docs: last sync before 2.3.0 (README's list of the chat summary's lines)

## The last docs sync

- README.md left the group's title and the dungeon's teleport out of what the chat line shows (settings/Schema.lua:218, core/WhatGroup.lua:880).
- The two older comment citations stay ruled by the owner 2027-01-01: leave.

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 8562a124.

Every id in the fetched releasing-§2 is above.

## Questions

None open. Four are answered `leave`, which means not in this release, and hold nothing:

- `BAND:tests/test_testmode.lua` (2027-01-01), docs/automated-tests/RESULTS.md:153
- `DOCS:core/DebugLogSetup.lua:core/WhatGroup.lua` (2027-01-01), core/DebugLogSetup.lua:208
- `DOCS:tests/test_database.lua:AceDB-3.0.lua` (2027-01-01), tests/test_database.lua:36
- `WG-76` (2026-12-31), docs/ARCHITECTURE.md:1

## B8: the new smoke checks

- PANEL-25, docs/smoke-tests.md:250, cleared, new since the tag: the Group checkbox.
- TEST-20, docs/smoke-tests.md:641, cleared, new since the tag: the raid sample, and whether the Group Finder lists The Venomous Abyss this season.
- DIAG-37, docs/smoke-tests.md:1011, cleared, new since the tag: the lines and report rows of the debug review.
- FADE-11, docs/smoke-tests.md:1474, cleared, new since the tag: the Tool window scale tooltip names this addon's three windows.
- PANEL-4 (:149, its id line changed), FADE-9 (:1463) and FADE-10 (:1470): cleared.

## B11: changed files judged

- core/TestPreview.lua, defaults/TeleportSpells.lua, defaults/Profile.lua, locales/enUS.lua, settings/: samples, comments, settings rows and words.
- core/WhatGroup.lua, modules/Diagnostics.lua: the summary's Group line, debug lines, report rows and the profile-deleted handler. None runs per frame or per combat event.
- modules/Frame.lua, modules/FrameBinding.lua: debug lines on a popup show, a teleport state and a key press.
- libs/LibKa0s (v1.142.0 to v1.152.0): no `OnUpdate` or event registration was added. New script handlers are only in `ChartsHeatmap.lua` (hover tooltips) and `WidgetsSaveBox.lua` (button and edit box); `TooltipBlockRoles.lua` changes a tooltip fill. This addon asks for none of the three. The Tool window scale is applied when a window opens or the slider moves.

## B13: documentation findings

- core/DebugLogSetup.lua:208 cites core/WhatGroup.lua:191 for `NS.Print = p`, which is at line 193. Ruled by the owner 2027-01-01: leave.
- tests/test_database.lua:36 cites AceDB-3.0.lua:134-178, run from :425. The logout handler starts the strip at line 398. Ruled by the owner 2027-01-01: leave.

Both are comments. No path or line cited in the live docs is missing, the Documentation map matches the disk, all 18 `/wg` commands are documented, the case counts agree (README badge, docs/test-cases.md:1504 and the gate, 1251) and no dead export was found.

## B16: README check

| Rule | Result |
|---|---|
| Section order, H1, no logo | pass |
| Badge row: Midnight 12.1.7 = TOC 120107, Tests 1251 = docs/test-cases.md:1504, the three links | pass |
| Description and clients sentence | pass |
| Screenshots | pass |
| Usage: sub-sections, budgets, no lead, no table, skin sentence, configuration line (README.md:65) | pass |
| How it works, FAQ, Troubleshooting, Reporting a bug, Issues | pass |
| Version History: top row 2.2.0 = TOC | pass |
| Credits last, by icon set; no library inventory | pass |
| No numbered list, no angle-bracket placeholder | pass |
| Slash parity both ways (settings commands and `version` left to `/wg help`) | pass |
| Relative links and anchors resolve | pass |

| Part of Usage | Words |
|---|---|
| (lead) | 0 |
| Getting started | 183 |
| The join flow | 232 |
| Notifications and master controls | 119 |
| The minimap button and key binding | 112 |
| Skins and fading | 218 |
| (configuration line, README.md:65) | 27 |
| Total | 891 |

## W1: older open checks (27, docs/smoke-tests.md)

- SLASH-1, :80, blank
- SLASH-13, :110, blank
- PANEL-2, :125, blank
- PANEL-21, :206, blank
- PANEL-23, :233, blank
- POPUP-10, :480, run (owner, 2026-10-24): reported
- TEST-4, :558, blank
- TEST-15, :601, blank
- TEST-17, :616, blank
- TEST-18, :625, blank
- LFG-1, :708, blank
- SKIN-1, :1037, not run
- SKIN-6, :1089, not run (re-opened by R3-FRIZ)
- SKIN-19, :1176, blank
- SKIN-31, :1266, blank
- SKIN-32, :1275, Failed (owner, 2026-11-02): re-opened as R3-L3
- SKIN-34, :1297, not run
- SKIN-35, :1302, blank
- SKIN-36, :1311, blank
- SKIN-37, :1321, blank
- SKIN-38, :1327, blank
- SKIN-39, :1334, blank
- SKIN-40, :1345, blank
- SKIN-41, :1355, blank
- SKIN-42, :1360, blank
- SKIN-43, :1381, blank
- SKIN-44, :1387, blank

## Commits since 2.2.0-release

- 8562a12 Record release checklist 2027-01-01
- 6551375 Smoke tests: the open release checks passed, the owner's word 2027-01-01
- cd3e397 Pre-release: the owner's answers to the last list, 2027-01-01
- 1ff6cd5 Record release checklist 2027-01-01
- e98e968 Pre-release: one question from the 2.3.0 test run, on test_testmode.lua
- 27d6b3e Record automated tests 20270101-021458 for 2.3.0
- 69ae524 Docs: the release checks run in the pre-release run, before the bump
- f50e3c8 docs(test-sim): test and sim re-look, third run of 2026-12-31, nothing to fix
- ef081aa WG-97: name the three stores the prose gate skips, and correct a line count
- 1c4acdb Docs: the release gate is judged in the pre-release run, not by bump-version
- 3917f7b Pre-release: the owner's answers to the last list, 2026-12-31
- bcaacb3 Docs: newest audit pointer, and the two ruled comment fixes
- def6072 docs(test-sim): test and sim re-look, second run of 2026-12-31, nothing to fix
- a72bd77 docs(debug): debug coverage bundle, second run of 2026-12-31, nothing to fix
- 000b64c Settings review at LibKa0s v1.152.0 and standard v2.154.0: nothing new
- caaf738 Audit 2026-12-31 against standard v2.154.0
- ae08d73 Docs: quirks catalog at standard v2.154.0, and one question on the release gate wording
- 0d8139f Pre-release: the owner's answers to the second list, 2026-12-31
- 9705b81 SB-SET: Drop the settings save box wiring, with LibKa0s v1.152.0
- 31ea504 Split the profile handler, which the save box call took over CCN 15
- 03e29d7 README: name Tool window scale in Skins and fading
- 724ec86 Docs: sync with the pre-release fixes, and the four ruled comment fixes
- 245b454 docs(test-sim): test and sim re-look, 2026-12-31, nothing to fix
- da646e4 docs(debug): debug coverage bundle, 2026-12-31, nothing to fix
- d20d125 DC-1 to DC-9: carry out the debug coverage rulings of 2026-12-30
- 3669780 Seeds (retail): the owner rules 467546 stays out
- 0bffa5a Settings review 2026-12-31: nothing new; close 2026-12-30
- ef5fbef Settings D-3: the Notifications tab's words
- c1c418f Settings D-2: a Fixed by design table for what has no setting
- 6465b1f Settings D-1: a checkbox for the chat summary's Group line
- 94d678d DOCS:tests/perf.lua:tabMasterControls ceiling: re-pin to the kept tab
- e579a93 WG-77: name symbols, not line numbers, in the TOC's comments
- 789ca3c WG-96: name docs/pre-release-checklist/ in the Documentation map
- 075aaf1 WG-95: split the two test files carried past three releases
- 5657b15 WG-93: a feature verb under the perf hold prints the perf line
- cd0ae94 Re-vendor LibKa0s v1.151.0
- 5e51fe7 Pre-release: LibKa0s findings filed upstream
- 5b4a2a5 Pre-release: the owner's answers of 2026-12-31
- 7a7b710 Release checklist 2026-12-31: rename a heading the doc gate refuses
- 248cd13 Record release checklist 2026-12-31
- e8fc90c README check: one question for the owner
- e2e442a Docs: sync with the code before the release
- 2765128 Test mode: a raid sample, a missing leader and the server's playstyle text
- c211435 docs(debug): debug coverage bundle, 2026-12-30, nine findings awaiting rulings
- 02a84f8 TeleportSpells: Retail re-validation against 12.1.7.71586 (2026-12-30)
- 54d0b07 Settings review 2026-12-30: 4 decisions, awaiting rulings
- a84f4fd Audit 2026-12-30 against standard v2.153.1
- bfaa470 Re-vendor LibKa0s v1.150.0
- 485bf70 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call
- 7e66db4 R2-WG: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows
- 3dbf323 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch
- e4703d6 RV-WG: re-vendor LibKa0s v1.148.0 and add Tool window scale
- ebe50f6 Link the README's License, Standard and Tests badges (LibKa0s#174)
- f215e95 Re-vendor LibKa0s v1.145.0: no change in game
- 013454e Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game
- ef6e1d5 Showcase: publish to CurseForge
- e5773a7 Showcase: render the deck
- 76e8766 Re-vendor LibKa0s v1.143.0: no visible change
