# Capture pipeline

The path from "player clicks Apply" to "popup shows after the join". Every step lives in `WhatGroup.lua`.

## What the pipeline solves

The Premade Group Finder is a multi-step state machine spanning at least four LFG events between an apply and a join:

```
ApplyToGroup → "applied" → "invited" → "inviteaccepted" → GROUP_ROSTER_UPDATE
```

WhatGroup needs to associate the group-info table read at apply time with the player's eventual group join. The complications:

- The `searchResultID` is known at apply time but the `appID` (which the LFG events use) isn't assigned until `applied` fires.
- A player can have multiple applications in flight at once. Captures are held by `searchResultID` and pair up to an `appID` through `C_LFGList.GetApplicationInfo`, not by arrival order.
- The user might not actually accept the invite (decline / time out). Captures should be discarded if the invite is never accepted.
- The user might leave a group and then join another. State must be cleared on group-leave so the next join's notification reflects the right capture.

## State

Four module-locals in `WhatGroup.lua` plus two fields on the addon table:

| State | Shape | Lifetime |
|---|---|---|
| `capturesByResult` | `{ [searchResultID] = capture }` | session; entries move to `pendingApplications` on `applied` and are dropped on a decline or cancel; wiped on the group-leave edge (via `WipeCapture`), master-switch off-flip, or after `inviteaccepted`; a solo roster tick that is not a leave leaves it alone |
| `pendingApplications` | `{ [appID] = capture }` | session; the entry is dropped on a decline or cancel; wiped on the group-leave edge (via `WipeCapture`), master-switch off-flip, or after `inviteaccepted`; a solo roster tick that is not a leave leaves it alone |
| `wasInGroup` | bool | session; tracks `IsInGroup()`, seeded in `OnEnable` |
| `notifiedFor` | the `pendingInfo` table reference that already triggered notify+popup | session; cleared on `inviteaccepted` (new pendingInfo) and on group-leave / master-switch off-flip |
| `self.notifyTimer` | AceTimer handle (or nil) | session; the scheduled one-shot notify; `WipeCapture` `CancelTimer`s it so a scheduled callback can't fire after the capture is gone |
| `WhatGroup.pendingInfo` | single capture table (the active one) | session; cleared on group-leave / master-switch off-flip, and by any roster tick while solo |

None of these are persisted — capture state is recomputed from live LFG events every session. `WhatGroup:WipeCapture()` is the consolidated reset: it nils `pendingInfo`, nils `notifiedFor`, `self:CancelTimer(self.notifyTimer)`s any in-flight notify (AceTimer-3.0, WG-17), and wipes both capture tables. Both the `GROUP_ROSTER_UPDATE` leave edge (in a group on the previous tick, out of one now) and the `enabled` schema row's `onChange` (when flipped to `false`) route through it. A roster tick while already solo is not a leave: it runs only the first half (`clearAccepted`: `pendingInfo`, `notifiedFor`, the notify timer) and leaves the outstanding applications in both tables to their own end of life, a decline, a cancel or `inviteaccepted` (WHG-3). Before 2026-12-08 every ungrouped tick ran the whole wipe, so a zone change or hearth during an outstanding application dropped its capture.

## Flow

