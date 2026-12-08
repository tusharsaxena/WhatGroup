# 01 — Current state (2026-12-08)

**Repository:** Ka0s WhatGroup, `de7aac0` on `feat/2026-12-08-collection-sweep`, clean tree.
**Kind:** **Addon** (`dev-copilot-profile` → `profile=wow`, `kind=addon`, `reason=toc:## Interface`;
confirmed against `standards/ADDONS.md`, whose addon table carries the `Ka0s WhatGroup` row). Measured
against the **whole addon rule set** and the whole `AUDIT.md` playbook.
**Standard:** **v2.127.0 (2026-12-07)**.
**Source of the standard:** the sibling checkout `../WowAddonStandards` at
`969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. All three sibling checks passed: `git status --porcelain`
printed nothing, and `git rev-parse HEAD` equals `git ls-remote origin refs/heads/master`
(`969d90b…`). No network copy was fetched, so there was no fetched copy to `diff -rq` against.
**Roster row:** Clients **`Retail`**; launcher menu entries *Enabled · Locked · Test mode · Show window
(the group popup)*; skin picker preview **`test`**; sim column **`none`** (`standards/ADDONS.md:39`).
**Previous audit:** `docs/audits/2026-10-07/` (standard v2.76.1). The ID prefix **`WG-`** is reused.

This is a snapshot, section by section. Findings are in `02_DEVIATIONS.md` and evidence in
`03_EVIDENCE.md`.

## Layout (`layout`)

- The skeleton is `core/`, `defaults/`, `modules/`, `settings/`, `locales/`, `media/`, `tests/`,
  `tools/`, `docs/`, plus a root `Bindings.xml` and `WhatGroup.toc`. `git ls-files` shows 28 load-list
  `.lua` files (TOC-derived, `libs/` excluded).
- The authored Lua census (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`, `tests/`
  included) totals 28,229 lines. The largest files are `modules/Frame.lua` (1299), `core/WhatGroup.lua`
  (1235) and `tests/test_libka0s.lua` (1117). Nothing is over the 1500 cap. The hub carries
  `### Files over the 1500-line cap` (`docs/ARCHITECTURE.md:611`), dated 2026-12-02, and its three
  figures match today's tree. `tests/_kit/test_layout_cap.lua` is wired (`tests/run.lua:247`).
- **Generator placement:** `tools/seeds/teleports.py` writes `docs/seed-research/` bundles. It sits under
  `tools/`, is in neither the TOC nor any test load list, and `.pkgmeta` ignores `tools`. Compliant.
- **`Bindings.xml`:** at the root, absent from the TOC (`grep -n Bindings WhatGroup.toc` is empty), not
  in `.pkgmeta`'s ignore list, and one `CLICK WhatGroupTogglePopup:LeftButton` binding with
  `category="BINDING_HEADER_WHATGROUP"`, no `header` and no `default`.
- **Logo:** `media/logos/whatgroup.logo.128.tga` has TGA header type 2 (uncompressed), 128×128, 32 bpp.

## TOC (`toc-file`)

- `## Interface: 120105` plus exactly `## AllowLoadGameType: standard` and
  `## ExcludeLoadGameType: camelot`. That matches the roster's `Retail` row (`toc-file-§3`, `clients-§2`).
- `## Title: Ka0s WhatGroup`. `## IconTexture` names the addon's own 128 TGA. `## SavedVariables:
  WhatGroupDB` is the only one, since Perf is not wired. `## OptionalDeps` names the six libraries and
  `EllesmereUI`. `## X-Standard` is set. `## X-Curse-Project-ID: 1489907` matches the README's live
  CurseForge badge.
- Every load-bearing line carries a comment naming what resolves. The nine `path:line` citations in TOC
  comments were re-read and all resolve (03 §C). `test_toc_paths` is declared from `tests/_kit/`
  (`tests/run.lua:261`). Kit revision 68 is the revision that ships it.
- `libs\LibKa0s\LibKa0s.xml` is listed once, last in `# Libraries`.

## Libraries (`library-stack`)

- Ace3 (LibStub, CallbackHandler, AceAddon, AceEvent, AceConsole, AceTimer, AceDB, AceGUI, AceConfig,
  AceDBOptions), LibSharedMedia-3.0, LibDataBroker-1.1, LibDBIcon-1.0 and `libs/LibKa0s/`.
- **Provenance:** root `CLAUDE.md` reads `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s)
  v1.124.1 (MIT).`, with `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye,
  info, lock, move, reset, settings, unlock, volume-high.` on the next line. There is no sounds line,
  which means `none`. The README has no provenance line and no library inventory.
