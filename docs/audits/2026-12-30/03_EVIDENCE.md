# 03 - Evidence (2026-12-30)

Commands ran at `bfaa470` from the repository root. Each `file:line` was re-read when this file was
written, and the quoted text is what the line holds (leading space trimmed).

## A. Mechanical runs

| Check | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 82 files. Excludes `libs/`, frozen docs and `tests/_kit/`; no top-level `ignore`. |
| Suite | `ka0s-bounded lua tests/run.lua` | 1226 passed, 0 failed, 1 skipped, 1227 total. The README badge reads 1226/1226, which leaves the skip out as `testing-§5` asks. |
| Seed tests | `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | Ends "OK: every flag and candidate in 2026-11-15-retail is ruled." |
| Frame budgets | `ka0s-bounded lua tests/perf.lua` | `budget: 15 checks, 0 over (factor 2)` |
| Complexity | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass; 0 warnings, 19224 NLOC, 2602 functions, max CCN 15 |

Complexity drift against the newest record, `20261226-134214` (the 2.2.0 release): 19154 to 19224 NLOC, 2595 to 2602
functions, max CCN 15 both times. Nothing crossed a threshold and no file entered the band.

## B. Censuses

**Over the cap.** Scope: tracked authored Lua, `tests/` in, `libs/` and `tests/_kit/` out.
```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -rn | head -6   (total line left out)
1392 modules/Frame.lua
1267 core/WhatGroup.lua
1144 tests/test_libka0s.lua
1140 tests/test_panel.lua
1111 tests/test_testmode.lua
```
None is over 1500. The hub's `Files over the 1500-line cap` heading is present and says so.

**Line endings.** Scope: every tracked path (1117), `AUDIT.md`'s byte-count check: 0 strays. The
`.gitattributes` body is identical to the canonical client-bound body.

**Vendored payload.** Against the tag root `CLAUDE.md` names, v1.150.0, which is also the newest remote tag:
`diff -r --strip-trailing-cr` lists only pruned files (icons, the one sound folder and the Forever set). No shared file differs.
The test kit diff is empty.

**Re-vendor records.** `AUDIT.md`'s two listings from the store's first bundle: 99 tags vendored, 100 recorded, none
vendored without a record.

**Quirks catalog.** The marked block in `docs/midnight-quirks.md` is stamped v2.153.1 and identical to
`standards/standards/client-quirks.md` (26649 characters each).

**README.** H1 `# WhatGroup (Retail)`, three linked badges, Usage 853 words in `###` sections, `/wg skin` named.

## C. The disabled state, from the code

**What is registered.** Scope: the 28 authored files the TOC loads, comment lines dropped.
```
core/WhatGroup.lua:412: NS.SafeRegisterEvent(self, "GROUP_ROSTER_UPDATE", nil, NS.RejectedEvents)
core/WhatGroup.lua:413: NS.SafeRegisterEvent(self, "LFG_LIST_APPLICATION_STATUS_UPDATED", nil, NS.RejectedEvents)
core/WhatGroup.lua:419: NS.SafeRegisterEvent(self, "PLAYER_REGEN_DISABLED", "OnCombatStateChanged", NS.RejectedEvents)
core/WhatGroup.lua:420: NS.SafeRegisterEvent(self, "PLAYER_REGEN_ENABLED",  "OnCombatStateChanged", NS.RejectedEvents)
core/WhatGroup.lua:140: EventRegistry:RegisterCallback("SetItemRef", function(_, linkArg)
```

**What the stand-down does with it.**
```
core/WhatGroup.lua:453: function NS.StandDown()
core/WhatGroup.lua:455: self:UnregisterEvent("GROUP_ROSTER_UPDATE")
core/WhatGroup.lua:456: self:UnregisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")
core/WhatGroup.lua:457: self:UnregisterEvent("PLAYER_REGEN_DISABLED")
core/WhatGroup.lua:458: self:UnregisterEvent("PLAYER_REGEN_ENABLED")
core/WhatGroup.lua:461: if ADDON_LINK_TYPE and EventRegistry then EventRegistry:UnregisterCallback("SetItemRef", WhatGroup) end
core/WhatGroup.lua:466: self:WipeCapture("addon stood down")
core/WhatGroup.lua:469: if NS.FrameStandDown then NS.FrameStandDown() end
core/WhatGroup.lua:472: if NS.HideSkinPicker then NS.HideSkinPicker() end
```