```
Player clicks Apply
        │
        ▼
hooksecurefunc on C_LFGList.ApplyToGroup ─► OnApplyToGroup(searchResultID, tankOK, healerOK, damageOK)
                                          ├─ db.profile.enabled gate (early-return if false)
                                          ├─ CaptureGroupInfo(searchResultID)
                                          │    ├─ C_LFGList.GetSearchResultInfo
                                          │    └─ C_LFGList.GetActivityInfoTable (first activityID)
                                          ├─ captured.appliedRoles = { tank, healer, damage }   offered roles
                                          └─ capturesByResult[searchResultID] = captured
        │
        ▼
LFG_LIST_APPLICATION_STATUS_UPDATED  status = "applied"   appID assigned
        ├─ resultID = ResolveSearchResultID(appID)   C_LFGList.GetApplicationInfo
        ├─ capture  = capturesByResult[resultID]     (removed from that table)
        └─ pendingApplications[appID] = capture
        │
        ▼
LFG_LIST_APPLICATION_STATUS_UPDATED  status = "declined" / "declined_full" /
        │                                     "declined_delisted" / "cancelled" /
        │                                     "timedout" / "invitedeclined" / "failed"
        └─ both tables drop this application's capture (it may still be under
           its search-result id if "applied" never arrived)
        │
        ▼
LFG_LIST_APPLICATION_STATUS_UPDATED  status = "invited"   waits for accept
        └─ pendingApplications[appID].role = ResolveSearchResultID(appID)'s role, when it has one
        │
        ▼
LFG_LIST_APPLICATION_STATUS_UPDATED  status = "inviteaccepted"
        ├─ fresh = CaptureGroupInfoFromApplication(appID)   re-fetch fresh from LFG API (+ its role)
        ├─ final = fresh ?? pendingApplications[appID]       (the mapID preference)
        ├─ final.role = fresh.role ?? queued.role; final.appliedRoles ??= queued.appliedRoles
        ├─ WhatGroup.pendingInfo = final
        ├─ notifiedFor = nil                       new pendingInfo → eligible to fire
        ├─ wipe(capturesByResult) + wipe(pendingApplications)
        └─ _TryFireJoinNotify("inviteaccepted")
        │
        ▼
GROUP_ROSTER_UPDATE  (transition: inGroup ∧ ¬wasInGroup)
        ├─ _TryFireJoinNotify("ROSTER transition")
        └─ wasInGroup = inGroup

  _TryFireJoinNotify(reason):
        ├─ skip if pendingInfo is nil
        ├─ skip if notifiedFor == pendingInfo (already fired for this join)
        ├─ skip if not IsInGroup()
        ├─ notifiedFor = pendingInfo
        ├─ capturedInfo = pendingInfo
        ├─ CancelTimer(self.notifyTimer)   if one is already pending
        └─ self.notifyTimer = self:ScheduleTimer(function()   (AceTimer-3.0)
              ├─ self.notifyTimer = nil
              ├─ bail if pendingInfo ~= capturedInfo   (replaced by a newer apply)
              ├─ ShowNotification()                always (gated internally on notify.enabled)
              └─ if frame.autoShow then ShowFrame() end
           end, notify.delay)
        │
        ▼
GROUP_ROSTER_UPDATE  wasInGroup ∧ ¬inGroup   (the leave edge)
        └─ self:WipeCapture()
              ├─ clearAccepted(): pendingInfo = nil, notifiedFor = nil,
              │                   CancelTimer(self.notifyTimer)   (cancels any in-flight notify timer)
              └─ wipe(capturesByResult) + wipe(pendingApplications)

GROUP_ROSTER_UPDATE  ¬wasInGroup ∧ ¬inGroup   (a solo tick: zoning, a hearth)
        └─ clearAccepted()   (outstanding applications kept, WHG-3)

  Master-switch off-flip (enabled.onChange with v=false):
        └─ self:WipeCapture()   (same reset)
```

## Why a table keyed by `searchResultID`, not a single slot or a queue

A player can have multiple applications in flight before any of them resolve, so one slot cannot hold them.

It used to be a FIFO, on the reasoning that the LFG API fires `applied` in apply-order: each `applied` popped the head and paired it with the freshly-assigned `appID`. That reasoning is not sound. Apply-order is the client's; the order the server acknowledges applications in is the server's, and nothing enforces that they agree. With two applications outstanding and the acknowledgments arriving out of order, each capture is paired with the *other* application's id, and the popup then names the wrong group.

The join that actually exists is `C_LFGList.GetApplicationInfo(appID)`, whose first return is the search-result id the application was made against. So the capture is filed under the `searchResultID` the apply hook already has, and `applied` resolves its `appID` through that bridge to find it. Order stops mattering. `WhatGroup:ResolveSearchResultID(appID)` is the one implementation of the hop, shared with `CaptureGroupInfoFromApplication` (F-004).

