# WhatGroup: release checklist, 2027-01-02

HEAD 5463f6ef on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show bc593da9^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 5463f6ef after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:56 v1.152.0 = newest remote tag v1.152.0; byte identity proved by the vendor suite in the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: three places present (TOC `X-Standard`, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (bc593da9, the same tree as HEAD): Total: 0 warnings / 0 errors in 86 files; 1251 passed, 0 failed, 1 skipped, 1252 total (4 shards). The battery docs/automated-tests/20270101-021458 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: WhatGroup.toc:1 `120107` with standard / camelot load types (Retail only, as the roster); 120107 is the Live Retail number this chain was started with (`retail=120107`); README badge Midnight 12.1.7, `badges_match` true |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md present, stamp v2.154.0; no docs/forever-quirks.md, and none expected |
| releasing-§2.B7 | Dual-client loads clean | n/a | carried from the ready record of 2027-01-02: roster Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 7 checks new or changed since 2.2.0-release are cleared. PANEL-25 (docs/smoke-tests.md:250), TEST-20 (:641), DIAG-37 (:1011) and FADE-11 (:1474) read `pass (the owner's word, 2027-01-01)`, recorded in 6551375 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/WhatGroup --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: `schema.changed` false: `NS.SCHEMA_VERSION` 2 at the tag and at HEAD (core/Database.lua:27), no migration file changed |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | carried from the ready record of 2027-01-02: no hot path changed since 2.2.0-release; the files are judged below. No capture exists, and the addon does not claim the performance-§12 exemption (docs/ARCHITECTURE.md:421) |
| releasing-§2.B12 | Version named everywhere | pass | `WhatGroup.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/WhatGroup.lua:36` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 7 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 5463f6ef: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-021458/ANALYSIS.md has `## Preview and simulation data`, answer Current; docs/test-sim/2026-12-31-3/03_FIX_LIST.md has nothing to fix |
| releasing-§2.B16 | README passes the wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. Its changed lines were read against the code. 137 lines, Usage 900 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31/02_DEVIATIONS.md (standard v2.154.0): no High or Medium row; read at e98e968 |
| releasing-§2.B18 | The log can explain a bug, and no line is unsafe | pass | carried from the ready record of 2027-01-02: `holds --step debug` prints `holds`; docs/debug-coverage/2026-12-31-2 has nothing to fix; read at e98e968 |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 27 checks not new and not cleared: 26 blank, not run or only reported, and 1 failed (SKIN-32). The owner's word of 2027-01-01 is recorded on the four B8 checks only, and these still read as they did; listed below |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: bugs: medium 0, low 0. Enhancements 1: #2 "Validate the MapIDs and SpellIDs" (severity:medium) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: newest commit under media/screenshots/ is ef6e1d5 (2026-12-27); e4703d6, 6465b1f and ef5fbef changed the settings page since. The popup in the pictures is unchanged. Showcase: captured at ccfb244 (2026-12-13), 27 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` is false |
| releasing-§2.W5 | Seed lists checked against the current build | pass | carried from the ready record of 2027-01-02: `python3 tools/seeds/teleports.py status --flavor retail` prints `CURRENT 12.1.7.71586 (2026-12-30-retail)` |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none open. WG-97, the newest audit's one MUST row, was closed by ef081aa: docs/ARCHITECTURE.md:359 names the three stores and :439 gives the right line count; read at e98e968 |
| releasing-§2.W7 | Noisy debug output, and small gaps | pass | carried from the ready record of 2027-01-02: no row open. Lines: 115 in a normal session, 0 over 100 unchanged passes, 50 in the report (docs/debug-coverage/2026-12-31-2/02_COVERAGE.md:52); read at e98e968 |

## B13: the files changed since the ready record

- `README.md`
- `WhatGroup.toc`
- `core/WhatGroup.lua`
- `docs/slash-dispatch.md`
- `tests/test_envsetup.lua`
- `tests/test_launcher.lua`
- `tests/wow_mock.lua`
