# 03 — Evidence (2026-12-08)

Every command below ran at `de7aac0` from the repository root, and its real output is quoted. Each
`file:line` was re-read before it was written here, and the quoted text is what is there. Each count
states its scope.

## §A Mechanical runs

**Kind detector.**
```
$ dev-copilot-profile
profile=wow
kind=addon
reason=toc:## Interface
```

**Standard source.**
```
$ git -C ../WowAddonStandards status --porcelain           # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
```

**Lint.** Scope: luacheck's own walk under `.luacheckrc`. It excludes `libs/`, `docs/audits/`,
`docs/reviews/`, `docs/revendor/`, `_dev/` and `tests/_kit/` (`.luacheckrc:18`). There is no top-level
`ignore`, and `files["tests/"]` is at `:74`.
```
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 79 files      (exit 0)
```

**Headless suite** (kit revision 68, `tests/_kit/framework.lua:20` `Kit.VERSION = 68`).
```
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
1149 passed, 0 failed, 1 skipped, 1150 total   (exit 0)
```
The one declared skip is "diagnostics contract: an addon that opts out …". The addon keeps the
default. The other `SKIP` lines in the output come from the kit's fixture self-tests, for example "no
.toc at the repository root (a library repo)", and are not counted in the totals line.

**Inventory.**
```
$ ka0s-bounded lua tests/run.lua --list > list.md; diff list.md docs/test-cases.md && echo INVENTORY_IN_SYNC
INVENTORY_IN_SYNC
```
`README.md:7` `![Tests](https://img.shields.io/badge/Tests-1149%2F1149_passing-green)`.

**Seed contract tests.**
```
$ python3 -m unittest discover -s tools/seeds -p 'test_*.py'
Ran 26 tests in 0.032s
OK
```

**Complexity,** through the vendored runner, verbatim and writing nothing.
```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
WhatGroup 1.6.0 — automated tests — 20261208-014017
  complexity  pass  — 0 warnings (fun rate 0.00), 17588 NLOC / 2388 funcs, avg NLOC 6.9, avg CCN 1.9 (max 15), avg tokens 54.1 (recorded, non-gating)
  verdict: green
  record:  newest bundle 20261104-042405 measured a76ac32, 73 commit(s) behind HEAD — its figures describe a tree this one is no longer
```
`docs/automated-tests/20261104-042405/manifest.json`: `"release": null`, `"sha": "a76ac321…"`,
`"dirty": false`, `suites.complexity` `{maxCcn 15, nloc 16733, functions 2275, bandFiles 3, blindFiles
0, crashedFiles 0}`. The release runs are `20260910-234511` (1.4.0), `20260927-030357` (1.5.0) and
`20261009-191829` (1.6.0), read off every `manifest.json` whose `release` is not null.

**LOC census.** Scope is `layout-§1`'s: tracked authored Lua, `tests/` included, `libs/` and
`tests/_kit/` excluded.
```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -4
   1117 tests/test_libka0s.lua
   1235 core/WhatGroup.lua
   1299 modules/Frame.lua
  28229 total
```
`docs/ARCHITECTURE.md:615`: "the largest authored file is `modules/Frame.lua` at 1299 lines, then
`core/WhatGroup.lua` at 1235 and `tests/test_libka0s.lua` at 1117". It matches.

**Vendored library drift.** Run against the provenance tag, not the sibling's `HEAD`.
```
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md
50:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C $S/lk
$ diff -r $S/lk/LibKa0s libs/LibKa0s | grep -v "^Only in $S/lk/LibKa0s/media/icons: \|^Only in $S/lk/LibKa0s/media/sounds: "
                                                     # (no output; grep exit 1)
$ diff -r $S/lk/LibKa0s libs/LibKa0s | grep -c media/icons
213
$ diff -r $S/lk/testkit tests/_kit; echo $?
0
$ find libs/LibKa0s/media/icons libs/LibKa0s/media/sounds | sort
… CREDITS.txt LICENSE-open-iconic.txt chevron-down.tga chevron-up.tga clear.tga close.tga confirm.tga
copy.tga eye.tga info.tga lock.tga move.tga reset.tga settings.tga unlock.tga volume-high.tga
libs/LibKa0s/media/sounds                            # empty
```
The 14 `.tga` files equal `CLAUDE.md:51`'s declaration. The README carries no provenance line and no
library heading:
```
$ grep -n 'Bundles \[LibKa0s\]' README.md          # (empty)
$ grep -nE '^## (Libraries|Bundled libraries|…)' README.md   # (empty)
```