A capture that never receives an `applied` event is no longer displaced by later applies, so the decline and cancel statuses clear it explicitly; anything left after that is wiped on group-leave.

## The signed-up role (WhatGroup#1)

The Role row on the popup and in chat shows the role the player joined as, through
`WhatGroup.Labels.GetRoleLabel(info)`, from the most authoritative source available:

1. **Assigned.** `NS.Compat.AssignedRole()`, which wraps `UnitGroupRolesAssigned("player")` and answers
   nil for `"NONE"` or a missing API. Read when the row is drawn, so it is the leader's current call.
2. **The application's role.** `ResolveSearchResultID(appID)` returns it as its second value:
   `C_LFGList.GetApplicationInfo`'s 5th multi-return (`id, appStatus, pendingStatus, appDuration,
   role`) or `res.role` in the table shape. It is read at `invited` (stamped onto the paired capture)
   and again at `inviteaccepted` (on the fresh capture); the fresh read wins only when it has a role.
3. **The roles offered.** The apply hook's three flags, kept as `captured.appliedRoles = { tank,
   healer, damage }` (plain booleans; a flag that is not a real `true` reads as not offered), shown
   joined with `" / "`.

Each token is shown as Blizzard's localized `TANK` / `HEALER` / `DAMAGER` with the tiny role icon
(`NS.Compat.RoleIconMarkup`, `CreateAtlasMarkup` on `roleicon-tiny-tank` / `-healer` / `-dps`).
Nothing known is `""`: the popup draws the dim em-dash and the chat row is omitted.

**Secret-safe.** A client value is only ever passed to `type()` and `NS.SafeToString` before it is
used: `NS.Compat.RoleToken(v)` keeps `v` only when it is a string whose safe rendering is one of
the three tokens, so a secret value is never compared or used as a key.

**Unverified position.** Blizzard does not document where the role sits in `GetApplicationInfo`'s
returns; the 5th is current FrameXML usage. The assigned role and the offered roles cover a client
where it moves, and `/wg diagnostics` prints `role=<5th return>` beside each client application so it
can be checked in game.

The apply hook's client signature is `C_LFGList.ApplyToGroup(searchResultID, tankOK, healerOK,
damageOK, comment)`. The closure reads the first four; the applicant note is dropped.

## Why we re-capture at `inviteaccepted`

`CaptureGroupInfo` is called once at apply time, but `C_LFGList.GetActivityInfoTable` can return nil or partial data at that point — keystone groups in particular sometimes don't have their activity-info table fully populated until the invite is on the way. That makes `mapID`, `fullName`, `shortName`, and the `isMythicPlus` / `isCurrentRaid` flags silently default to nil/empty, which surfaces as "popup shows the group title and leader but the teleport icon is missing."

To make the activity-derived fields reliable, the `inviteaccepted` branch re-captures via `CaptureGroupInfoFromApplication(appID)`. The event hands us an *application* id, but `CaptureGroupInfo` wants a *searchResultID*, so that wrapper resolves one to the other through `C_LFGList.GetApplicationInfo(appID)` — whose first return is the search-result id the application was made against — and feeds the result into `CaptureGroupInfo`. By that point the activity table is reliably populated.

Historically the appID was passed straight to `GetSearchResultInfo`, which works only because for the player's own application `appID == searchResultID`. That equality is undocumented and could be decoupled by any patch, so the documented `GetApplicationInfo` hop is now the primary path (F-004). The old behavior survives as the fallback: if `GetApplicationInfo` is absent, raises, or yields no id, the wrapper passes the `appID` through unchanged and logs a `[Capture]` line saying so, so capture degrades rather than going dark. The queued capture from `pendingApplications` becomes the safety-net fallback only used if the fresh re-capture itself returns nil.

The merge isn't a flat "fresh wins" — it picks the more-complete capture:

```lua
local queued = pendingApplications[appID]
local fresh  = self:CaptureGroupInfoFromApplication(appID)
local final
if     fresh  and fresh.mapID  then final = fresh        -- fresh is most current AND has the field that drives the teleport icon
elseif queued and queued.mapID then final = queued       -- fresh re-capture missed mapID; queued had it
elseif fresh                   then final = fresh        -- neither has mapID — take whichever exists
elseif queued                  then final = queued
end
self.pendingInfo = final
```

`mapID` is the discriminator because (a) it drives the teleport icon, the most visible failure mode, and (b) it's the field most prone to upstream flakiness — the rest of the activity-info table tends to be present when `mapID` is, so picking on `mapID` correlates well with "this capture is healthy."

## Why the dual-path trigger via `_TryFireJoinNotify`

`GROUP_ROSTER_UPDATE` fires for every roster change once you're in a group — members joining, leaving, going offline. We only want to fire the notification on the not-in-group → in-group transition. `wasInGroup` is seeded in `OnEnable` from `IsInGroup()` (so reloading mid-group doesn't re-trigger) and updated on every `GROUP_ROSTER_UPDATE`. The transition that interests us is `inGroup ∧ ¬wasInGroup`.

But the transition alone isn't enough as the trigger gate. In retail, the order of `GROUP_ROSTER_UPDATE` and `LFG_LIST_APPLICATION_STATUS_UPDATED` (`inviteaccepted`) at join time isn't deterministic — `GROUP_ROSTER_UPDATE` often arrives before `inviteaccepted` lands and sets `pendingInfo`. The old "fire on roster transition only when `pendingInfo` is non-nil" gate would silently miss in that order: by the time `pendingInfo` got set, the transition had already passed.

`WhatGroup:_TryFireJoinNotify(reason)` is the single entry point that schedules `ShowNotification` + `ShowFrame`. It's called from BOTH event paths:

- The `GROUP_ROSTER_UPDATE` not-in → in transition (covers the case where `pendingInfo` was already set when the transition arrived).
- The `LFG_LIST_APPLICATION_STATUS_UPDATED` `inviteaccepted` handler, after `pendingInfo` is assigned (covers the reverse ordering).

The function gates on three conditions: `pendingInfo` set, `IsInGroup()` true, and `notifiedFor ~= pendingInfo`. The `notifiedFor` flag — assigned to the current `pendingInfo` reference once we schedule notify — prevents double-firing when both paths catch the same join. It's cleared in two places: when `inviteaccepted` assigns a new `pendingInfo` (so the next join can fire), and on group-leave when state is wiped.

## The details link: Blizzard's `addon` link type, heard through `EventRegistry`

The notification's last line is a clickable green hyperlink:

```
|cff00FF7F|Haddon:WhatGroup:show|h[Click here to view details]|h|r
```

`addon` is Blizzard's own link type for addon chat links (`LinkTypes.AddOn`,
`Blizzard_SharedXML/LinkUtil.lua:4`). A chat-link click calls the global
`SetItemRef(link, text, button, frame)` (`Blizzard_UIPanels_Game/Mainline/ItemRef.lua:6-27`),
and the first thing it does is `LinkUtil.ProcessLink(link, text, { button, frame })`, which looks up
the handler registered for the link's type. For `addon` that handler is Blizzard's
(`Blizzard_UIPanels_Game/Shared/ItemRefHandlersShared.lua:278-281` at tag 12.1.0, `:265-268` at
12.0.7):

```lua
LinkUtil.RegisterLinkHandler(LinkTypes.AddOn, function(link, text, linkData, contextData)
	-- local links only
	EventRegistry:TriggerEvent("SetItemRef", link, text, contextData.button, contextData.frame);
end);
```

It returns nil, which `ProcessLink` counts as `Handled` (`LinkUtil.lua:175-192`), so `SetItemRef`
returns before its fallthrough. The addon subscribes to that event at file load
(`core/WhatGroup.lua`):

```lua
EventRegistry:RegisterCallback("SetItemRef", function(_, linkArg)
    onDetailsLinkClick(linkArg)   -- plain prefix test for "addon:WhatGroup:", then OnSetItemRef()
end, WhatGroup)
```

The registry calls a function callback as `func(owner, link, text, button, frame)` through
`securecallfunction` (`Blizzard_SharedXMLBase/CallbackRegistry.lua:209-213`). The event carries
every `addon:` link click from every addon, so the prefix test is what makes a click ours. It is
`addon:WhatGroup:`, trailing colon included, compared as a plain prefix, so another addon's
`addon:WhatGroupSomething:` link does not match. The owner is the addon object. The registry keeps
one callback per (event, owner) (`CallbackRegistry.lua:128-130`), so a second registration would
replace the first, not stack.

### Why the old unregistered link and `SetItemRef` post-hook went

Until 2026-09-12 the link was `|HWhatGroup:show|h`, an **unregistered** type, and the click was
caught by `hooksecurefunc("SetItemRef", …)`. For an unregistered type `ProcessLink` answers
`Unhandled`, and `SetItemRef` falls through. A plain click goes to
`ShowUIPanel(ItemRefTooltip); ItemRefTooltip:ItemRefSetHyperlink(link)` with a link the tooltip has
no use for. A modified click goes to `HandleModifiedItemClick(GetFixedLink(text))`. A post-hook runs
only once that body returns. On a real group join (open world, idle, 12.1.0) the link did nothing
when clicked: no popup and no stale-link hint, so `OnSetItemRef` never ran. A later `/wg test` link
worked. The UI state that stopped the fallthrough that time was not reproduced. What is certain is
that the old route put Blizzard's fallthrough between the click and the addon, and the `addon`
type takes it out. This page used to say Blizzard's `SetItemRef` "silently returns for unknown
prefixes". The 12.x body does not do that.

The headless harness now clicks through a transcription of Blizzard's `SetItemRef`
(`tests/wow_mock.lua`, fidelity note 7), using the link the notification printed. The old cases
fired the recorded post-hook by hand, which skipped Blizzard's body, and the body is the part of the
click that failed.

### The degraded client

`NS.Compat.AddOnLinkType()` answers `LinkTypes.AddOn` only when `LinkTypes.AddOn` and
`EventRegistry.RegisterCallback` both exist ([compat-layer.md](./compat-layer.md)). When it answers
nil, the addon keeps the old `WhatGroup:show` link and the `hooksecurefunc("SetItemRef", …)`
post-hook. That is the only click route such a client has, and it carries the fallthrough above.

### What the click hands us

Both closures take **only the link**, and the handler takes nothing. The client
also passes the link text, the mouse button and the chat frame; a closure that
declares fewer parameters simply drops them, and none of the three was ever
read here. By the time control reaches `OnSetItemRef` the prefix test has
already answered the only question the arguments could — is this click ours —
and there is exactly one details link to answer it about, so there is no
sub-prefix left to branch on. The signatures carried those names unread until
`M4c-04`, where removing the top-level `ignore` from `.luacheckrc` finally
reported them.

```lua
function WhatGroup:OnSetItemRef()
    if not self.pendingInfo then
        -- Stale link from a previous session — the chat scrollback
        -- survives /reload but pendingInfo doesn't. Print a hint
        -- instead of opening a "No data" popup.
        p("Group info no longer available — captures clear on group-leave or /reload. Use /wg test to preview.")
        return
    end
    self:ShowFrame()
