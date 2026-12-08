# WhatGroup review: 2026-12-08: findings

**Verdict: minor issues.** There is one High. It needs a one-step in-client confirmation (S-01) before it is fixed. Nothing here blocks a release, and the gate suites are green.

**Resolved scope:** the whole repository at `de7aac0` on `feat/2026-12-08-collection-sweep` (scope `all`). That means the authored Lua (`core/`, `modules/`, `settings/`, `defaults/`, `locales/`, `tests/` minus `tests/_kit/`), `tools/seeds/`, the TOC, `Bindings.xml`, `README.md`, `CLAUDE.md` and `docs/`. `libs/` and `tests/_kit/` are vendored. I checked them only against their source (vendor sync) and did not review them as this addon's code. The profile detector printed `profile=wow kind=addon`. The roster Clients value is `retail` (`roster_clients.py WhatGroup`), so every Lua run used the default Retail kit profile and no Forever pass applies.

**Standards cross-check:** done against Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**. I read it from the sibling checkout `../WowAddonStandards` at `969d90b`. That tree is clean and its HEAD equals `origin/master` (`git ls-remote`).

## Measurement run

I ran every command fresh today from the repo root, through `~/.claude/dev-copilot/bin/ka0s-bounded` where the overlay requires it. Output went to the session scratchpad and nothing was written into the repo.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: `0 warnings / 0 errors in 79 files` | `ka0s-bounded luacheck .` |
| Headless suite | **pass**: `1149 passed, 0 failed, 1 skipped, 1150 total` (the skip is the declared `diagnostics contract: an addon that opts out ...` case) | `ka0s-bounded lua5.1 tests/run.lua` |
| Test-case inventory | **pass**: fresh `--list` Total **1149**, Skipped 1. Byte-for-byte identical to the committed `docs/test-cases.md` table (`diff` empty). The README badge reads `1149/1149` and agrees | `ka0s-bounded lua5.1 tests/run.lua --list` |
| Offline perf runner | **ran**: cooldownTick 2.0 api / 240.4 B, formatDurationLong 0.0 / 34.5, formatDurationShort 0.0 / 0.8, combatGateSteady **0.0 / 0.0**, combatGateFlipping 7.0 / 912.0, showFrameRepeat 19.0 / 1648.2, applyScale 1.0 / 0.0, applyAlpha 1.0 / 0.0 (per iter) | `ka0s-bounded lua5.1 tests/perf.lua` |
| Complexity (sighted, kit rev 68) | **pass**: 0 warnings, 17588 NLOC / 2388 funcs, avg CCN 1.9, **max 15** (that is `encode@343-373` in `tests/perf.lua`; the worst shipped function is CCN 14, `HudFont@530-539` in `core/SkinSetup.lua`), blind files 0, crashed files 0 | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| Seed contract | **pass**: `Ran 26 tests ... OK`, plus `OK: every flag and candidate in 2026-11-15-retail is ruled.` | `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` |
| `make test` | **not applicable**: there is no root `Makefile` | — |
| Vendor sync | **pass**: `libs/LibKa0s/` against `git archive v1.124.1 LibKa0s` (CR-stripped) has **0 differing files**. There are 214 `Only in <tag>` entries, all pruned icon/sound assets (the consumer's icon subset: 202 files vendored against 6390 at the tag). `tests/_kit/` against `testkit/` at the tag is **identical**. Kit.VERSION is 68 on both sides | `diff -rq --strip-trailing-cr` against a scratch `git archive` of the tag named in `CLAUDE.md` |
| Cross-addon, class 1 (slash) | **clean**: 40 roots across 21 roster addons, no duplicate, no raw `SLASH_*` in any TOC load list. WhatGroup owns `wg` and `whatgroup` | the overlay's two loops, roster derived from `WowAddonStandards/standards/ADDONS.md` (`$# = 21`) |
| Cross-addon, class 2 (minors) | **two lines, a mid-sweep split, not a finding**. 19 addons (WhatGroup included) carry the v1.124.1 set. LootHistory (v1.128.0) and TradeCraft (v1.127.0) carry `Feed:5 ForeverDB:5 Recipes:1` | overlay loop |
| Cross-addon, class 3 (bytes) | **split explained by per-file minors**. Against WhatGroup as reference, LootHistory and TradeCraft differ in 9 files. The two at an unchanged major minor carry bumped per-file minors (`DebugLogDiagnostics.lua` `DIAG_MINOR` 15→16, `WidgetsHeader.lua` `HEADER_MINOR` 3→4), so the newer copy wins deterministically. Nothing was edited in place | `diff -rq --strip-trailing-cr WhatGroup/libs/LibKa0s <a>/libs/LibKa0s` |
| Cross-addon, class 4 (`## Interface:`) | **clean**: Retail slot `120105` everywhere, Forever slot `16001` everywhere. WhatGroup is `retail` with one number and both load-gating lines (`WhatGroup.toc:1-3`) | overlay loop |
| Library rows at `v1.124.1` | 29 majors; per-major minors as in class 2's first line; kit revision 68; 6390 payload files | `git -C LibKa0s show/grep/ls-tree v1.124.1 ...` |

**Committed artifacts that disagree with today's run:**

- `docs/automated-tests/RESULTS.md`: the newest bundle `20261104-042405` measured `a76ac32`, which is **73 commits behind HEAD** (the runner's own line). Its watch list gives `modules/Frame.lua` **1256**, `core/WhatGroup.lua` **1233** and `tests/test_libka0s.lua` **1070**. Today they are **1299 / 1235 / 1117** (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l`, default census scope). That makes the record stale, not non-compliant: it is regenerated at release.
- `docs/test-cases.md` and `docs/performance.md`: **agree** with today's run. Every perf figure in `docs/performance.md:153-160` matches the fresh numbers.

**Reachability vs. coverage:** F-001's path (a title-bar drag in combat) is not covered by any case. The mock does not model `StartMoving` as protected (`tests/wow_mock.lua:398`), which is F-002.

---

## High

### F-001: The popup's title-bar drag calls `f:StartMoving()` in combat with no guard, although `f` parents a secure button `[taint]`

- **Where:** `modules/FrameLayout.lua:122-126`:
  ```lua
  titleBar:SetScript("OnMouseDown", function()
      local pr = WhatGroup.db and WhatGroup.db.profile
      if pr and pr.locked then return end
      f:StartMoving()
  ```
  `modules/FrameLayout.lua:190` parents the teleport button to `f`: `CreateFrame("Button", nil, f, "SecureActionButtonTemplate")`.
- **Problem:** Every other geometry change on `f` is refused under lockdown, because moving `f` moves the protected child:
  - `ApplyFrameSize`, `modules/Frame.lua:104-111`: "resizing the parent moves it -- protected work"
  - `ApplyFrameScale`, `:160-167`: "scaling the parent moves the child"
  - `ResetFramePosition`, `:518-528`: "re-anchoring moves the secure child"
  - `f:Raise()`, `:376`: "Combat-guarded: f parents a secure button"

  The drag is the same act and it has no guard.
- **Impact:** A player who drags the visible popup mid-fight should expect an `ADDON_ACTION_BLOCKED` naming WhatGroup and a popup that does not move. That is the error class this file has already shipped twice, once for `Hide` and once for `Show`.
- **Reachability:** Any player on the default profile (`locked = false`, `visibility = "always"`, `defaults/Profile.lua:27,30`) who presses on the popup's title bar while in combat with the popup on screen. The common case is a join popup auto-shown just before a pull. The soft-hidden state is not affected: the title bar is mouse-dead there (`modules/Frame.lua:337-346`).
- **Evidence status:** **unverified in-client.** The file's own protection model and the mock's (`tests/wow_mock.lua:183-189`, "refuses it on every ANCESTOR of one too") both predict the block. No smoke step drags a *visible* popup in combat: COMBAT-13 (`docs/smoke-tests.md:376`) drags a soft-hidden one, and COMBAT-14 (`:384`) drags only after combat ends. S-01 settles it. If the client permits the move, this drops to Low, and the inconsistency then sits on the other side: the size and scale refusals would be unnecessary.

## Medium

### F-002: The mock models `Show`/`Hide` as protected in combat, but not `StartMoving`, `SetPoint`, `SetSize` or `SetScale` `[tests]`

- **Where:** `tests/wow_mock.lua:398`, `api.StartMoving = function() f.__moving = true; return f end`. Compare `api.Hide`, `:246-252`, which records `mock.blocked`.
- **Problem:** Only the visibility pair records into `mock.blocked`. Any geometry call on a protected ancestor in combat passes silently, so the suite cannot see F-001. It also cannot pin the existing refusals in `ApplyFrameSize`/`ApplyFrameScale`/`ResetFramePosition` against regression, except where a case checks those functions' own early return.
- **Impact:** This is the same blind spot that let the `Hide` and `Show` blocks reach a client "through 559 green cases" (`modules/Frame.lua:405-409`).
- **Reachability:** Only the test inventory. The shipped code is not changed by this finding. `tests/wow_mock.lua` is this addon's own file, not `tests/_kit/`.

### F-003: A `GROUP_ROSTER_UPDATE` while solo wipes every outstanding application capture, not only on a group leave `[correctness]`

- **Where:** `core/WhatGroup.lua:1093-1095`:
  ```lua
  if not inGroup then
      self:WipeCapture()
  end
  ```
  The comments say otherwise: `:1029` reads "Capture-state wipe used by group-leave (GROUP_ROSTER_UPDATE)", and `:152` reads "Cleared on group leave".
- **Problem:** The condition is "not in a group", not "was in a group and is not now". `WipeCapture` (`:1036-1050`) also wipes `capturesByResult` and `pendingApplications`. Since WG-R-07 those have their own end-of-life arm (`APPLICATION_ENDED`, `:1107-1115`). The wipe is also silent, because no `reason` is passed and the `[Roster]` line at `:1083` only logs when `pendingInfo` is set.
- **Impact:** If the client raises a roster tick between apply and `inviteaccepted`, the queued capture is lost. The accept then falls back to the fresh re-read alone (`:1201-1211`). That read survives for the title, but the offered roles (`appliedRoles`, the Role row's last fallback, `core/Labels.lua:66-70`) and the apply-time `mapID` fallback are gone, so the Role row can go absent and the teleport row can drop. No debug line explains it.
- **Reachability:** A solo player whose client raises `GROUP_ROSTER_UPDATE` while ungrouped during an outstanding application. Zoning (hearth or portal while waiting) is the likely trigger. It is **unverified here** whether the client raises the event in that state. No case covers it: the roster cases at `tests/test_lifecycle.lua:327-389` exercise only grouped ticks and in→out transitions.

### F-004: The one-time skin notice polls every 5 s through a raw `C_Timer.After` for the whole of combat, beside a combat-end queue that already replays it `[design]` `[perf]`

- **Where:** `core/SkinSetup.lua:400-405`:
  ```lua
  if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
      noticeWaiting = true
      _G.C_Timer.After(NOTICE_RETRY, function()
          noticeWaiting = false
          NS.MaybeShowSkinNotice()
  ```
  The retry re-arms itself while `why == "combat"`.
- **Problem:** The same in-combat call falls through to `pickerFirstRun`, which queues `"skinPicker"` on `NS.FrameQueueForCombatEnd` (`core/SkinSetup.lua:357-366`). The drain at `PLAYER_REGEN_ENABLED` already re-asks the wrapper, notice first. So the poll is a second deferral mechanism for the same event. It is a delayed timer outside AceTimer, which `core/WhatGroup.lua:994` (WG-17, library-stack-§1) treats as the addon's timer lib, keeping raw `C_Timer` only for next-frame secure hops. And `NS.StandDown` cannot cancel it: it re-checks the latch only when it fires (anti-patterns #85, "every timer canceled").
- **Impact:** One closure plus one `MaybeShowSkinNotice` call every 5 s for the length of a fight. A disabled addon keeps a live timer until the next tick.
- **Reachability:** A player whose skin notice is still unclaimed this account (once per `SKIN_NOTICE_VERSION`) and who logs in, `/reload`s or switches profile in combat.

## Low

### F-005: A complexity comment states a ceiling the handler no longer sits at `[naming]`

- **Where:** `core/WhatGroup.lua:1117-1118`, "The handler is the file's most complex function and sits at the CCN 15 ceiling".
- **Problem:** Today's sighted run measures `WhatGroup.LFG_LIST_APPLICATION_STATUS_UPDATED@1167-1235` at **CCN 13**, tied with `WhatGroup.ShowNotification@852-888` and `reloadProfile@246-292`.
- **Impact:** A reader budgeting the next arm believes there is no headroom.
- **Reachability:** A comment; no runtime effect.

### F-006: `docs/frame.md` says the soft-hidden title bar still drags; the code and COMBAT-13 say it is mouse-dead `[docs]`

- **Where:** `docs/frame.md:159`, "until the lockdown lifts the title bar still drags and the teleport button still takes a click".
- **Problem:** `modules/Frame.lua:328-339,346` (`setControlsMouse(false)` on the soft hide, WHA-Z01) and `docs/smoke-tests.md:376-377` ("drag where its title bar was → nothing moves") say otherwise. The same file's `:19` states it correctly.
- **Impact:** The doc contradicts itself on the residual the deviation register records.
- **Reachability:** Doc text; no runtime effect.

### F-007: User-facing English literals bypass `NS.L` on live slash paths `[locale]`

- **Where:** I collected these with `git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -nE 'NS\.Print\("|Print\("[A-Za-z|]' | grep -v 'L\['`. Scope: shipped authored Lua, `tests/` excluded because it prints nothing to a player. The command returns 16 lines.
  - Live library path: `settings/Slash.lua:379-381` (`/wg test` usage), `:399` (`"Settings panel is not available."`), `:477-479` (`/wg reset` help), `:515` (`"Debug console not ready yet"`), `:524-526` (`/wg debug` usage), and `core/DebugLogSetup.lua:109` (`"debug logging " .. ON/OFF`).
  - The remaining 5 hits (`settings/Slash.lua:184,189,191,219`) are the LibKa0s-absent fallback dispatcher.
- **Problem:** localization-§1's routing SHOULD. The help and usage lines are whole sentences, which localization-§1 says to route with placeholders.
- **Impact:** These would be the untranslated lines if a locale were added. Today only `enUS.lua` ships.
- **Reachability:** Any player who mistypes `/wg test`, `/wg debug` or bare `/wg reset`. The enUS output is correct.

### F-008: The `/wg test notify` preview's Role row shows the player's live assigned role, not the sample's `[ux]`

- **Where:** `core/Labels.lua:67`, `local token = NS.Compat.AssignedRole() or NS.Compat.RoleToken(info.role)`. The sample's role is `core/TestPreview.lua:69`, `role = "DAMAGER"`.
- **Problem:** The live group's role outranks the record being rendered, preview included.
- **Impact:** While grouped as a tank, the preview reads Tank. Solo it reads Damage. The sample's output depends on session state that README:56 does not mention.
- **Reachability:** Any player who runs `/wg test notify` or ticks Test mode while in a group with an assigned role.

### F-009: `NS.Windows.Restore` trusts the stored point's shape, and a raise there strands a half-built popup `[error-handling]`

- **Where:** `core/Util.lua:81`, `frame:SetPoint(saved.point, UIParent, saved.relPoint, saved.x, saved.y)`, called from `buildFrame` at `modules/Frame.lua:829` after `f` is assigned (`:814`).
- **Problem:** A non-anchor `point` string raises inside `buildFrame`. `f` is already set, so every later `buildFrame()` returns early (`:812`) with `fields` nil. Each subsequent show then raises in `PopulateFields`.
- **Impact:** A session-long error on every popup open.
- **Reachability:** Only a player whose `WhatGroupDB.global.windows.popup` was hand-edited or corrupted. `Save` writes only `GetPoint`'s own answer (`core/Util.lua` `PointOf`).

### F-010: `/wg debug diagnostics` works but the help row does not name it `[ux]`

- **Where:** The help row is `settings/Slash.lua:89` ("Open/close the debug window — `/wg debug on|off` toggles logging"). The sub-verb is handled at `:517`, `if sub == "diagnostics" then`.
- **Problem:** The verb is discoverable only from the usage block a wrong argument prints. `/wg diagnostics` (`:95`) is the documented route.
- **Impact:** Two spellings for one action, one of them hidden.
- **Reachability:** Any player reading `/wg help`. There is no functional effect.

---

**Upstream findings:** none. The vendored payload matches `v1.124.1` exactly, and nothing reviewed traced a defect into `libs/` or `tests/_kit/`.

**Non-findings recorded:**
- The disabled-state conformance suite: `tests/test_disabled.lua` walks slash-commands-§7's steps with `-- red under:` notes on steps 3, 4, 5, 6, 7, 8, 9 and 10, and asserts on the mock's registration set by count and name (`:155-166`).
- The bracket/bucket check does not apply: the addon declines Perf (`core/LifecycleSetup.lua:10`).
- `Bindings.xml` is asserted by the kit (`tests/test_keybinds.lua:107`, `T.assertBindingsXml`).

None of these findings is an adoption decline. Per the owner's standing instruction, those are collated in the docs rather than filed, and this run produced none.