- **Drift:** both `diff -r` runs against the `v1.124.1` tag (`git archive v1.124.1`) are clean. The
  payload diff prints only `Only in <LibKa0s>/…/media/icons` lines for undeclared icons (213 lines) and
  one `Only in <LibKa0s>/…/media/sounds: callout` line. `tests/_kit` matches `testkit/` exactly.
  `libs/LibKa0s/media/icons/` holds exactly the 14 declared icons plus `LICENSE-open-iconic.txt` and
  `CREDITS.txt`. `media/sounds/` is empty. The library is at v1.128.0 upstream, which is a scheduling
  question, not drift.
- **Majors wired, per their setup files:** Core (`core/CoreSetup.lua`), Media (`core/MediaSetup.lua`),
  Skin (`core/SkinSetup.lua`), Env (`core/EnvSetup.lua`), Compat (`core/Compat.lua`), DebugLog
  (`core/DebugLogSetup.lua`), Launcher (`core/LauncherSetup.lua`), Lifecycle (`core/LifecycleSetup.lua`),
  Schema (`settings/SchemaSetup.lua`), Options (`settings/OptionsSetup.lua`), Slash (`settings/Slash.lua`),
  Tooltip (`Tip.PlaceOr`, `modules/Frame.lua:567-576`), Widgets (`W.HeaderButtons`,
  `modules/FrameLayout.lua:64`) and Sim, for data only (`Sim.Sample("retail")`, `core/TestPreview.lua:27`).
  **Declined:** Perf (register row), Bus (#21), Item (#13), Pool (#14). Widgets was declined in #12 and
  has since been adopted (WG-91).
- **Not adopted, owed at adoption (no severity):** the report seam `D:Report` (LibKa0s#79). There is no
  `:Report(` call and no `DevTools_Dump` in the addon's own code.

## Patterns (`architecture`, `savedvariables`)

- The addon is an AceAddon shell plus one feature module that registers no event, so it sits below the
  `architecture-§4` threshold. There is no bus and no `Ka0s_` message (the grep is empty).
- **Writes:** every schema row goes through `NS.SchemaRuntime` (`Helpers.Set`). The named non-setting
  state is `db.global.windows` (owner `NS.Windows`) and `db.global.minimap.minimapPos` (LibDBIcon's), both
  named in the hub (`docs/ARCHITECTURE.md:115-125`). **`db.global.skinNotice`**, which
  `core/SkinSetup.lua:387` writes, is named nowhere (WG-87). There is no structural registry.
- **SavedVariables:** `NS.SCHEMA_VERSION` with a migration runner in `core/Database.lua`. The new
  `skin.*` keys arrive through AceDB defaults, and `docs/schema.md` says no migration is owed for them.

## Settings (`options-ui`, `skinning`, `frame-layering`)

- One General page, tabbed **Master controls → Notifications → Skin (`Appearance`) → Keybindings**, plus
  the AceConfig Profiles sub-page and the library landing page. Both of those are exempt from the strip
  rule.
- **Master controls** is composed by `Helpers.MasterControls` (`settings/Panel.lua:151`). Test mode is
  present. The Keybindings tab is last (`settings/Panel.lua:334`), and the General Defaults tooltip ends
  with `Helpers.KEYBINDS_UNCHANGED` (`:344`).
- **Skinning is adopted.** `Skin:RegisterOwner(addonName, …)` is at `core/SkinSetup.lua:558`. The picker
  spec passes `preview = { mode = "test", … }` (`:292-298`), which matches the roster. `test_skin_values`
  and `test_skin_switch` are declared (`tests/run.lua:256-257`). There is no `stockDefault` and no
  `EllesmereUIDB`. The literal-color grep hits only the degraded window-skin fallback in
  `core/CoreSetup.lua:109-110`.
- **Frame layering:** the popup's single `SetFrameStrata(STRATA_POPUP)` (`modules/Frame.lua:817`) reads
  `NS.Constants.LAYERS`. There is no `SetFrameLevel`. The popup is `DIALOG` and not toplevel, under a
  register row.
- **Media pickers:** no LSM key list feeds a picker, and there is no `LSM30_` name.
- **No combat close of the settings window.** The `SettingsPanel|HideUIPanel|ToggleGameMenu|OpenToCategory`
  grep has no hit in addon code outside comments.

## Slash (`slash-commands`)

- `NS.COMMANDS` holds 18 verbs (`settings/Slash.lua:41-95`). `skin` comes directly after `config`.
  `diagnostics` appears in exactly one row. `liveVerbs` is `lib.LIVE_VERBS` plus `profile`
  (`settings/Slash.lua:260-262`). There is no `probe` verb and no in-game client probe.
- **Stand-down:** this is one `LibKa0s-Lifecycle-1.0` latch with `disabled` and `perf` holds
  (`core/LifecycleSetup.lua`). `NS.StandDown` (`core/WhatGroup.lua:435-463`) unregisters all four events
  and the `EventRegistry` `SetItemRef` callback, cancels the notify timer, the cooldown ticker and the
  login picker timer, and hides the popup at the source. The owed-`Hide` `PLAYER_REGEN_ENABLED` now goes
  through `NS.SafeRegisterEvent` (`:461`), which closes WG-84. **One survivor:** the skin-notice combat
  retry `_G.C_Timer.After(NOTICE_RETRY, …)` (`core/SkinSetup.lua:402`) has no handle, and its stood-down
  branch can still write `db.global.skinNotice` (WG-85).
- `tests/test_disabled.lua` (748 lines) is listed in `tests/run.lua:229`. The ten-step walk is in 03 §F.
  Step 6 discards `__fireUnconditional`'s counts (WG-90), and step 4 never arms the notice retry
  (WG-92).

## Launcher (`launcher`)

- There is one LDB object, `label = NS.BRAND_NAME` (`"Ka0s WhatGroup"`, `core/CoreSetup.lua:39`). The
  descriptor passes `isEnabled`/`setEnabled`, `isLocked`/`toggleLock`, `isTestMode`/`toggleTestMode` and
  `isWindowShown`/`toggleWindow` (`core/LauncherSetup.lua:155-201`), which match the roster. It passes
  `debug` and `debugAtEnable`, and has no `onTooltipShow`, `onClick` or `extraEntries`.
- **Key binding:** the button is `WhatGroupTogglePopup`, a plain button registered `AnyDown`
  (`modules/FrameBinding.lua:37`). `BINDING_HEADER_WHATGROUP` comes from the brand (`:52`), and the label
  goes through `L` (`:53`). `Kit.assertBindingsXml` is used in `tests/test_keybinds.lua` and
  `tests/test_launcher.lua`.

## Debug (`debug-logging`)

- The DebugLog descriptor passes `addonName` (`core/DebugLogSetup.lua:175`) and the console font. There
  is one close wrapper (`core/CoreSetup.lua:177`) plus its degraded twin (`:112`), and nothing else calls
  `MakeCloseButton(`.
- **Diagnostics:** there is one `COMMANDS` row, and the `debug` handler checks `diagnostics` first
  (`settings/Slash.lua:517`). There is no `diag`/`dump`/`dx` alias. The `SetEnabled` call at
  `settings/Slash.lua:520` is the `on`/`off` word, not a wrapper around the run. The rejected-events list
  is reported through `modules/Diagnostics.lua:98`.

## Events and taint (`events-frames-taint`)

- Registration goes through `NS.SafeRegisterEvent` = `lib.SafeRegisterEvent` (`core/CoreSetup.lua:149`).
  Rejected names land in `NS.RejectedEvents` and are reported by `diagnostics`.
- **Hooks (§9):** `hooksecurefunc(C_LFGList, "ApplyToGroup", …)` (`core/WhatGroup.lua:85`) and the
  fallback `hooksecurefunc("SetItemRef", …)` (`:149`). Both exist at
  `wow-ui-source@440c243e:Interface/AddOns/Blizzard_GroupFinder/Mainline/LFGList.lua:3700` (the call
  `C_LFGList.ApplyToGroup(…)`) and `wow-ui-source@440c243e:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ItemRef.lua:6`
  (`function SetItemRef(link, text, button, frame)`).
- **§10:** neither hook body, and no click handler or timer, calls a Blizzard handler that writes
  Blizzard state.
- **§11:** the addon sends no chat. Its one `macrotext` is a `/cast <spell>` secure macro
  (`modules/Frame.lua:615`), which puts no text in any channel.
- **§8** is covered by its register row.

## Clients (`clients`)

- Retail-only. There is no `WOW_PROJECT_*` or `GetBuildInfo` read in addon code and no Forever branch.
- **The reason it is Retail-only** is recorded in neither the README's supported-clients sentence nor
  `docs/ARCHITECTURE.md` (WG-86). It lives only in `docs/scope.md:22`.
- **Seed list:** `defaults/TeleportSpells.lua` is re-validated against the Retail DB2 by
  `tools/seeds/teleports.py` into `docs/seed-research/` (`clients-§10`). The 26 seed unit tests pass.

## Tests and lint (`testing`, `lint`)

- `ka0s-bounded lua tests/run.lua` gives **1149 passed, 0 failed, 1 skipped, 1150 total**, exit 0, on kit
  revision 68.
- `ka0s-bounded luacheck .` gives **0 warnings / 0 errors in 79 files**, exit 0. `exclude_files` is
  `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/` and `tests/_kit/`. There is no
  top-level `ignore`, and the test tree is in scope through `files["tests/"]`.
- The `docs/test-cases.md` inventory equals `lua tests/run.lua --list` byte for byte. The README badge
  reads `1149/1149`.
- `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` ran 26 tests, OK.

## Performance (`performance`)

- The harness is not wired, under the ratified `performance-§12` row (the exemption is not claimed).
  `tests/perf.lua` exists. `docs/performance.md` carries the dated sweep (2026-11-06, 31 lines). Today the
  same command returns 29 lines across 6 files. The count is dated, so this is not drift.

## Automated tests (`automated-tests`)

- The runner is vendored. `docs/automated-tests/{README.md,RESULTS.md}` exist, and there is no
  `docs/complexity.md`.
- The newest bundle is `20261104-042405` (`a76ac32`, clean, `release: null`). The runner reports it is
  **73 commits behind HEAD**. The newest release run is `20261009-191829` (1.6.0).
- The complexity suite today, through `--no-bundle`, gives `pass`, 0 warnings, 17588 NLOC / 2388
  functions, max CCN 15. The three band files are the same three as before.

## Packaging (`packaging`)

- Checks (a), (b) and (c) of the dot-entry script print nothing. `.claude` is untracked and
  justified in a comment.

## Line endings (`line-endings`)

- `.gitattributes`, 84 lines, verbatim: `* text=auto eol=crlf` (`:26`), `*.sh text eol=lf` (`:36`),
  `*.py text eol=lf` (`:37`), and 20 `binary` lines. That is the client-bound canonical body length.
- Check (e) counts **0** tracked files that disagree with the pin. The kit gate `test_eol` is wired
  (`tests/run.lua:238`).

## Root documents (`documentation-§1`, `§2`, `§7`)

- **README:** the H1 is `# WhatGroup`. That is allowed, because the TOC Title and the launcher label both
  carry `Ka0s WhatGroup`. The five badges are in order. The standard badge is bare (`README.md:6`). There
  is no logo, no numbered list and no font text. Usage names `/wg skin` (`:38`). `## Reporting a bug` is
  verbatim. Version History rows are `- `-prefixed. `## Credits` credits Open Iconic.
  **Two angle-bracket placeholders** remain (`:36` `<key> +1`, `:62` `/wg profile <name>`, WG-88). The
  supported-clients sentence has no reason sentence after it (WG-86).
- **CLAUDE.md:** the stub shape, with the compliance section, the docs pointer, the gate line, and the
  provenance and icons lines.
- **DEPENDENCIES.md:** present, with one internal contradiction about Python (WG-77).

## `docs/`

- **Tier 1:** all six are present. **Trio:** present.
- **Tier 2:** `slash-dispatch.md`, `midnight-quirks.md`, `debug.md`, `compat-layer.md` (9 shims by
  documentation-§3's grep) and `profiles.md` are present. `forever-quirks.md`, `message-bus.md` and
  `perf-analysis/README.md` carry *Not applicable* rows. **`known-limitations.md`, `taint.md` and
  `forever-probes.md` have no row** (WG-89).
- **`midnight-quirks.md`:** the vendored block is stamped `quirks catalog v2.127.0`, and the text between
  its markers is byte-identical to `client-quirks.md` once CRs are stripped.
- **Map:** four tables in order. Every `.md` under `docs/` is registered exactly once, with no dangling
  row. There is no non-canonical name, no retired doc and no `docs/perf-runs/`.
- **Hub shape:** `docs/ARCHITECTURE.md` is **615 lines**. At the last audit it was 387 (`45a2eac`). That
  is past the ~400 SHOULD (WG-76). Module Map (60 lines) and Settings Schema (60 lines) are at the spill
  threshold and both link their topic doc. The bulk is in four sections the standard does not mandate:
  Frame layering (54 lines), Tooltip placement (38), Skins (105) and Invariants (30).
- **`docs/superpowers/`:** no file has been added since 2026-10-07, so check (g) has nothing to read.
- **Re-vendor store:** 77 tags vendored since the 2026-08-25 horizon and 77 recorded. The difference is
  empty, which closes WG-71.

## The register and the issue store (`audit-review-history`)

- `## Documented deviations` holds **ten** rows (`docs/ARCHITECTURE.md:598-607`). Each was evaluated in 02.
- `gh issue list --state all` returns 24 issues, all labeled, with no `[status]` prefix. Open: #2
  (`state:triaged`, validate map and spell IDs) and #24 (`state:triaged`, in-game simulator). There is no
  `docs/pending/LEDGER.md`.
- **Adoption declines live only as closed issues today:** #7, #9, #10, #11, #12, #13, #14 and #21. Per the
  owner's instruction relayed for this run, adoption declines are to be collated in one documentation
  list for owner review rather than filed as issues. 04 §6 designs that list.