**Line endings.** Scope: the whole tracked set, no exclusions.
```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ wc -l .gitattributes
84 .gitattributes
$ git ls-files -z | xargs -0 sh -c '…the prompt'"'"'s (e) loop…' sh 2>/dev/null | tr -cd "\0" | wc -c
0
```

**Packaging.** This is `AUDIT.md`'s (a), (b) and (c) script, run verbatim. It printed nothing but the
trailing `done`. `.claude` is untracked, carries an explanatory line, and `.pkgmeta` names it.

**TGA header.**
```
$ python3 -c "d=open('media/logos/whatgroup.logo.128.tga','rb').read(18); …"
type 2 w 128 h 128 bpp 32
```

## §B The register and the issue store

**Register.** `docs/ARCHITECTURE.md:590` is `## Documented deviations`, and its rows are at `:598-607`.
The first cell of each row:
- `:598` `` `performance-§12` (the exemption is not claimed) ``
- `:599` `` `localization-§1` ``
- `:600` `` `events-frames-taint-§8` ``
- `:601` `` `standalone-windows` `` (footer Close mark)
- `:602` `` `standalone-windows` (*Which marks a window owes* …) ``
- `:603` `` `standalone-windows` `` (ESC proxy)
- `:604` `` `frame-layering-§1`, `frame-layering-§4` (windows are toplevel) ``
- `:605` `` `frame-layering-§4` (nothing invisible stays mouse-live) ``
- `:606` `` `layout-§1`, `automated-tests-§4` (the on-notice band's shelf life) ``
- `:607` `` `options-ui-§1` ``

**Triggers, re-checked against today's rule text:**
- `frame-layering.md:49`: "**The event-raised notice previewed from Settings.** A popup raised by a game
  event … **MAY** sit at `DIALOG`, not toplevel".
- `frame-layering.md:92`: "a secure child that cannot be … is disarmed at `PLAYER_REGEN_DISABLED`, or the
  residual is a `## Documented deviations` row."
- `standalone-windows.md:7`: "(Secure/action-button content is the exception and follows
  events-frames-taint-§2.)"
- `options-ui.md:62`: "**`enable` and `disable` SHOULD take route (a).** … WhatGroup takes it under its
  owner's ruling on WhatGroup#22."
- `performance.md` `### 12.` (a): "The addon has **no `OnUpdate` handler, no repeating ticker**, …". It
  carries no transient-window amendment.
- `modules/Frame.lua:676`: `cooldownTimer = WhatGroup:ScheduleRepeatingTimer(function()`. This is the one
  repeating timer.