**The one survivor allowed**, kept only while a protected `Hide` is owed in combat, and dropped first when it fires:
```
core/WhatGroup.lua:478: if InCombatLockdown() and NS.FrameOwesHide and NS.FrameOwesHide() then
core/WhatGroup.lua:479: NS.SafeRegisterEvent(self, "PLAYER_REGEN_ENABLED", "OnDisabledCombatEnded", NS.RejectedEvents)
core/WhatGroup.lua:487: self:UnregisterEvent("PLAYER_REGEN_ENABLED")
```

**One-way hooks gate their bodies.**
```
core/WhatGroup.lua:85: hooksecurefunc(C_LFGList, "ApplyToGroup", function(searchResultID, tankOK, healerOK, damageOK)
core/WhatGroup.lua:928: if NS.IsStoodDown() then
core/WhatGroup.lua:149: hooksecurefunc("SetItemRef", onDetailsLinkClick)
core/WhatGroup.lua:127: if NS.IsStoodDown() then
modules/FrameSkin.lua:156: if NS.Skin then NS.Skin.OnLooksChanged(reskin) end
modules/FrameSkin.lua:127: if NS.IsStoodDown and NS.IsStoodDown() then return end
```

**Timers.** Every feature timer is an AceTimer with a handle, and each is canceled on the stand-down path. There is no `OnUpdate`.
```
core/WhatGroup.lua:1019: self.notifyTimer = self:ScheduleTimer(function()
core/WhatGroup.lua:1056: self:CancelTimer(self.notifyTimer)
modules/Frame.lua:713: cooldownTimer = WhatGroup:ScheduleRepeatingTimer(function()
modules/Frame.lua:581: WhatGroup:CancelTimer(cooldownTimer)
core/SkinSetup.lua:433: loginTimer = a:ScheduleTimer(function()
core/SkinSetup.lua:327: if loginTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(loginTimer) end
core/SkinSetup.lua:394: return a and a.ScheduleTimer and a:ScheduleTimer(fn, delay) or nil
core/SkinSetup.lua:329: if notice then notice.Cancel() end
```

**Frames are gated at the source**, in the popup's show ladder:
```
modules/Frame.lua:253: if NS.IsStoodDown and NS.IsStoodDown() then return false end
```

**One latch.** The *Enable* row's `onChange`, the login path and the profile callbacks all set the same hold:
```
settings/Panel.lua:233: if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, not v) end
core/WhatGroup.lua:550: NS.Lifecycle:Set(NS.HOLD_DISABLED, not (self.db and self.db.profile and self.db.profile.enabled))
```

**The suite, step by step** (`tests/test_disabled.lua`):

| Step | Asserted at |
|---|---|
| 1 baseline not empty | `:160` |
| 2 through the write seam | `:148`, `:192` |
| 3 registration set empty, by name; `-- red under:` | `:181`, `:175` |
| 4 no timer left, notice retry included | `:241`, `:248`, `:272` |
| 5 frames hidden, each route tried again | `:301`, `:309-315` |
| 6 every event fired, reach counted, zero writes, lines and frames; `-- red under:` | `:356`, `:365-367`, `:333` |
| 7 reserved verbs answer; feature verbs refuse on one line | `:398-448`, `:493-502`. **The perf-hold half is missing (WG-94).** |
| 8 launcher and key binding, both holds | `:525-539`, `:556-585` |
| 9 re-enable restores the set, from current state | `:629-630`, `:640-649` |
| 10 the latch, both orders; `-- red under:` | `:666-674`, `:683-690`, `:662` |

`resetall`, `enable` and `disable` while disabled are dispatched in `tests/test_slash.lua:644`, which walks the whole COMMANDS table.

## D. WG-93 and WG-94

