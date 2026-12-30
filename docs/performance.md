# Performance

**Ka0s WhatGroup brackets nothing, and this page is why.**

This addon claimed the **no-combat-path exemption** (`performance-§12`) until **2026-08-06**, when
the teleport cooldown countdown ticker ended criterion (a). The wiring is **still declined** — now
as a ratified deviation in its own right, on criteria (b) and (c), which the ticker does not touch.
Either way the outcome on disk is the same: it vendors `libs/LibKa0s/` whole — Perf.lua included,
because the folder is copied whole or not at all (library-stack-§7, anti-patterns #48) — and does
**not** wire it: there is no `core/PerfSetup.lua`, no `WhatGroupPerfDB`, no `perf` verb
registration, no suspend/resume contract and no `docs/perf-analysis/`. **`tests/perf.lua` is the one
piece that is now built** — see [Offline scenarios](#offline-scenarios-what-the-addon-actually-costs)
below; none of the argument against the in-game wiring touches it. The `perf`
verb stays **reserved** (slash-commands-§2) so it can never come to mean anything else here; it is
simply not registered.

Both the original exemption and the deviation that replaced it are ratified as rows in
[`ARCHITECTURE.md` → `## Documented deviations`](./ARCHITECTURE.md#documented-deviations). This
page is the answer to *"how much does this addon cost?"* — **one `C_Spell.GetSpellCooldown`, one
formatted string and one `SetText` per second while an open popup is showing a live cooldown, and
nothing else measurable — and here is how we know**.

## Criterion (a) — no combat path: the whole-repo sweep

The evidence, not the claim. Regenerate it with:

```sh
grep -rnE 'RegisterEvent|SetScript\("OnUpdate"|C_Timer|ScheduleRepeatingTimer|ScheduleTimer|hooksecurefunc' \
  core modules settings defaults locales
```

As measured on 2026-12-30 the sweep returns **twenty-eight lines across six files**. Eleven of them are
prose: the pattern names appear inside comments — two in `core/CoreSetup.lua` (around the
`NS.SafeRegisterEvent` binding), eight in `core/WhatGroup.lua` (two in the file header, the `NS.RejectedEvents` note, the
`hooksecurefunc` fallback gate, two in `registerFeatureEvents`' header, `OnApplyToGroup`'s
self-gated body and `_TryFireJoinNotify`) and one in `core/LifecycleSetup.lua` — which describe the hook and timer
discipline rather than doing anything. Three more are the `NS.SafeRegisterEvent` seam itself, which
registers nothing on its own account: in `core/CoreSetup.lua`, the library-absent stub and its
`pcall`ed `RegisterEvent`, and the line that binds the library's. The four `registerFeatureEvents`
rows below are its callers. The other **fourteen are call sites**, and they are the twelve rows below
— the two `C_Timer.After(0, …)` hops share a row, and the skin picker's login timer shares one with
the guard line above it. The rows are in the order the
grep prints them, so the two can be read side by side. A hit that maps onto neither list is the end of
this page's claim.

One subscription the pattern does **not** match is covered in the `SetItemRef` fallback row: the chat
link's `EventRegistry:RegisterCallback("SetItemRef", …)` in `core/WhatGroup.lua`'s
`registerLinkCallback`, which `NS.StandDown` unregisters and `NS.StandUp` re-registers.

Every call site, with the per-hit work:

| Site | What it is | Work while the player is in combat |
|---|---|---|
| `core/SkinSetup.lua`, `NS.MaybeShowSkinNotice` | `a:ScheduleTimer(fn, delay)` (the `schedule` seam handed to LibKa0s `O.SkinNoticeArm`) | **One-shot** 5-second AceTimer retry for the skin notice, armed by the library's `O.SkinNoticeArm` handle (OptionsSkinPickerQueue minor 2, since LibKa0s v1.129.0) only when its `SkinNotice` ask answers `"combat"` and no retry is already waiting. Canceled by the stand-down (`NS.HideSkinPicker` calls `notice.Cancel()`), and a retry that fires stood down does nothing, so a late fire can never reach the record-only write (WHG-2); until 2026-12-08 it was a raw `C_Timer.After` with no handle, and until the v1.129.0 re-vendor this file hand-rolled the retry. Each fire re-asks once; while the player is still in combat that ask answers `"combat"` again and arms the next retry, so the chain lasts at most as long as the fight, and only while a skin notice is still owed. |
| `core/SkinSetup.lua`, `NS.ScheduleSkinPicker` | `a:ScheduleTimer(…, 2)` | **One-shot** AceTimer for the first-run skin picker, armed from `OnEnable` (`NS.ScheduleSkinPicker`); the line above it is its guard, which schedules nothing while a timer is pending. Canceled by the stand-down (`NS.HideSkinPicker`). Not repeating, and nothing runs in combat: a picker due in combat is queued for combat end. |
| `core/WhatGroup.lua`, file scope | `hooksecurefunc(C_LFGList, "ApplyToGroup", …)` | Fires only when the **player clicks Apply** in the LFG browser, which is not a combat action. Stashes one table. |
| `core/WhatGroup.lua`, file scope (the `SetItemRef` fallback) | `hooksecurefunc("SetItemRef", …)` | **Installed only on a degraded client** (`NS.Compat.AddOnLinkType()` nil). There it fires on every **chat-link click**: one type check and one prefix compare, then a return for every link that is not ours. On a current client the line does not run; `EventRegistry:RegisterCallback` in `registerLinkCallback` runs in its place, with the same per-click work, and only for `addon:` link clicks, and it is unregistered while the addon is disabled. |
| `core/WhatGroup.lua`, `registerFeatureEvents` | `RegisterEvent("GROUP_ROSTER_UPDATE")` | The one handler that can fire mid-combat. `IsInGroup()` plus three comparisons; the debug line is suppressed unless the in-group state actually transitioned. On most pulls it fires **zero** times. |
| `core/WhatGroup.lua`, `registerFeatureEvents` | `RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")` | Fires on an LFG application status change — a state the player reaches out of combat. |
| `core/WhatGroup.lua`, `registerFeatureEvents` | `RegisterEvent("PLAYER_REGEN_DISABLED", "OnCombatStateChanged")` | Fires **once per pull**, on the edge into the lockdown. It first asks whether test mode is on: one boolean read when it is off, and when it is on one `hidePopup()`, one chat line and a panel refresh, once. Until the first popup is built `f` is `nil` and the whole handler is one comparison. With a popup built: `visibilityAllows` — one profile read and up to three string compares — and then at most one `Show`, which needs `visibility = inCombat` and a capture still pending. **No `Hide` runs on this edge, and none can.** `f` parents a `SecureActionButtonTemplate` child, so the client refuses `Hide` on it under lockdown; the one `hidePopup()` seam returns `false` rather than calling into that refusal, and the `outOfCombat` gate's hide is honored one edge late, on the row below (`M2-28`). Nothing walks, nothing allocates. |
| `core/WhatGroup.lua`, `registerFeatureEvents` | `RegisterEvent("PLAYER_REGEN_ENABLED", "OnCombatStateChanged")` | The same handler on the other edge, running strictly *after* combat, where both directions are legal — so this is where every deferred hide lands, and where `modules/Frame.lua`'s combat-end queue is drained first (`NS.FrameDrainCombatEnd`: a deferred teleport configure, a deferred first show; two table reads and no allocation when nothing is queued, and `modules/Frame.lua` registers no event of its own): a `Close` the player pressed during the fight, which outranks the gate, or the `outOfCombat` gate's own hide. The same one gate evaluation, then at most one `Hide` **or** one `Show`, the `Show` only when a capture is still pending. Still nothing that walks or allocates. |
| `core/WhatGroup.lua`, `NS.StandDown` | `RegisterEvent("PLAYER_REGEN_ENABLED", "OnDisabledCombatEnded")` | Registered **only** by `StandDown`, and only when the addon is disabled in combat while the popup still owes a protected `Hide` — the one registration `slash-commands-§7` lets a disabled addon keep. `OnDisabledCombatEnded` unregisters it first thing on the one fire, then finishes the stand-down. Fires at most once, strictly *after* combat. |
| `core/WhatGroup.lua`, `WhatGroup:_TryFireJoinNotify` | `self:ScheduleTimer(…)` | **One-shot** AceTimer, armed once per group join, for the notify delay. Not repeating. |
| `modules/Frame.lua`, `applyTeleportNote` | `WhatGroup:ScheduleRepeatingTimer(…, 1)` | **The one repeating timer in the addon**, and the reason criterion (a) no longer holds. Armed only when the popup is **on screen** *and* the dungeon's teleport is on cooldown — the arm sits behind an `f:IsShown()` check and is re-run from the popup's `OnShow`, so it cannot exist against a hidden frame. Canceled from the popup's `OnHide`, from the top of every `ConfigureTeleportButton` run, and by the tick that sees the cooldown reach zero. Per tick: one `C_Spell.GetSpellCooldown` call, one `NS.FormatDuration` string build, and one `SetText`. It can fire during combat — the popup can be open then — so this is the addon's first in-combat repeating work, however small. |
| `settings/OptionsSetup.lua`, `O.EnsureDefaultsButton` and `O.SetRenderer` | `C_Timer.After(0, …)` | Two **next-frame** secure-defer hops in the settings panel build. One-shot, and only ever reached from a settings-panel `OnShow`. |

**Zero `OnUpdate` handlers. One repeating timer** — the cooldown countdown in
`modules/Frame.lua`'s `applyTeleportNote`, added 2026-08-06. Everything else above is one-shot or self-unregistering.
**The skin notice's combat retry is not a second one, and not a combat path** (owner ruling,
2026-11-06). `NS.MaybeShowSkinNotice` in `core/SkinSetup.lua` arms one one-shot at a time, and
re-arms only while the account's skin notice is still pending; each tick is one library call that,
in combat, shows nothing and records nothing. The `performance-§12` disposition below stands
unchanged.
Three *event* handlers are reachable inside or on the edge of a combat window: `GROUP_ROSTER_UPDATE`,
whose body is an `IsInGroup()` and three comparisons, and the two combat-transition registrations
sharing `OnCombatStateChanged`, whose body is one gate evaluation and then at most one `Show` on the
way in, or one `Show` or `Hide` on the way out. The asymmetry is the client's rule and not a choice:
a `Hide` is refused while the lockdown holds, so the entering edge can only ever show and the
leaving edge carries both directions. The combat-transition pair fires **twice per pull** and is the
price of `visibility`'s two combat-dependent values behaving the way their labels say they do; it is named here rather than
waved past, because a handler registered on `PLAYER_REGEN_DISABLED` is by definition combat-path
work.

**Criterion (a) therefore no longer holds, and this page no longer claims it.** The re-check trigger
in the `performance-§12` register row has fired: `performance-§12` names *"the first `OnUpdate`
handler, repeating ticker, or in-combat event handler doing real work"* as re-arming the full wiring
MUST, and the countdown ticker is a repeating ticker whether or not it is gated on a visible window.
The wiring is still declined — now as a **ratified deviation in its own right** rather than as a
qualified exemption, on grounds (b) and (c), which are untouched by the ticker. Both rows are in
[`ARCHITECTURE.md`](./ARCHITECTURE.md) `## Documented deviations`; this page is the evidence they
cite, and the sweep above is what an audit reads first.

## Criteria (b) and (c) — both apply, and (c) is the stronger

- **(b) — every declared bucket would read `0.000` by construction.** The capture protocol opens its
  windows on the player's combat state (`performance-§7`). With no code running in that window there
  is nothing for a bracket to contain, and `performance-§3` is explicit that a bucket no bracket
  meaningfully reaches is *a lie in every report*.
- **(c) — `suspend` would suppress the data the addon exists to record.** WhatGroup is a **capture**
  addon: `OnApplyToGroup` records the group applied to, and the LFG status event carries it forward
  to the invite. Making it inert for a measurement window means an apply or an invite-accept inside
  that window is **never recorded** — so the popup and the chat summary the player installed it for
  silently do not appear. The capture would cost the user the feature, not pause a display.

The long-form reasoning, and the date the user ratified it, are at
[`LIBKA0S-15`](https://github.com/tusharsaxena/WhatGroup/issues/7).

**(c) is an argument about a MEASUREMENT window, not about whether this addon can be made inert.**
Since the stand-down landed (`slash-commands-§7`, [stand-down.md](./stand-down.md)) it very
much can: `core/LifecycleSetup.lua` builds the `LibKa0s-Lifecycle-1.0` latch and `NS.StandDown`
unregisters every event, cancels every timer and takes the popup off screen. The difference is who
asked. A player who unticks *Enable WhatGroup* has asked to stop capturing and is entitled to have
that mean it; a perf harness suspending the addon for thirty seconds has not, and the player loses
the group info they joined for with nothing on screen to explain it. The **`perf` hold is wired on
the same latch anyway** — it is the library's key and the latch is the same latch — so if the
exemption is ever re-examined there is no second teardown path to reconcile, which is the whole
reason `slash-commands-§7` insists the stand-down be built on this seam rather than beside it.

## The re-check trigger

The exemption was **conditional on criterion (a) still being true**, and it fired on 2026-08-06 with
the countdown ticker. What now governs is the re-check trigger on the *replacement* row in
[`ARCHITECTURE.md`](./ARCHITECTURE.md) `## Documented deviations`: the wiring gets wired, not
re-argued, if the ticker stops being window-bounded, if a second repeating timer appears, or if any
repeating work starts running with the popup closed. That last clause was **broken between
2026-08-06 and this page's regeneration** — `applyTeleportNote` armed the ticker before `ShowFrame`
had shown the frame, and the popup's `OnHide` fires only on a transition, so a ticker armed against
a frame that was never shown had no cancel site at all. The arm is now behind `f:IsShown()` with
`OnShow` as its single site, which is what makes the sentence true rather than aspirational. The row
is amended, not retired: the deviation always rested on the invariant, and the repair restores the
invariant. Adding an `OnUpdate` handler, a second ticker,
or an event handler doing more than occasional work in combat means regenerating the sweep above
first.


## Offline scenarios: what the addon actually costs

`tests/perf.lua` (`performance-§9`) measures the paths this page makes claims about. It is
**outside the green gate** — `lua tests/run.lua` never runs it and no commit depends on it — and it
asserts only deterministic quantities: API calls on the addon's own frames, and bytes allocated per
iteration, each isolated by a full collect either side. Timings are printed for orientation and
asserted on nothing.

```sh
lua tests/perf.lua
```

**Measured 2026-09-16, at v1.4.0.** Three consecutive runs produced identical figures in every
column but `ms/iter`. Rows marked *Re-measured* were re-run on the date given and replace their earlier figures.

| Scenario | iters | api/iter | bytes/iter | What it is |
|---|---|---|---|---|
| `cooldownTick` | 2000 | 2.0 | 240.4 | The repeating ticker's own body, armed through the addon and called as the client would call it |
| `formatDurationLong` | 2000 | 0.0 | 34.5 | `NS.FormatDuration` on the `h > 0` branch — what a real teleport cooldown takes |
| `formatDurationShort` | 2000 | 0.0 | 0.8 | The same on the seconds-only branch |
| `combatGateSteady` | 2000 | **0.0** | **0.0** | A combat transition that changes nothing. Asserted at zero |
| `combatGateFlipping` | 2000 | 7.5 | 912.4 | A transition that genuinely flips the popup, on `visibility = inCombat`. Re-measured 2026-12-30; 7.0 -> 7.5 api/iter came with WhatGroup@beef094, which put the popup's shows and hides through the window fade |
| `showFrameRepeat` | 500 | 19.0 | 2936.8 | A group capture arriving: repopulate and show. Re-measured 2026-12-30; 1648.2 -> 2936.8 bytes is the popup's open timer (2026-12-20, below), and 18.0 -> 19.0 api/iter bisected to WhatGroup@2ed2aa5, whose popup Role row adds one `SetText` to every repopulate |
| `applyScale` | 500 | 1.0 | 0.0 | Dragging the scale slider |
| `applyAlpha` | 500 | 1.0 | 0.0 | Dragging the alpha slider |

**What the numbers say.**

- **The ticker is as cheap as this page has been claiming.** Two API calls — one `SetText`, one
  `Show` — and 240 bytes, once per second, only while a popup the player opened is on screen with a
  live cooldown. That was an argument until now; it is a measurement from here on, and a regression
  on it reddens `tests/perf.lua` instead of reaching a player.
- **The combat path costs nothing when nothing changes**, which is the case a player is in for every
  pull where `visibility` is `always`. Zero calls and zero bytes, and that one is **asserted**, not
  merely recorded — the run fails if it ever allocates.
- **A flipping transition is seven or eight calls and does not grow.** The first draft of the harness asserted
  "at most one Show or Hide" and was wrong about the design: a hide edge is `Hide, Hide, SetAlpha`
  (the popup, its secure child, and the alpha restore that settles a lockdown-deferred hide), and a
  show edge re-anchors and repopulates. It measured seven until
  the window fade (2026-12-15) and averages 7.5 since; what is asserted is that it stays
  constant, because a player crosses two edges per pull and a constant cost does not accumulate.
- **A capture arriving dropped from 1872.5 to 1744.5 bytes** when the teleport button's three
  script handlers moved to file scope (2026-09-24, WHATGROUP-R-16): a configure now writes the spell
  onto the button instead of building fresh closures. Its ceiling is pinned as a literal in
  `tests/perf.lua`, so a closure that creeps back trips it.
- **The skin paint stays out of a repopulate.** On 2026-10-31 `showFrameRepeat` read 3712.2 bytes and
  25.0 calls against its 1769-byte ceiling. A commit walk put +1776 bytes and the six extra calls at
  `116b5a8`, which called `S.Text` on every value of every show, and +96 at `7914b8c`, the same path's
  library cost. The library replays what it recorded, so `FrameSkin.Value` now paints only when a
  string's token moves, and the player sees the same colors.
- **Two rises were the mock's, not the addon's.** `tests/wow_mock.lua` built a fresh closure for each
  missed frame method, so the two `EnableMouse` calls added at `27befff` charged +96 bytes to
  `showFrameRepeat` and `combatGateFlipping`. It now keeps one stub per name. That also took out older
  charges of the same kind, which is why both figures sit under their 2026-10-07 values.
- **The slider paths allocate nothing**, which is what makes a drag cheap: they call one setter and
  build no strings.

**Ceilings.** Each scenario's byte ceiling is a literal in `tests/perf.lua`: its measured figure
rounded up, plus 24. A ceiling computed from its own run cannot trip, and `combatGateFlipping` rose
unseen under one, so none is derived now. `showFrameRepeat` also pins its 19 API calls. The margin is
deliberately smaller than the cheapest regression it exists to catch, since one extra table per iteration costs 64 bytes
under this interpreter. Raise one only by re-measuring and saying why. **A rise is the finding.**

**A note on measurement honesty.** Bytes are measured with the API-counting shim **switched off**.
The shim's wrapper takes varargs, and a vararg call allocates under Lua 5.1, so a byte figure taken
with it installed is partly the shim's — it inflated one scenario from 492 to 1080 bytes/iter before
this was fixed. Each scenario therefore runs twice: once counting calls, once measuring allocation.

## Frame budgets (performance-§13)

Since 2026-12-20 `tests/perf.lua` also holds the owner's frame budgets through the kit's
`tests/_kit/perf_budget.lua` (LibKa0s#149): a window's first open 50 ms, a transition or repaint
16 ms, any other frame 16 ms. Wall clock is judged against the budget times the kit's machine factor
(2); the deterministic figures are held strictly to literal ceilings: bytes at the largest of eight
runs plus about 2%, and the counts (client API calls, frames created, AceGUI widgets acquired, report
lines) at the measured figure exactly, with no slack. Each
check prints one `budget:` line and any breach fails the run. They run on a **fresh** instance,
because the scenarios above pre-build the popup and so never measured its one-off build.

**Measured 2026-12-20 at v2.1.0; the bytes and counts re-measured 2026-12-30 at v2.2.0** (default kit profile; WhatGroup is Retail only). `ms` is the
largest iteration on the mock, for orientation; the frame and widget counts carry the client cost.

| Check | Kind | ms | bytes | api | frames | widgets | lines |
|---|---|---|---|---|---|---|---|
| `popupFirstOpen` | open | 1.0-1.8 | 613944 | 134 | 16 | 0 | |
| `popupRepaint` | repaint | 0.1-0.2 | 2367 | 17 | 0 | 0 | |
| `combatGateFlip` | transition | 0.05 | 1431 | 6 | 0 | 0 | |
| `cooldownTickFrame` | frame | 0.02 | 811 | 4 | 0 | 0 | |
| `testModeStart` | transition | 0.2-0.7 | 43018 | 29 | 1 | 0 | |
| `testNotifyStart` | transition | 0.2-0.6 | 49878 | 49 | 1 | 0 | |
| `scaleSliderWrite` | frame | 0.01 | 0 | 1 | 0 | 0 | |
| `generalFirstOpen` | open | 1.4-2.1 | 1052856 | 13 | 7 | 22 | |
| `tabNotifications` | transition | 2.0-2.4 | 1022611 | 1 | 0 | 38 | |
| `tabWindow` | transition | 0.6-0.8 | 256569 | 1 | 0 | 8 | |
| `tabSkin` | transition | 3.0-4.2 | 1283141 | 1 | 0 | 48 | |
| `tabKeybindings` | transition | 0.8-1.2 | 246070 | 5 | 0 | 8 | |
| `tabMasterControls` | transition | 0.3-0.5 | 37176 | 1 | 0 | 0 | |
| `reportList` | frame | 0.3-0.5 | 28559 | 39 | 0 | 0 | 39 |
| `reportDiagnostics` | frame | 2.4-3.2 | 513948 | 139 | 16 | 0 | 50 |

- **What is covered.** The popup, the addon's one window: its first open, a full repaint (a capture
  repopulating it), the combat-gate flip (its only transition: it has no tabs, list, filter or
  history), the cooldown tick, both test-mode starts (the checkbox and `/wg test notify`) and a
  slider write. The General settings page carries one control of this addon's building, the
  Notifications tab's Test notification button (`Helpers.InlineButton`), so its first draw and every
  tab switch are measured. Then the two report verbs that walk SavedVariables, `/wg list` and
  `/wg diagnostics`. Nothing is stepped, and nothing is over budget.
- **One-off frames are not leaks, and a leak cannot hide.** The test strip, the preview strip and
  the debug console are built on the first start or report only; `frames` is the largest single
  iteration. Because the count ceilings carry no slack, a start that leaks one frame reads 2/1 on its
  first iteration and fails the run (the review of PL-R-WhatGroup found the earlier +2% rule had
  rounded these ceilings up to 2, so a leaked frame read 2/2 and passed).
- **What moved by 2026-12-30.** `tabWindow` and `reportList` grew with the *Tool window scale* row
  (LibKa0s v1.148.0), one more widget and one more printed line. `tabMasterControls` fell from 694663
  bytes and 20 widgets to 37176 and none: the library keeps a tab the player leaves (LibKa0s#160,
  [settings-panel.md](./settings-panel.md)), so the click back re-shows the tab the page's first draw
  built. Its ceiling in `tests/perf.lua` was re-pinned on 2026-12-31 to 38000 bytes and no widgets, so
  a rebuilt tab trips it.
- **What moved on 2026-12-31.** The Group line's checkbox (D-1 of `docs/settings/2026-12-30/`) is one more
  widget on the Notifications tab (`tabNotifications` 996011 -> 1022611 bytes, 37 -> 38 widgets) and one
  more line in `/wg list` (`reportList` 27659 -> 28559 bytes, 38 -> 39 calls and lines). Both ceilings
  were re-pinned (options-ui-§29's row in [ARCHITECTURE.md](./ARCHITECTURE.md#documented-deviations)). `reportDiagnostics` gained the captured
  group's `pending role:` line (DC-6 of `docs/debug-coverage/2026-12-30/`); its ceiling moved from 137
  calls and 49 lines to 139 and 50, and its bytes ceiling did not.
- **Bytes move a little between runs** (a few hundred bytes on the tab switches, table-hash order in
  the library's renderer), which the 2% covers. The counts never move between runs.
- **The open timer's own cost is in the popup rows** (PL-R-WhatGroup, 2026-12-20). Every popup open
  runs the console's `D:OpenTimer("popup", "open")` (see below), and the counts are kept with logging
  off, so each open pays its clock and heap reads and its parts whether or not anyone reads them:
  +7 API calls and about 1.3-1.7 KB an open (`popupFirstOpen` 610771 -> 612856 bytes, 127 -> 134
  api; `popupRepaint` 743 -> 2367, 10 -> 17; `testModeStart` 41361 -> 43018, 22 -> 29;
  `testNotifyStart` 48222 -> 49878, 42 -> 49; `showFrameRepeat` 1648.2 -> 2936.8 bytes/iter).
  `reportDiagnostics` gains the timing section's line (48 -> 49 lines, 505270 -> 507268 bytes).
  The ceilings were re-pinned with that history in `tests/perf.lua`.

## The open timer and the in-game read (performance-§13)

The mock cannot say what an open costs in the client, so the client says it. `preparePopup`
(`modules/Frame.lua`) brackets every popup open, from `ShowFrame` (the join notify, the chat link,
`/wg show`, the key binding, the launcher) or from the test-mode start, with LibKa0s-DebugLog-1.0's
`D:OpenTimer("popup", "open")` (DebugLogTiming 1, LibKa0s v1.137.0). With `/wg debug on` each open
writes one `[TIMING]` line: `popup[ (first)]: <ms> ms (build, apply, fill, show) heap <+MB> MB`,
`(over the 50 ms budget)` past the open budget, and `preview`, `test mode` or `declined` (the
visibility gate kept it off screen). `/wg diagnostics` lists the session's opens in its `timing`
section (count, first, last, largest). Smoke: DIAG-35 and DIAG-36 in
[smoke-tests.md](./smoke-tests.md). The popup has no other heavy transition: the combat-gate flip
sets alpha and mouse on about five controls and is measured offline (`combatGateFlip`).

**Not adopted: the library's long-frame watch** (`D:WatchLongFrames`). It is one `OnUpdate`, set
while debug logging is on, that runs every frame whether the popup is open or not. That is repeating
work with the popup closed, the re-check trigger of this addon's `performance-§12` deviation row
([ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations)), so arming it is
the owner's call, not a rollout's. Withdrawn in PL-R-WhatGroup and pinned by
`tests/test_frame_timing.lua`; the sweep above (zero `OnUpdate` handlers) stays true.

## Login, loading screens, combat end and large data (performance-§13, §14)

Checked 2026-12-20 for PL-R-WhatGroup; nothing needed a change.

- **PLAYER_LOGIN (OnEnable).** Registers the feature events, the settings category (library-built
  pages; Blizzard's Settings must be registered at login) and the launcher. The popup is never
  built here (built on the first show); the first-run skin picker waits two seconds on an AceTimer
  (`NS.ScheduleSkinPicker`), and the library holds it in combat.
- **PLAYER_ENTERING_WORLD.** Not registered.
- **PLAYER_REGEN_ENABLED.** Drains the combat-end queue, which holds only work the player asked for
  in the fight (a first popup show the join notify or `/wg show` requested, a teleport configure),
  then one gate evaluation. Nothing is started unasked.
- **Login timers over SavedVariables.** None: the profile migrations run synchronously in
  `OnInitialize` over a small AceDB profile of scalars (0.5 ms offline for the whole login path),
  and no timer walks SavedVariables, so there is nothing to combat-gate.
- **Large data: none.** No LoadOnDemand dependency, no ForeverDB or QuestieDB, so no scheduler
  wish, no `RequestLoad` and no diagnostics load line. `DEPENDENCIES.md` carries the row and
  `tests/run.lua` declares the kit's `test_foreverdb_loads` suite.
- **Search boxes: none** (no window search box, no own clear control), so the library's "x" mark has
  nowhere to go.

## What this page does not excuse

- **The `perf` suite no longer reads `skip`.** It did until 2026-09-16, and the wording here used to
  explain why that skip was not a pass. It now runs eight offline scenarios and reads **`pass`**, so
  the release gate evaluates it like any other suite (`automated-tests-§3`). What is still absent is
  the **in-game** capture: there is no `perf` verb and no `docs/perf-analysis/`, so no bundle here
  will ever carry a dungeon run. See [`testing.md`](./testing.md) and
  [`automated-tests/README.md`](./automated-tests/README.md).
- `docs/complexity.md` is retired; complexity is measured by the runner's `complexity` suite and
  its trend line is [`automated-tests/RESULTS.md`](./automated-tests/RESULTS.md) (`performance-§10`).