- `core/WhatGroup.lua:191`: `NS.Print = p`. The `_print` seam is set before `settings\`.

**Issue store.**
```
$ gh issue list --state all --limit 200 --json number,title,state,labels
24 OPEN   enhancement,state:triaged,severity:low     In-game simulator (like Drop Watcher's /dw sim)
22 CLOSED enhancement,state:done,severity:medium     LibKa0s-Schema-1.0: adopting the seam breaks the degraded enable and test verbs
21 CLOSED enhancement,state:will-not-do,severity:low LibKa0s-Bus-1.0: no bus in this addon for it to wrap
…
14 CLOSED state:will-not-do,severity:low LibKa0s-Pool-1.0: declined — a one-shot singleton window with a fixed field set
13 CLOSED state:will-not-do,severity:low LibKa0s-Item-1.0: declined — LFG metadata and spell IDs, no items
12 CLOSED state:will-not-do,severity:low LibKa0s-Widgets-1.0: declined — no control in this addon wants it
11 CLOSED state:will-not-do,severity:low LIBKA0S-05: DebugLog console window position not persisted (library gap)
10 CLOSED state:will-not-do,severity:low LIBKA0S-08: global reset stays host-owned as Helpers.RestoreAllDefaults
 9 CLOSED state:will-not-do,severity:low LIBKA0S-09: Helpers.InlineButton stays host-owned
 7 CLOSED state:will-not-do,severity:low LIBKA0S-15: Perf declined — ratified in ARCHITECTURE Documented deviations
 5 CLOSED state:will-not-do,severity:low Add an `X-Wago-ID` to `WhatGroup.toc` or ratify a Curse-only deviation
 2 OPEN   enhancement,state:triaged,severity:medium   Validate the MapIDs and SpellIDs
```
All 24 issues carry a `state:` label, and none has a `[status]` prefix. `ls docs/pending` finds nothing.

## §C TOC comment citations (re-read)

```
core/DebugLogSetup.lua:162: NS.DebugLog = lib:New({
settings/Panel.lua:332: local GENERAL_OPTS = { tabs = {
settings/Slash.lua:146: local CLI_MISSING = NS.LIBKA0S_MISSING .. ", so the settings CLI is unavailable."
core/CoreSetup.lua:41: NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of " .. NS.BRAND_NAME ..
settings/Schema.lua:520: local S = Settings.SchemaLib:New{
settings/Panel.lua:261: NS.SchemaRuntime.AddRows(MASTER_ROWS, 1)
settings/OptionsSetup.lua:379: Settings.Helpers = O
settings/Panel.lua:151: local MASTER_ROWS, MASTER_TAIL = Helpers.MasterControls{
settings/Schema.lua:29: local C         = NS.C
```
`tests/run.lua:261`: `{ name = "test_toc_paths", dir = "tests/_kit/" },`.

## §D Re-vendor store

This is `AUDIT.md`'s script, run verbatim through `bash -s`.
```
horizon=2026-08-25
77        # tags vendored (read off CLAUDE.md at each commit touching libs/LibKa0s or tests/_kit)
77        # tags recorded (read off docs/revendor/*/ names and 01_DELTA.md line 1)
--- vendored, unrecorded:
          # (empty; grep exit 1)
```
This closes WG-71.

## §E WG-85: the uncancelable notice retry

- `core/SkinSetup.lua:377`: `local NOTICE_RETRY = 5   -- seconds between asks while the player is in combat`
- `core/SkinSetup.lua:385-388`:
  ```lua
  local noticeStore = {
      get = function() local g = noticeGlobal(); return g and g.skinNotice or nil end,
      set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,
  }
  ```
- `core/SkinSetup.lua:393-397`:
  ```lua
      if NS.IsStoodDown and NS.IsStoodDown() then
          -- A stood-down addon shows nothing, but a seen record still silences the rest (SG-L3).
          O.SkinNotice(nil, noticeStore, true)
          return nil, "standdown"
      end
  ```
- `core/SkinSetup.lua:400-405`:
  ```lua
      if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
          noticeWaiting = true
          _G.C_Timer.After(NOTICE_RETRY, function()
              noticeWaiting = false
              NS.MaybeShowSkinNotice()
          end)
  ```
- `core/SkinSetup.lua:336-339` (`NS.HideSkinPicker`, which the stand-down calls at
  `core/WhatGroup.lua:454`) cancels `loginTimer` only:
  `if loginTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(loginTimer) end`.
- `libs/LibKa0s/OptionsSkinPicker.lua:1341-1342`, inside `function O.SkinNotice(spec, store,
  recordOnly)` (`:1331`): `if lib.__noticeClaimed and lib.__noticeClaimed >= v then` / `store.set(v)`.
  This runs before the `if recordOnly then return nil, "standdown" end` at `:1345`.
- **The standard names the instance:** `slash-commands.md:216`: "The skin notice's combat retry in the
  per-addon `core/SkinSetup.lua` (`C_Timer.After(NOTICE_RETRY, …)` inside `NS.MaybeShowSkinNotice`, whose
  stood-down branch can still write `db.global.skinNotice`) is the measured case … Those copies are audit
  debt, filed against this bullet."

**The full stand-down census.** Scope: the TOC-derived load list (28 files), `libs/` excluded.
```
$ loadlist | xargs grep -nE 'C_Timer\.|ScheduleTimer|ScheduleRepeatingTimer|NewTicker|NewTimer|OnUpdate'
core/SkinSetup.lua:400 / :402      C_Timer.After(NOTICE_RETRY …)   -- no handle  -> WG-85
core/SkinSetup.lua:441 / :442      loginTimer = a:ScheduleTimer(…) -- canceled in NS.HideSkinPicker (:338)
core/WhatGroup.lua:1001            self.notifyTimer = self:ScheduleTimer(…) -- canceled in WipeCapture (:992)
modules/Frame.lua:676              cooldownTimer = …ScheduleRepeatingTimer(…) -- canceled (:544) via NS.FrameStandDown
settings/OptionsSetup.lua:338/346  C_Timer.After(0, …) -- next-frame panel hops, reached only from a settings OnShow (player act)
```
The registrations are four `NS.SafeRegisterEvent` calls (`core/WhatGroup.lua:394-402`) and the
`EventRegistry` callback (`:140`). All five are undone at `:437-443`.

## §F `tests/test_disabled.lua`: the ten-step walk

| Step | Asserted at | Verdict |
|---|---|---|
| 1 Baseline, `R_on` non-empty | `:139` "disabled 1: enabled, the addon holds a NON-EMPTY registration set" | covered |
| 2 Through the write seam | `:168` "the write seam is the route — the checkbox and the verb reach the same latch" | covered |
| 3 Empty by count and name, `-- red under:` | `:155`, `:159` "-- red under: drop the four UnregisterEvent calls…" | covered |
| 4 No timer | `:209-233`. It arms only the notify timer, then asserts `#mock.__timers() == 0` at `:225` and `:232`. | **partial: WG-92** (the notice retry is never armed) |
| 5 Frames hidden | `:239` | covered |
| 6 Unconditional fires | `:274-318`. `mock.__fireUnconditional(NS.addon, "GROUP_ROSTER_UPDATE", "GROUP_ROSTER_UPDATE")` (`:304`), `…"PLAYER_REGEN_DISABLED"…` (`:305`) and `…"PLAYER_REGEN_ENABLED"…` (`:306`) discard their return. The zero assertions are at `:314-316`, and `-- red under:` is at `:285`. | **partial: WG-90** |
| 7 Slash surface | `:324`, `:400`, `:427` (refusal line), and the perf line inside `:427` | covered |
| 8 Launcher and key | `:460`, `:491`, `:540` | covered |
| 9 Re-enable from current state | `:568`, `:582` | covered |
| 10 Latch, both orders, `-- red under:` | `:605` / `:611`, `:626` / `:629`, `:643` | covered |

`tests/_kit/mock_record.lua:622-634`: `function M.__fireUnconditional(target, event, ...)` … `return 0`
… `return 1`. It returns a count.

## §G Clients, README and docs

- **`README.md:9`:** "Retail only. WhatGroup remembers the group you signed up for through the Group
  Finder tool." No reason sentence follows "Retail only." (WG-86)
- **`docs/scope.md:22`:** "**Classic / Wrath / Cataclysm.** Retail only. … The Premade Group Finder API
  surface and the `Settings.RegisterCanvasLayoutCategory` shape are retail-specific." The reason exists,
  but in neither place `clients-§2` names.
- **`grep -n -i 'forever\|clients' docs/ARCHITECTURE.md`:** hits only `:563` (the `forever-quirks.md`
  row) and `:562`.
- **`README.md:36`:** "… the button reads `<key> +1` and its tooltip names both." (WG-88)
- **`README.md:62`:** "… `/wg profile` lists your profiles, and `/wg profile <name>` switches to one."
  (WG-88)
- **`grep -rn skinNotice docs/*.md`:** empty. **`docs/ARCHITECTURE.md:109`:** "The account-wide `global`
  table carries `schemaVersion`, `windows` and `minimap`." (WG-87)
- **`docs/ARCHITECTURE.md:557-568`** (`### Conditional`) holds eight rows: `slash-dispatch.md`,
  `midnight-quirks.md`, `forever-quirks.md`, `debug.md`, `message-bus.md`, `compat-layer.md`,
  `profiles.md` and `perf-analysis/README.md`. It has no `known-limitations.md`, `taint.md` or
  `forever-probes.md` row. Known Limitations is `:530-540` (11 lines) and Taint Notes is `:228-267` (40
  lines). (WG-89)
- **Compat shim count:** `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` →
  `9`, which matches the row at `:566`.
- **Hub size:** `wc -l docs/ARCHITECTURE.md` → `615`. `git show 45a2eac:docs/ARCHITECTURE.md | wc -l` →
  `387`. `##` headings at `:5`, `:11`, `:71`, `:131`, `:146`, `:173`, `:214`, `:228`, `:268`, `:322`,
  `:360`, `:465`, `:495`, `:501`, `:514`, `:530`, `:541`, `:590`. (WG-76)
- **Quirks block:** `docs/midnight-quirks.md:5` `<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source:
  WowAddonStandards) -->`, `:325` `<!-- END VENDORED -->`.
  `diff <(tr -d '\r' < client-quirks.md) <(tr -d '\r' < block)` → `IDENTICAL`.
- **Map coverage:** `ls docs/*.md docs/automated-tests/*.md` lists 22 files, each registered once in
  `:546-588`.

## §H WG-77 sites

- **`DEPENDENCIES.md:139-141`:** "> `lizard` is written in Python, so installing it pulls in Python 3 as
  its host. The only other / > reason Python appears in this file is the logo recipe in section 3; no
  script, test or build step / > in this repo is written in Python."
- **`DEPENDENCIES.md:40-42`:** "Five things. Lua 5.1, luacheck and ka0s-bounded are required to run the
  green gate, git is required for / the vendor gate, and lizard is optional per commit and required at
  release. The gate's seed tests also / need Python 3 (section 3)."
- **`DEPENDENCIES.md:257-258`:** "Its tests are `python3 -m unittest discover -s tools/seeds -p
  'test_*.py'`, / offline, and part of the commit gate".
- **`Bindings.xml:2`:** "clicks the plain, hidden WhatGroupTogglePopup button that modules/Frame.lua
  creates at load … Its labels and NS.BINDINGS are set there."
- **The real home:** `modules/FrameBinding.lua:32` `NS.TOGGLE_BUTTON  = "WhatGroupTogglePopup"`, `:37`
  `button:RegisterForClicks("AnyDown")`, `:52` `BINDING_HEADER_WHATGROUP = NS.BRAND_NAME`.
- **The `documentation-§6` census.** Scope: 24 live tracked docs, namely `README.md`, `CLAUDE.md`,
  `DEPENDENCIES.md` and `docs/*.md` minus `docs/test-cases.md`. The frozen stores are excluded, and so is
  `midnight-quirks.md`'s vendored block.
  ```
  $ xargs grep -nE '[A-Za-z_/]+\.(lua|toc|xml|py):[0-9]+' < livedocs.txt | grep -v midnight-quirks.md | wc -l
  11
  ```
  Ten of the eleven hits are Blizzard UI source citations, which are not in-repo. One is in-repo:
  `DEPENDENCIES.md:253` `` `tools/seeds/teleports.py:1` ``.
- **In-repo `path:line` in authored Lua comments.** Scope: tracked authored Lua. There are five hits. All
  five were re-read and resolve:
  - `core/WhatGroup.lua:191` `NS.Print = p`
  - `settings/Slash.lua:264` `Sl = lib:New({`
  - `settings/OptionsSetup.lua:229` `local O = lib:New({`
  - `settings/Panel.lua:43` `local AceGUI = Helpers.AceGUI`
  - `core/DebugLogSetup.lua:162`
  Not filed.
- **`.luacheckrc` comment citations:** `:69` → `tests/run.lua:109` `_G.WHATGROUP_TEST = Kit.expose{` and
  `:122` → `settings/Schema.lua:291` `onChange = function() if WhatGroup.ApplyFrameSize then …`. Both
  resolve.

## §I WG-91

- `modules/FrameLayout.lua:64`: `return W.HeaderButtons(titleBar, {`
- `docs/ARCHITECTURE.md:510`: "**Widgets** (`W.HeaderButtons` for the popup's title-bar marks, and the
  lock mark's `SetArt`, in `modules/FrameLayout.lua`…)"
- Issue #12 (closed, `state:will-not-do`): "LibKa0s-Widgets-1.0: declined — no control in this addon
  wants it".

## §J Compliance citations, checked as written

- **Hooks, events-frames-taint-§9.** The UI source was pinned with `git ls-remote
  https://github.com/Gethe/wow-ui-source refs/heads/live` → `440c243e015489ff216f2f57a92530ee10643c2d`.
  - `wow-ui-source@440c243e:Interface/AddOns/Blizzard_GroupFinder/Mainline/LFGList.lua:3700`:
    `C_LFGList.ApplyToGroup(dialog.resultID, …)`
  - `wow-ui-source@440c243e:Interface/AddOns/Blizzard_UIPanels_Game/Mainline/ItemRef.lua:6`:
    `function SetItemRef(link, text, button, frame)`
  - The hook sites are `core/WhatGroup.lua:85` `hooksecurefunc(C_LFGList, "ApplyToGroup", function(searchResultID, tankOK, healerOK, damageOK)`
    and `:149` `hooksecurefunc("SetItemRef", onDetailsLinkClick)`.
- **The one-way Skin listener.** `modules/FrameSkin.lua:133` `if NS.Skin then NS.Skin.OnLooksChanged(reskin) end`
  registers it, and its gate is `:104` `if NS.IsStoodDown and NS.IsStoodDown() then return end`.
  `libs/LibKa0s/Skin.lua:711` is `function lib:OnLooksChanged(owner, fn)`, and the library defines no
  unregister.
- **Registration helper.** `core/CoreSetup.lua:149` `NS.SafeRegisterEvent = lib.SafeRegisterEvent`, and
  the owed-`Hide` registration uses it at `core/WhatGroup.lua:461`.
- **Launcher.** `core/CoreSetup.lua:39` `NS.BRAND_NAME = "Ka0s WhatGroup"`, used as the label at
  `core/LauncherSetup.lua:132` `label = NS.BRAND_NAME,`. The descriptor's pairs are at `:155-156`,
  `:189-195` and `:200-201`.
- **Slash.** `settings/Slash.lua:260-262` builds `liveVerbs` from `lib.LIVE_VERBS` plus `"profile"`.
  `:56` is the `config` row and `:61` the `skin` row. `:95` is the only `"diagnostics"` row, and `:517`
  reads `if sub == "diagnostics" then`.
- **Close wrapper.** `core/CoreSetup.lua:177` `return lib.MakeCloseButton(parent, onClick, addonName)`,
  with its degraded twin at `:112`. `grep -rn 'MakeCloseButton(' --include='*.lua' . | grep -v /libs/ | grep -v /tests/`
  returns only those two.
- **Skin.** `core/SkinSetup.lua:292-298` passes `PREVIEW = { mode = "test", … }`. `:558` is
  `Skin:RegisterOwner(addonName, {`.
- **Keybindings.** `settings/Panel.lua:334` `Helpers.KeybindingsTab({ bindings = NS.BINDINGS }),` and
  `:344` `defaultsTooltip = Helpers.ResetAllTooltip(Helpers.KEYBINDS_UNCHANGED),`.
- **Frame layering.** `modules/Frame.lua:817` `f:SetFrameStrata(STRATA_POPUP)`. There is no other strata
  or level call in `core modules settings`.
- **Bus.** `grep -rnE '(Send|Register)Message\("Ka0s_' --include='*.lua' . | grep -v /libs/ | grep -v /tests/_kit/`
  is empty, so the rule is not applicable.
- **Clients.** `grep -rnE 'WOW_PROJECT_|GetBuildInfo'` outside `libs/` and `tests/` is empty.