end
```

The `pendingInfo == nil` guard sits ahead of `ShowFrame` because `pendingInfo` is session-only — it's wiped on group-leave (in `GROUP_ROSTER_UPDATE`) and absent after a `/reload`, but the chat link itself persists in scrollback. Without the guard, clicking a link from a previous session opens an empty popup with `No data` in every value field, which reads as broken rather than "your previous capture has expired."

### Why not `RawHook`

An earlier version used `AceHook:RawHook("SetItemRef", "OnSetItemRef", true)` to short-circuit on our prefix. That works visually but replaces the global `SetItemRef` with a non-secure wrapper. The replacement leaves a taint trace that surfaces much later — when the player presses the GameMenu's **Logout** button, Blizzard's secure-execute chain (which calls `Logout()` from `Blizzard_GameMenu/Shared/GameMenuFrame.lua:69` inside a wrapper named `callback()`) detects the taint and fires `ADDON_ACTION_FORBIDDEN ... 'callback()'` attributed to WhatGroup. Switching to `hooksecurefunc` (which leaves the global function in place and just chains a callback after) eliminates the taint with no visible behavioral change.

See [midnight-quirks.md](./midnight-quirks.md#hook-discipline) for the rules on when each hook type is appropriate.

## Captured info

`CaptureGroupInfo(searchResultID)` returns a table with the following fields. Defaults are filled in for every field so downstream consumers (`ShowNotification`, the popup `PopulateFields`) can read without nil checks.

| Field | Source | Default |
|---|---|---|
| `title` | `info.name` | `"Unknown"` |
| `leaderName` | `info.leaderName` | `"Unknown"` |
| `numMembers` | `info.numMembers` | `0` |
| `voiceChat` | `info.voiceChat` | `""` |
| `generalPlaystyle` | `info.generalPlaystyle` (current API) → `info.playstyle` (legacy fallback) | `0` (= `Enum.LFGEntryGeneralPlaystyle.None` → `""` via `WhatGroup.Labels.PLAYSTYLE`) |
| `playstyleString` | `info.playstyleString` (server-rendered, localized) | `""` (consumers fall back to `WhatGroup.Labels.PLAYSTYLE[generalPlaystyle]`) |
| `playstyle` | alias for `generalPlaystyle` | mirrors `generalPlaystyle` |
| `age` | `info.age` | `0` |
| `activityIDs` | `info.activityIDs` | `{}` |
| `activityID` | `activityIDs[1]` | `nil` |
| `fullName` | `actInfo.fullName or actInfo.activityName` | `""` |
| `activityName` | `actInfo.activityName` | `""` |
| `shortName` | `actInfo.shortName` | (only set when `actInfo` is non-nil; absent otherwise) |
| `maxNumPlayers` | `actInfo.maxNumPlayers` | `0` |
| `isMythicPlus` | `actInfo.isMythicPlusActivity` | `false` |
| `isCurrentRaid` | `actInfo.isCurrentRaidActivity` | `false` |
| `isHeroicRaid` | `actInfo.isHeroicRaidActivity` | `false` |
| `categoryID` | `actInfo.categoryID` | `0` |
| `mapID` | `actInfo.mapID` (the dungeon's instance map ID — stable across seasons; the key used by `WhatGroup.TeleportSpells`) | `nil` |
| `appliedRoles` | the apply hook's `tankOK` / `healerOK` / `damageOK`, set by `OnApplyToGroup` rather than `CaptureGroupInfo` | absent on a capture the hook did not take (the `inviteaccepted` re-fetch carries it over from the queued capture) |
| `role` | `GetApplicationInfo`'s role, set at `invited` and by `CaptureGroupInfoFromApplication` | absent until an application role is read |

The activity-derived fields are only populated when `C_LFGList.GetActivityInfoTable(firstActivityID)` returns a non-nil table. If the activity table is missing the fields stay at their defaults — the popup and notification still render, just with placeholder values.

`WhatGroup.Labels.GetGroupTypeLabel(info)` (defined in `core/Labels.lua`) derives a human-readable type from these fields: Mythic+ wins, then Raid (Current), Heroic Raid, PvP (`categoryID == 2`), Dungeon (`categoryID == 1`), Raid (`maxNumPlayers >= 10`), Dungeon (`maxNumPlayers > 0`), or "Group" as the final fallback. The popup's `PopulateFields` and the chat `ShowNotification` both read from this single namespace — see [frame.md → Shared label helpers](./frame.md#shared-label-helpers).

## Teleport spell lookup

`WhatGroup.TeleportSpells` is a flat table keyed by `mapID` (the dungeon's instance map ID — stable across seasons), organized into per-expansion sections. Values are either a single `spellID` (number) or a list `{spellID1, spellID2}` for dungeons whose teleport has been re-issued under a new spell ID over time. `WhatGroup:GetTeleportSpell(activityID, mapID)` checks `mapID` first, then falls back to `activityID` for backwards compatibility — but the table no longer carries activityID-keyed rows, so the fallback is effectively a nop. activityID was abandoned as a key because Blizzard rotates activity IDs every season.

**Primary source for spell IDs and names** is the Warcraft Wiki's [`Category:Instance teleport abilities`](https://warcraft.wiki.gg/wiki/Category:Instance_teleport_abilities). Every "Path of …" spell page lists the canonical spell ID and destination in its infobox; the table's trailing comments cite the wiki spell name so any future audit can re-validate by browsing the category.

When a row's value is a list, the lookup walks it and returns the first `IsSpellKnown` hit; if the player knows none of them, it falls back to the first entry so the popup at least renders the icon (desaturated). This gives "old characters keep working with the spell they originally learned, new characters use the most recent" behavior automatically.

For the recipe to add a row (or sweep the table for a new season), see [common-tasks.md → Add a dungeon teleport spell mapping](./common-tasks.md#add-a-dungeon-teleport-spell-mapping).

The lookup is consumed by:

- `ShowNotification` — only emits the Teleport line if `spellID` is non-nil and `notify.showTeleport` is on. The line carries a dim tag saying why the teleport is unusable: `(not learned)` when `IsSpellKnown(spellID)` is false, else `(on cooldown)` when `NS.Compat.GetSpellCooldownRemaining(spellID) > 0` (or, when the client answered the cooldown pair as secret and the remainder is `nil`, when its plain `isActive` flag is set, WG-01), else nothing. Not-learned wins, because an unlearned spell can still report a cooldown. The cooldown tag carries **no** time remaining — chat is a one-shot snapshot with no way to refresh itself, so a figure printed here would be wrong a second later and stay wrong in the scrollback; the popup owns the live countdown.
- `ConfigureTeleportButton` (popup) — desaturates the icon and sets `EnableMouse(false)` when `IsSpellKnown` is false; the button is hidden entirely when `spellID` is nil. The button is a `SecureActionButtonTemplate` parented directly to the popup frame `f` with `type="macro"` + `macrotext="/cast <SpellName>"` — `CastSpellByID` from a non-secure click hits `ADDON_ACTION_FORBIDDEN` in retail. See [frame.md → Teleport button](./frame.md#teleport-button).

## Test path

`WhatGroup:RunTest()` previews a synthetic group (a Mythic+ Windrunner Spire group) through `ShowNotification(sample)` + `ShowFrame(sample)` directly, without writing `pendingInfo` (the popup shows it as a one-shot preview, [frame.md → One-shot preview](./frame.md#one-shot-preview); stood down, only the chat half runs) — bypassing `OnApplyToGroup`, the queue, the LFG event sequence, and the `_TryFireJoinNotify` join gate. Both `/wg test notify` and the panel's Test notification button route through this method, so the two affordances stay in lockstep.

**Test mode does not use this path.** It shows the same sample (`WhatGroup:SampleInfo()`) from `modules/Frame.lua`'s own `previewInfo` and keeps it up until turned off, so `pendingInfo`, a real capture included, is never written. A join that lands while test mode is on still prints its summary, but `_TryFireJoinNotify` holds the popup; the capture waits in `pendingInfo` for the chat link or `/wg show`, and either of those ends test mode. See [frame.md → Test mode](./frame.md#test-mode).

`/wg show` is the read-only equivalent: it opens the popup with whatever `pendingInfo` happens to be set (the most recent real capture), or prints a hint if `pendingInfo` is nil.