```
settings/Slash.lua:273: isEnabled = function() return not NS.IsStoodDown() end,
core/LifecycleSetup.lua:63: function NS.StandDownRefusal()
core/LifecycleSetup.lua:66: if latch:IsHeld(NS.HOLD_DISABLED) then return NS.SlashCommands:DisabledLine() end
core/LifecycleSetup.lua:67: return NS.L["Not available during a performance capture."]
modules/FrameBinding.lua:39: local line = NS.StandDownRefusal()
libs/LibKa0s/Slash.lua:506: local isPerfHeld = field(d.isPerfHeld, "function", nil)
libs/LibKa0s/Slash.lua:892: if isDown then refuse(self:DisabledLine(), cmd, "disabled"); return true end
libs/LibKa0s/Slash.lua:893: if isPerf then refuse(self:PerfHeldLine(), cmd, "perf"); return true end
docs/adoption-declines.md:28: | Slash `isPerfHeld` / `Sl:PerfHeldLine()` (v1.129.0) | Declined | Perf is declined (the row above), so no perf hold is ever taken | 2026-12-08 | `doc...
tests/test_disabled.lua:493: for _, verb in ipairs({ "show", "test on", "test notify", "lock", "unlock" }) do
tests/test_disabled.lua:570: NS.Lifecycle:Hold(NS.HOLD_PERF)
```

`grep -rn isPerfHeld core settings modules` finds nothing.

**Run, on an exported copy of HEAD outside the repository**, with one added case: `NS.Lifecycle:Hold(NS.HOLD_PERF)`,
then each verb.
```
show    => [WG] Ka0s WhatGroup is disabled - enable it with /wg enable
test on => [WG] Ka0s WhatGroup is disabled - enable it with /wg enable
lock    => [WG] Ka0s WhatGroup is disabled - enable it with /wg enable
skin    => [WG] Ka0s WhatGroup is disabled - enable it with /wg enable
enabled = true
```
(Color codes removed, the em dash written as a hyphen.)

## E. WG-95

```
docs/automated-tests/RESULTS.md:152: | 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1144 | **Accepted — newly crossed.** 978 at the 1.5.0 release, **1037 at the 1.6.0 release run `2...
docs/automated-tests/RESULTS.md:153: | 1000–1500 (on notice) | `tests/test_panel.lua` | 1140 | **Accepted — newly crossed.** 960 at `20261104-042405`, 1107 here (+147 over five commits: t...
```
Row 152 ends "so the count stays at 4 of 4. **Still owed** (anti-pattern #53)", and row 153 "so the count stays at 3 of 3.
**Still owed** (anti-pattern #53)". The rule: `performance-§10`, *A disposition is a decision with a shelf life*.

## F. WG-96

```
docs/ARCHITECTURE.md:358: Every `.md` under `docs/` appears in exactly one table below (`documentation-§3`). Frozen and
docs/ARCHITECTURE.md:359: generated directories are named once each and never enumerated per run: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `docs/revendor/`, `d...
```
The rest of line 359 names `docs/superpowers/`, `docs/test-sim/` and `docs/settings-rework/`.
```
$ git ls-files docs/pre-release-checklist
docs/pre-release-checklist/2026-12-26/00_SUMMARY.md
docs/pre-release-checklist/2026-12-26/01_CHECKLIST.md
docs/pre-release-checklist/2026-12-26/02_OWED.md
docs/pre-release-checklist/2026-12-26/03_VERSION.md
docs/pre-release-checklist/2026-12-26/facts.json
$ grep -c pre-release-checklist docs/ARCHITECTURE.md
0
```
```
WowAddonStandards/standards/standards/documentation.md:431: `docs/pre-release-checklist/`, `docs/superpowers/` and `docs/investigations/` are named as directories, once each. A register that grows a row per aud...
```

## G. WG-76 and WG-77

`wc -l docs/ARCHITECTURE.md` gives 437.

```
WhatGroup.toc:78: # LibKa0s-DebugLog :New here runs at file scope (core/DebugLogSetup.lua:162) and the library
core/DebugLogSetup.lua:162: OpenTimer       = function()
core/DebugLogSetup.lua:177: NS.DebugLog = lib:New({
WhatGroup.toc:100: # settings\Panel.lua builds GENERAL_OPTS from NS.BINDINGS at file scope (settings/Panel.lua:332),
settings/Panel.lua:332: --
settings/Panel.lua:373: local GENERAL_OPTS = { keep = true, tabs = {
WhatGroup.toc:120: # file scope and core\CoreSetup.lua:41 publishes it)
core/CoreSetup.lua:41: -- of 2026-12-18). The debug console's title (core/DebugLogSetup.lua) reads it; the brand above stays
core/CoreSetup.lua:45: NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of " .. NS.BRAND_NAME ..
WhatGroup.toc:129: # (settings/OptionsSetup.lua:383), and Panel calls Helpers.MasterControls at file scope
settings/OptionsSetup.lua:383: end
settings/OptionsSetup.lua:402: Settings.Helpers = O
```
The five that resolve: `settings/Schema.lua:29`, `:548`, `settings/Panel.lua:261`, `:152`, and `settings\Slash.lua:146`.

## H. The register and the issue store

`gh issue list --state all`: open #2 (`state:triaged`, `severity:medium`). Closed `state:will-not-do`: #5, #7, #9, #10, #11,
#12, #13, #14, #18, #21, #24. Closed `state:done`: #22. Every issue read carries a state label.

## Checks not run or not applicable

- **In-game checks** were not run. They are the owner's.
- **`forever-quirks`, ForeverDB and Forever seeds:** not applicable, Clients is `Retail`.
- **Coverage and panel-review findings (#141, #145 to #147):** not applicable until their first bundle.
