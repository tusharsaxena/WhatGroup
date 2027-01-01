# WhatGroup: checklist, 2026-12-31 (check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 18 commits since. HEAD e8fc90c on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty with the record left out; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. The branch is feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:56 v1.150.0 = newest remote tag v1.150.0; byte identity proved by the vendor suite in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC `X-Standard`, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | Commit gate at HEAD green: `ka0s-bounded lua tests/run.lua` 1230 passed, 0 failed, 1 skipped, the same with `--jobs auto`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 82 files; seed tests 26 OK. Battery: `prerelease.py holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0". The tests step held it back until DC-1 and DC-2 (B18) are answered; its unrecorded trial of all four suites was green |
| releasing-§2.B5 | Interface numbers current | pass | WhatGroup.toc:1 `120107` with standard / camelot load types (Retail only, as the roster); 120107 is the Live Retail number this chain was started with (`retail=120107`); README badge Midnight 12.1.7, `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.153.1; no docs/forever-quirks.md, and none expected |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | block | 4 checks new since 2.2.0-release: FADE-9 and FADE-10 cleared; TEST-20 (docs/smoke-tests.md:630) and FADE-11 (:1451) blank |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/WhatGroup --state open --label bug` with `severity:critical`, then `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: `NS.SCHEMA_VERSION` 2 at the tag and at HEAD (core/Database.lua:27), no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed since 2.2.0-release; the files are judged below. No capture exists, and the addon does not claim the performance-§12 exemption (docs/ARCHITECTURE.md:420) |
| releasing-§2.B12 | Version named everywhere | owed | after the bump: `/dev-copilot:bump-version 2.3.0` |
| releasing-§2.B13 | No doc drift outside the README | block | seven findings below: five unanswered `DOCS:` questions, the lines missing from docs/debug.md's trace table, and the comment and map citations of WG-77 and WG-96 |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim data re-looked at | block | no release bundle for 2.3.0, so no `ANALYSIS.md` records the re-look yet (it waits with B4). The re-look itself is done: docs/test-sim/2026-12-30/03_FIX_LIST.md has no P1 row and nothing left for later |
| releasing-§2.B16 | README passes the wow-readme check | block | one finding, unanswered: README.md:63 does not mention Tool window scale (`README:Tool window scale`). Every other rule passes; README.md is 137 lines, Usage 865 words; tables below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-30/02_DEVIATIONS.md (standard v2.153.1): no High or Medium row; its open MUST rows are Low (W6) |
| releasing-§2.B18 | The log can explain a bug, and no line is unsafe | block | docs/debug-coverage/2026-12-30/ still covers the tree (`holds --step debug` prints `holds`). Two blocking rows open: DC-1 (core/WhatGroup.lua:1195, :736, :305; modules/Frame.lua:1165) and DC-2 (core/WhatGroup.lua:370). Read at HEAD: the four lines still call `NS.SafeToString` or `tostring` in their arguments, and no profile-deleted handler is registered |
| releasing-§2.W1 | Older smoke debt | warn | 24 checks not new and not cleared, 23 blank and 1 failed (SKIN-32); listed below. Four of them (TEST-4, TEST-15, TEST-17, TEST-18) lost their pass marks on 2026-12-30 because the sample data changed |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements 1: #2 "Validate the MapIDs and SpellIDs" (severity:medium) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest commit under media/screenshots/ is 2026-12-27; e4703d6 (2026-12-28) added a slider to the Window tab. The popup in the pictures is unchanged. Showcase: captured at ccfb244 (2026-12-13), 18 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false |
| releasing-§2.W5 | Seed lists checked against the current build | pass | `python3 tools/seeds/teleports.py status --flavor retail` prints `CURRENT 12.1.7.71586 (2026-12-30-retail)` |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 4: WG-93 and its dependent WG-94 (the refusal line under the perf hold, and its missing test), WG-95 (two test files over 1000 lines), WG-96 (the Documentation map leaves out docs/pre-release-checklist/) |
| releasing-§2.W7 | Noisy debug output, and small gaps | warn | 7 rows open: 6 missing (DC-3 to DC-7, DC-9) and 1 noise (DC-8); listed below. Lines: 103 in a normal session, 0 over 100 unchanged passes, 48 in the report |

Every id in the fetched releasing-§2 is above. The command's own descriptions match the fetched text.

## Open questions that hold the verdict (24)

- `WG-93` (code), settings/Slash.lua:273
- `WG-95` (code), docs/automated-tests/RESULTS.md:152
- `WG-96` (code), docs/ARCHITECTURE.md:359
- `WG-77` (code), WhatGroup.toc:78
- `WG-76` (code), docs/ARCHITECTURE.md:1
- `SETTINGS:gap:core/WhatGroup.lua:group-line` (settings), core/WhatGroup.lua:888
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (settings), docs/settings/2026-12-30/03_PROPOSAL.md (Fixed by design, draft)
- `SETTINGS:words:General/Notifications` (settings), settings/Schema.lua:167
- `SEED:retail:candidate:467546` (seed), tools/seeds/retail_rulings.json:6
- `DEBUG:unsafe:core/WhatGroup.lua:dropApplication` (debug, blocks the release), core/WhatGroup.lua:1195
- `DEBUG:missing:core/WhatGroup.lua:OnInitialize:OnProfileDeleted` (debug, blocks the release), core/WhatGroup.lua:370
- `DEBUG:missing:core/WhatGroup.lua:CaptureGroupInfo` (debug), core/WhatGroup.lua:678
- `DEBUG:missing:modules/Frame.lua:logTeleportState` (debug), modules/Frame.lua:758
- `DEBUG:missing:core/WhatGroup.lua:LFG_LIST_APPLICATION_STATUS_UPDATED:role` (debug), core/WhatGroup.lua:1249
- `DEBUG:missing:diagnostics:pending` (debug), modules/Diagnostics.lua:150
- `DEBUG:missing:modules/FrameBinding.lua:OnClick` (debug), modules/FrameBinding.lua:40
- `DEBUG:noise:modules/Frame.lua:preparePopup` (debug), modules/Frame.lua:1061
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (debug), core/SkinSetup.lua:340
- `DOCS:tests/test_surface_parity.lua:core/DebugLogSetup.lua` (docs), tests/test_surface_parity.lua:92
- `DOCS:tests/test_surface_parity.lua:settings/OptionsSetup.lua` (docs), tests/test_surface_parity.lua:133
- `DOCS:tests/test_libka0s.lua:libs/LibKa0s/OptionsCompose.lua` (docs), tests/test_libka0s.lua:986
- `DOCS:tests/perf.lua:seven calls per edge` (docs), tests/perf.lua:243
- `DOCS:tests/perf.lua:tabMasterControls ceiling` (code), tests/perf.lua:375
- `README:Tool window scale` (readme), README.md:63

Two more are open and hold nothing, because they only ask to report something on LibKa0s: `SETTINGS:words:LibKa0s/Window tab` and `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`.

## B8: the new smoke checks

- TEST-20, docs/smoke-tests.md:630, blank, new since the tag: the raid sample, and whether the Group Finder lists The Venomous Abyss this season.
- FADE-11, docs/smoke-tests.md:1451, blank, new since the tag: the Tool window scale tooltip names this addon's three windows.
- FADE-9 (:1440) and FADE-10 (:1447): cleared, 2026-12-29.

## B11: changed files judged

- core/TestPreview.lua, settings/Slash.lua, locales/enUS.lua: test-mode samples and the words of `/wg test`.
- modules/Frame.lua, settings/OptionsSetup.lua, defaults/TeleportSpells.lua: comments only.
- defaults/Profile.lua, settings/Panel.lua: the Tool window scale row.
- libs/LibKa0s (v1.142.0 to v1.150.0): no `OnUpdate`, event or combat handler was added or changed. The only new script handlers are the hover tooltips of `ChartsHeatmap.lua`, and `TooltipBlockRoles.lua` changes a tooltip fill; this addon asks for neither module. `OptionsSkinPicker.lua`, `PerfPanel.lua`, `SimPanelRender.lua` and `WidgetsToolScale.lua` set a window's scale when it opens or the slider moves.

## B13: documentation findings

The docs step synced the docs at e2e442a, and only `attempt.json` changed since. The case counts agree (README badge 1230, docs/test-cases.md:1471, the gate) and every `/wg` command is documented.

- docs/debug.md:170-190: the trace table claims every tag's lines but leaves out four that are written: `popup drag refused: in combat` (modules/FrameLayout.lua:214), `preview not shown: visibility = ...` (modules/Frame.lua:1198), `test mode holds the ... sample` (modules/Frame.lua:1165) and the library's `[Cfg] opened` (libs/LibKa0s/OptionsRegistry.lua:341). No question covers it; `/dev-copilot:sync-docs` fixes it.
- tests/test_surface_parity.lua:92: cites core/DebugLogSetup.lua:162, now inside a stub. Question open.
- tests/test_surface_parity.lua:133: cites settings/OptionsSetup.lua:233; the call is at 252. Question open.
- tests/test_libka0s.lua:986: cites libs/LibKa0s/OptionsCompose.lua:105 and :628; now 117 and 688. Question open.
- tests/perf.lua:243: says seven calls per edge; it measures 7.5. Question open.
- tests/perf.lua:375: the `tabMasterControls` ceiling is far above what the tab costs now. Question open.
- WhatGroup.toc:78, :100, :120, :129 (WG-77) and docs/ARCHITECTURE.md:359 (WG-96): stale line numbers, and a store the map does not name. Questions open, asked by the audit.

## B16: README check

| Rule | Result |
|---|---|
| Section order, H1, no logo | pass |
| Badge row: Midnight 12.1.7 = TOC 120107, Tests 1230 = docs/test-cases.md:1471, the three links | pass |
| Description and clients sentence | pass |
| Screenshots | pass |
| Usage: sub-sections, budgets, no lead, no table, skin sentence, configuration line (README.md:65) | pass |
| Usage covers the features a player can set | finding: README.md:63, Tool window scale is not mentioned |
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
| The join flow | 233 |
| Notifications and master controls | 120 |
| The minimap button and key binding | 112 |
| Skins and fading | 190 |
| (configuration line, README.md:65) | 27 |
| Total | 865 |

## W1: older open checks (24, docs/smoke-tests.md)

- SLASH-1, :80, blank
- SLASH-13, :110, blank
- PANEL-23, :228, blank
- POPUP-10, :469, blank
- TEST-4, :547, blank, pass mark taken off 2026-12-30
- TEST-15, :590, blank, pass mark taken off 2026-12-30
- TEST-17, :605, blank, pass mark taken off 2026-12-30
- TEST-18, :614, blank, pass mark taken off 2026-12-30
- SKIN-1, :1014, blank
- SKIN-6, :1066, blank
- SKIN-19, :1153, blank
- SKIN-31, :1243, blank
- SKIN-32, :1252, failed (owner, 2026-11-02)
- SKIN-34, :1274, blank
- SKIN-35, :1279, blank
- SKIN-36, :1288, blank
- SKIN-37, :1298, blank
- SKIN-38, :1304, blank
- SKIN-39, :1311, blank
- SKIN-40, :1322, blank
- SKIN-41, :1332, blank
- SKIN-42, :1337, blank
- SKIN-43, :1358, blank
- SKIN-44, :1364, blank

## W7: debug rows that do not block

- DC-3, core/WhatGroup.lua:678, missing
- DC-4, modules/Frame.lua:758, missing
- DC-5, core/WhatGroup.lua:1249, missing
- DC-6, modules/Diagnostics.lua:150, missing
- DC-7, modules/FrameBinding.lua:40, missing
- DC-8, modules/Frame.lua:1061, noise
- DC-9, core/SkinSetup.lua:340, missing

L-1 (libs/LibKa0s/DebugLogTiming.lua:121) is for LibKa0s and is not counted.

## Commits since 2.2.0-release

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
