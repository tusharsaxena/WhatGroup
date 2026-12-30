# Frame

The popup dialog that displays captured group info. Lives in `modules/Frame.lua`, with its regions in `modules/FrameLayout.lua`, as a single global Frame named `WhatGroupFrame`.

## Lazy creation

**Nothing in `modules/Frame.lua` or `modules/FrameLayout.lua` runs at file-load.** All frame creation — the popup, the Close button, the SecureActionButtonTemplate teleport button, the `UISpecialFrames` entry — is wrapped in a `buildFrame()` function that fires on the first `WhatGroup:ShowFrame()` call only. The reason is taint: creating these things at PLAYER_LOGIN was leaving a residue that surfaced as `ADDON_ACTION_FORBIDDEN ... 'callback()'` when the player clicked the GameMenu's Logout button. Specifically, adding `"WhatGroupFrame"` to `UISpecialFrames` (today the entry is the `WhatGroupFrameEscape` proxy's, and it is deferred just the same) and creating a `SecureActionButtonTemplate` button before Blizzard's `GameMenuFrame:InitButtons()` first ran caused GameMenu's button-callback closures to inherit the addon's load-time taint — by the time the player clicked Logout, those closures' invocation of `Logout()` was rejected by the secure system and attributed to WhatGroup. Deferring all frame creation to first show fixes this: GameMenu's `InitButtons` runs in a clean context during the boot sequence, the closures it builds for Logout / Settings / Macros / etc. are taint-free, and any taint we generate later is contained to a session where the player has actually used the addon.

The pattern is borrowed from a similar reference addon that demonstrates the same lazy approach for its group-reminder popup; see [midnight-quirks.md → Lazy popup and secure button (GameMenu Logout taint)](./midnight-quirks.md#lazy-popup-and-secure-button-gamemenu-logout-taint) for the full background.

## Shape

| Property | Value |
|---|---|
| Frame name | `WhatGroupFrame` (globally accessible) |
| Size | `frame.width` × `frame.height` — **420 × 280** by default: the width the file-local it replaced held, and the height it held (260) plus the Role row's 18px, rounded up to the slider's step of 10 (WhatGroup#1). AceDB stores no value equal to its default, so a profile on the default follows. Clamped on read to 320..700 and 200..520 in `popupSize()`, because a hand-edited SavedVariable or `/wg set frame.width 4000` reaches `SetSize` with nothing else in between. `WhatGroup:ApplyFrameSize()` resizes a live popup and refuses in combat (the secure teleport button is anchored off this frame's own edges); every `ShowFrame` re-applies, so a refused change lands on the next open. |
| Anchor | `CENTER` of UIParent, offset up by 25% of UIParent's height — the default; a position saved from a previous drag is restored over it on build (`NS.Windows.Restore("popup", …)`, WG-26); a malformed saved point (an anchor name outside the nine, or a non-number offset, only possible from a hand-edited SavedVariables file) is dropped and the default kept (WHG-13) |
| Strata | `DIALOG` (dialog tier, not toplevel), from `NS.Constants.LAYERS.STRATA.MODAL` (`core/Constants.lua`) through `STRATA_POPUP`: an event-raised notice above the LFG frame, bags and the Settings panel it is previewed from; toplevel dialogs (debug console, StaticPopups) win a click; children inherit the popup's level (+1, no explicit level, nothing overlaps). `Raise()` on an explicit show, combat-guarded. |
| Mouse | The body takes the mouse, so a click on the visible popup's empty area stays on it (the drag is the title bar's). The combat soft hide makes the title bar, its settings and close marks and the Close button mouse-dead and every show restores them (frame-layering-§4). While soft-hidden at alpha 0, the body and the secure teleport button still catch clicks: `f` parents a secure button, so its `EnableMouse` would be refused in combat. That is the documented residual (`docs/ARCHITECTURE.md`'s register); POPUP-10 is the probe that would lift it for the body. |
| Template | `BackdropTemplate` |
| Background | the owner's skin (`win.bg`), applied by `NS.ApplySkin(f, nil, addonName)`, which hands the frame to the skin's Shell; under Ka0s Default near-black `0.06, 0.06, 0.08, 0.92`, with the title band filled by the title bar itself, `S.TitleBar`: an opaque dark gold vertical gradient, `title.bgTop` to `title.bgBottom` (flat readers take `title.bg`, their blend; LibKa0s R4-L2, darkened by R5-L1; the values are the library's, in its SkinDefs), so the Shell runs with `noTopBar` and the band draws once. No line is drawn under the title (R4-SEP). See [skins.md](./skins.md) |
| Border | the skin's edge (`win.border`, `win.inner`); under Ka0s Default a 1px `WHITE8X8` hairline tinted black (`0, 0, 0, 1`) plus a 1px inner highlight (`0.24, 0.24, 0.27, 0.85`). The debug console wears the same owner's skin, so the two edges match under every skin — the Ka0s window edge is normative (standalone-windows) |
| Scale | `scale` — **1** by default, clamped on read to 0.5..2. `WhatGroup:ApplyFrameScale()` applies it and **refuses in combat**, for the same reason `ApplyFrameSize` does: scaling the parent moves the secure teleport button. |
| Opacity | `alpha` — **1** by default, clamped on read to 0..1. `WhatGroup:ApplyFrameAlpha()` applies it and is deliberately **not** combat-guarded: opacity moves nothing, and in combat is the one time an alpha setting is being judged. A **soft-hidden** popup stays at alpha 0 through it, though: the write lands in the profile and waits for something to really show the popup (WHATGROUP-R-02). |
| Drag handle | the title bar, laid on the library's band by `S.Header` (in from the edge by Shell's own inset, `title.height` high: 30 in every skin today; degraded, the popup's top 30 px), its text anchored by `title.align` to the band's middle at y 0 (LibKa0s R5-L3); `StartMoving` / `StopMovingOrSizing` (position persisted on drag-stop via `NS.Windows.Save("popup", …)`, WG-26). Suppressed while `locked` is true — read at drag time in `OnMouseDown`, so the setting needs no `onChange`. Refused in combat as well (`InCombatLockdown()` in `OnMouseDown`, debug line `popup drag refused: in combat`), because moving the popup moves the secure teleport button it parents, the reason `ApplyFrameSize`, `ApplyFrameScale` and `ResetFramePosition` refuse too (WHG-1, smoke COMBAT-15). `OnMouseUp` stays unconditional. |
| Title-bar marks | **lock · settings · close**, right-aligned on the title bar, built by `W.HeaderButtons` (`buildMarks` in `modules/FrameLayout.lua`, LibKa0s#86, AD-86-WG; the lock from AF-HDR-WG): 18 px marks, the close `HEADER.PAD` (6) in from the corner, settings one mark and one `GAP` (6) inward and the lock one more, laid on the skin's band by `S.Header`'s `right`. Settings opens WhatGroup's settings through the launcher's registered opener and leaves the popup up (no `hideOnSettings`, on purpose: the panel's Width/Height sliders and Test mode preview the popup live over it; the opener refuses in combat on its own; the owner confirms at POPUP-13); the close runs `dismissPopup`, so in combat it soft-hides as the footer Close does. Tooltips "Open settings" and "Close", above the mark; `icon.tint` at rest, `text.link` under the pointer, the close `close.hot`. The lock is an `extras` entry (standalone-windows, *Which marks a window owes*: the popup is the primary window): the catalog's `lock` while `locked` is true and `unlock` while it is not, tooltip "Lock the popup in place" / "Unlock the popup so it can be dragged", its click `WhatGroup:SlashToggleLock` (the launcher's *Locked* seam); `FrameLayout.PaintLock` repaints it from the `locked` row's `onChange` and the profile reload, through the mark's own `SetArt` (WidgetsHeader minor 3, RV124A-WG), with `NS.Icon` and `SetTexture` as the fallback. None on a library-less install. See [ARCHITECTURE.md → Layers](./ARCHITECTURE.md). |
| Shown at all | `visibility` — `always` / `inCombat` / `outOfCombat` / `never` (`options-ui-§15`). See § Visibility below. |
| Clamping | `SetClampedToScreen(true)` |
| ESC-to-close | `tinsert(UISpecialFrames, "WhatGroupFrameEscape")` — an unprotected **proxy**, never `"WhatGroupFrame"` itself. See § ESC-to-close below. |

## Layout

A single content frame hung 8px under the title bar, inset 14px from the sides and 44px from the bottom (the 44px reserves space for the Close button). Inside it, seven rows top-down:

| Row | Label | Value source |
|---|---|---|
| 1 | `Group:` | `info.title` |
| 2 | `Instance:` | `info.fullName` (fallback `"Unknown"`) |
| 3 | `Type:` | `info.shortName` (fallback `WhatGroup.Labels.GetGroupTypeLabel(info)`) |
| 4 | `Leader:` | `info.leaderName` |
| 5 | `Role:` | `WhatGroup.Labels.GetRoleLabel(info)` — the assigned role (`NS.Compat.AssignedRole()`) → `info.role` (the application's) → `info.appliedRoles` joined with `" / "` → `""`, which the popup renders as the dim em-dash. Each role is Blizzard's localized name with the tiny role icon. Always drawn: `notify.showRole` gates the chat row only (WhatGroup#1, [data-flow.md](./data-flow.md#the-signed-up-role-whatgroup1)) |
| 6 | `Playstyle:` | `WhatGroup.Labels.GetPlaystyleLabel(info)` — `info.playstyleString` (server-rendered) → `WhatGroup.Labels.PLAYSTYLE[info.generalPlaystyle]` → `""`, which the popup renders as the dim em-dash |
| 7 | `Teleport:` | 24×24 spell icon button (hidden when no spell mapped), edged by `S.IconBorder` from the skin on its Texture (which also crops the art 0.08 a side, the library's `ICON_CROP`), drawn on a plain child frame the library makes, so the library never touches the secure button |

Every row is anchored top-left against the content frame, and the content frame's top against the title bar with its bottom right against `f`, so widening or heightening the popup moves nothing relative to the title bar — which is why the promoted size needed no offsets retuned. Labels use a fixed 72px column (`LABEL_WIDTH`) in the owner token `wg.label` (FFD700 gold under Ka0s Default); values are anchored 6px to the right of the label in `text.highlight` (white under Ka0s Default). Both take the skin's body face, and both are painted by `modules/FrameSkin.lua` (`NS.FrameSkin.Label` / `Value`), never by a color code in the string. The 18px row gap (`yGap`) gives a clean vertical rhythm. The content frame's size is fully determined by its two anchors, TOPLEFT against the title bar's BOTTOMLEFT (`14, -8`) and BOTTOMRIGHT against `f` (`-14, 44`), so no explicit `SetHeight` is needed — the row stack just has to fit inside that natural extent.

## `MakeLabel` helper

```lua
local function MakeLabel(parent, anchor, yOffset, labelText, valueText)
    -- "label:" FontString in wg.label, 72px wide, left-justified, no wrap
    -- value FontString in text.highlight, anchored 6px to the right of the label
    return label, value
end
```

Called once inside `buildFrame()` (i.e. on first `ShowFrame()`) to build the static layout. The returned `value` FontStrings are stored in the module-local `fields` table so `PopulateFields` can update them on every `ShowFrame()`.

## `PopulateFields()`

Called on every `ShowFrame()`. Reads `shownInfo()` — `WhatGroup.pendingInfo`, or the sample while test mode or a one-shot preview is up (§ Test mode, § One-shot preview) — and updates each field via the appropriate FontString's `SetText`.

Edge cases:

- **`pendingInfo == nil`** — every text field shows `No data` in the owner token `wg.placeholder` (888888 gray under Ka0s Default; Role and Playstyle show the em-dash in the same token) and the teleport button hides — through `ConfigureTeleportButton(btn, icon, nil)`, never a bare `Hide`, because a popup soft-hidden at alpha 0 is still shown and a combat reopen reaches this branch inside the lockdown (WHATGROUP-R-01). It is reached when the popup opens with no capture: the launcher's **Show window** with nothing captured, or the refill after a one-shot preview or test mode ends with none (`/wg show` refuses that case with its hint, and `/wg test notify` shows its sample through `previewInfo`).
- **`info.fullName == ""`** — Instance row falls back to `"Unknown"`.
- **`info.shortName == ""`** — Type row falls back to `WhatGroup.Labels.GetGroupTypeLabel(info)`.
- **no role known** — Role row falls back to a dim em-dash.
- **`info.playstyleString == ""` AND `WhatGroup.Labels.PLAYSTYLE[info.generalPlaystyle] == nil`** — Playstyle row falls back to a dim em-dash. This is also the path taken when `generalPlaystyle == Enum.LFGEntryGeneralPlaystyle.None` (= 0).

## Title-bar marks

(LibKa0s#86, AD-86-WG; standalone-windows, *Title-bar controls*.)
The popup is the one window the addon owns, and its title bar reads **lock · settings · close**,
right-aligned, built by `LibKa0s-Widgets-1.0`'s `W.HeaderButtons` in `modules/FrameLayout.lua`
(`buildMarks`), so its marks share the size, pitch, paint path and tooltips of every Ka0s window:
`icon.tint` at rest and `text.link` under the pointer, the close `close.hot`, settings saying
"Open settings" and the close "Close". `owner` is the folder, which is the launcher descriptor's
`name`, so the settings mark opens WhatGroup's settings through the opener
`core/LauncherSetup.lua` registered (`Core.OpenSettings`). The close mark is built through
`NS.MakeCloseButton`, the one close wrapper, and runs `dismissPopup`, the body the footer **Close**
and Escape run: never the strip's default bare `f:Hide()`, which is refused in combat because `f`
parents a secure button. No `hideOnSettings`, on purpose, though the popup does cover the top of the
panel: it is the DIALOG-tier notice made to sit above the Settings panel it is previewed from, and the
gear is the way to that panel's Width/Height sliders and Test mode, which preview the popup live and
only work while it stays up. Combat does not enter into it: the opener refuses in combat on its own
(`settings/Slash.lua`'s `OpenSettings`). The owner confirms or reverses this at POPUP-13; the reversal
is a `settings` function that runs `dismissPopup` before the opener.
The **lock** mark (AF-HDR-WG; standalone-windows, *Which marks a window owes*, v2.115.0: the
popup is this addon's primary window, so it owes close, settings and lock) is the strip's one
`extras` entry. It draws the catalog's `lock` while the popup is locked and `unlock` while it is
not, its tooltip says what a click does ("Lock the popup in place" / "Unlock the popup so it can be
dragged"), and its click runs `WhatGroup:SlashToggleLock`, the seam the launcher's *Locked* entry
runs and `/wg lock` / `/wg unlock` write through. `W.HeaderButtons` reads a mark's art and tip once,
so `FrameLayout.PaintLock` repaints both from `profile.locked` (the art through the mark's own
`SetArt`, WidgetsHeader minor 3, RV124A-WG, so `GetArt` and the crop follow the face; `NS.Icon` and
`SetTexture` when the mark has no `SetArt` or it resolves nothing), through `WhatGroup:RefreshLockMark`,
from the `locked` row's `onChange` (`settings/Panel.lua`) and the profile reload
(`core/WhatGroup.lua`): every surface that moves the lock moves the mark. It joins the combat soft
hide's mouse-dead set with the other two.
`modules/FrameSkin.lua`'s `TitleBar` hands the strip's `right` to `S.Header`, which lays the marks
on the skin's band at the offsets they were laid at. The footer **Close** stays, by the owner's
waiver of 2026-11-19 (its two register rows in [ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations)). A library-less install has no Widgets and draws no marks. The addon builds no LibKa0s
`DragHandle`, so the drag strip's settings mark has nothing to reach. The library's windows the
addon opens (debug console, copy window, skin picker) carry their own strips from the re-vendor.
`tests/test_frame_header.lua` pins the strip.
**No minimize mark** (standalone-windows, standard v2.132.0; Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`): the popup is carved out as a popup (ruling D7 names it), so its strip stays lock, settings and close; the debug console carries the library's stock mark from LibKa0s v1.133.0 (D9), and the copy window and the skin picker are carved out (D7).

## Teleport button

`teleportBtn` is an anonymous `SecureActionButtonTemplate` Button registered for **both** click edges — `RegisterForClicks("AnyUp", "AnyDown")` — and both are required (WG-R-05). A bare secure button with `type="macro"` inherits none of the down-cast opt-in Blizzard's own action buttons have, so `AnyUp` is the edge that actually executes the `/cast`; registering `AnyDown` alone is a **silent** failure — the button still receives the press and the `PreClick` trace still prints, but nothing casts, with no Lua error to notice. That regression shipped once, in [M4-24], on the reasoned-but-never-tested premise that two registered edges meant two casts per press; measured in the client it is one cast, on the up edge. Carrying both edges is free because the `PreClick` trace gates on `down`, so one press is still exactly one debug line. `tests/test_frame.lua` pins the pair, and narrowing the registration to either edge alone turns that case red. The secure template is mandatory: `CastSpellByID` from a non-secure `OnClick` handler fires `ADDON_ACTION_FORBIDDEN` in retail. The macro-attribute approach below routes the click through Blizzard's secure action handler, which is the only legal cast path from addon code.

**The button is parented directly to `f` (the popup), not to `UIParent`.** Earlier iterations parented it to UIParent and synced its screen position from a non-secure proxy frame inside the popup; that pattern leaked taint into Blizzard's secure-execute chain, surfacing as `ADDON_ACTION_FORBIDDEN ... 'callback()'` when the player clicked Logout in the GameMenu. Parenting directly to `f` means the button rides on the parent-child relationship: `f:Show()` shows the button, `f:Hide()` hides it, dragging the popup moves the button with it. No `syncTeleportButton`, no `PLAYER_REGEN_ENABLED` handler, no deferred Hide, no proxy frame.

**Anchor uses the implicit-parent `SetPoint` form** with offsets derived from the Teleport label's actual rendered position, taken in `modules/FrameSkin.lua` (`NS.FrameSkin.AnchorTeleport`, handed the parts by `Attach`):

```lua
local x = (label:GetLeft() - frame:GetLeft()) + labelWidth + 6
local y = label:GetTop()  - frame:GetTop()       -- negative; the label is below f.TOPLEFT

button:ClearAllPoints()
button:SetPoint("TOPLEFT", x, y)
```

It runs once when the popup is built and again on every skin change (`NS.Skin.OnLooksChanged`), because a skin's font moves the label. A switch that leaves the offset unchanged does nothing; one in combat is queued on the popup's combat-end queue under `teleportAnchor`, since `SetPoint` on the secure button is refused in combat. While the addon stands down it does nothing at all (the stand-down wiped that queue and a disabled addon has no drain), and `NS.StandUp` runs it once on the way back up.

Retail's secure-frame system rejects any `SetPoint` call on a protected frame that names a non-secure region as the anchor target — even when that region is the protected frame's own parent. The 3-arg form lets the engine resolve the parent transitively after the protection check has already passed, so anchoring against `f` works inside `buildFrame()`. The offsets are computed from the Teleport label's actual rendered position via `GetLeft()`/`GetTop()` rather than hard-coded magic numbers, so changes to `LABEL_WIDTH`, `yGap`, the row count or the skin's font keep the button aligned with its label automatically. See [midnight-quirks.md → Secure buttons can't have an explicit non-secure anchor target](./midnight-quirks.md#secure-buttons-cant-have-an-explicit-non-secure-anchor-target).

`ConfigureTeleportButton(btn, icon, info)`:

1. `WhatGroup:GetTeleportSpell(info.activityID, info.mapID)` — returns a spell ID or nil. The lookup is keyed by `mapID` (see [data-flow.md → Teleport spell lookup](./data-flow.md#teleport-spell-lookup)).
2. If nil: clear the macro attributes, `Hide()`, return.
3. Otherwise: spell name from `NS.Compat.GetSpellName(spellID)` (`LibKa0s-Compat-1.0`'s member: `C_Spell.GetSpellName`, then `C_Spell.GetSpellInfo`'s name, then the legacy `GetSpellInfo`); icon texture from `NS.Compat.GetSpellTexture(spellID)` with `134400` — the `?` glyph — as the caller-supplied fallback texID.
4. `NS.Compat.GetSpellCooldownRemaining(spellID)` — seconds left, or `0` when ready, plus the client's plain `isActive` flag. When the client answers the cooldown pair as secret (it may in combat) the seconds are `nil`, unknown, and the state comes from `isActive` alone: on cooldown with no figure in the note (`On cooldown`), or ready (WG-01). Asked only of a spell the player has learned. It reads `LibKa0s-Compat-1.0`'s `GetSpellCooldown`, which normalizes retail's `C_Spell.GetSpellCooldown` table against the legacy multi-return, and floors anything at or under the 1.5s GCD to zero (otherwise casting *anything* would make an eight-hour teleport blink "on cooldown"), and reads `isEnabled == false` — which means "do not draw a cooldown", i.e. the spell is mid-cast — as ready.
5. `IsSpellKnown(spellID)` AND a non-nil spell name, then the cooldown, give three states:
   - **ready**: full alpha, `EnableMouse(true)`, `type="macro"` and `macrotext="/cast <SpellName>"` so a click runs the cast through the secure handler. `OnEnter` shows `GameTooltip:SetSpellByID(spellID)`, owned at `ANCHOR_NONE` and placed beside the popup through `LibKa0s-Tooltip-1.0`'s `PlaceOr` (its body placer `PlaceBeside`: right of its outer edge when it fits, else left, top level with the button; attached centered above the button when nothing places it; re-placed on late growth through `FollowGrowth`; `OnLeave` hides it only while the button owns it, `HideFor`; RV124A-WG, AD-92-WG, LibKa0s#92, [tooltips.md](./tooltips.md)).
   - **learned but recharging** (WG-31): 50% alpha, desaturated icon, secure attributes cleared — clearing them *is* the disable, since the button still takes the click and the secure handler finds no action to run. `:Disable()` would be the obvious alternative and is the wrong tool on a protected frame. The tooltip **stays** (mouse enabled): it is where the spell's own text and exact timing live, and a player who owns the teleport is entitled to it. A `CooldownFrameTemplate` swipe is armed over the icon with the raw `(start, duration)` pair, and the note beside the button reads `On cooldown — 7h 58m 12s`, counting down once a second.
   - **not known / unnamed**: 50% alpha, desaturated icon, `EnableMouse(false)`, secure attributes cleared, and the note reads `Teleport spell not learned`.

**One note, three states, and the order is the point.** An unlearned spell can still report a cooldown, so `not known` is tested first: labeling it "on cooldown" would answer a question nobody asked while burying the one that explains the gray icon. A ready teleport needs no explanation and the note hides. The popup never grays a button out and says nothing.

The countdown **ticks**, via a 1-second `ScheduleRepeatingTimer` (the `cooldownTimer` arm in `applyTeleportNote` (`modules/Frame.lua`)). That timer is the only repeating anything in the addon and it ends `performance-§12`'s no-combat-path exemption — a **ratified deviation**, recorded with its reasoning and re-check trigger in [`ARCHITECTURE.md`](./ARCHITECTURE.md) `## Documented deviations`, with the regenerated sweep in [`performance.md`](./performance.md). What makes it defensible is that it cannot outlive the popup: **one** handle, replaced rather than stacked, canceled from the popup's `OnHide`, from the top of every `ConfigureTeleportButton` run, and by the tick that sees the cooldown reach zero. A tick that reads a secret pair (unknown) keeps the last text and stays armed, so the countdown resumes on the next readable tick (WG-01). That last tick re-runs `ConfigureTeleportButton` rather than hand-reversing the four things the cooldown branch changed, so the button becomes castable without the player closing and re-opening the popup.

**The arm site is `OnShow`, and the guard is `f:IsShown()`** — which is what makes "cannot outlive the popup" enforced rather than asserted. `applyTeleportNote` runs on paths where the frame is not on screen: `PopulateFields` runs before `ShowFrame` reaches `f:Show()`, and the `inCombat` / `outOfCombat` gate can build the popup and decline to show it at all. `OnHide` fires on a **transition**, so a ticker armed against a frame that was never shown has no cancel site and runs for the rest of the session. Arming from `OnShow` — the exact mirror of the `OnHide` that cancels — means every path to the screen arms it and no path has to remember to. `OnShow` re-runs the whole `ConfigureTeleportButton`, which cancels any live handle first, so it cannot stack. Seven cases in `tests/test_frame.lua` pin all of it, including that three consecutive `ShowFrame()` calls leave exactly one timer, a `Hide()` leaves none, and a popup the gate keeps off screen arms none at all.

The swipe is the half that needs no timer at all — a `Cooldown` widget animates engine-side once armed. Both the note and the swipe are cleared (`SetCooldown(0, 0)`, `Hide()`) on every ready path, so neither can outlive the cooldown that armed it.

The function ends with `btn:Show()` — straightforward, because the button is `f`'s child, so `f:Hide()` automatically hides it when the popup closes; we don't need the deferred-Hide cleanup that earlier UIParent-parented iterations required.

The label `Teleport:` is built directly inline (not via `MakeLabel`) because its value side is the button rather than a FontString, attached at `LABEL_WIDTH + 6` from the label.

## Public API

```lua
function WhatGroup:ShowFrame()
    if endTestMode("a real show") then refreshPanel() end   -- see § Test mode below
    if visibility == "never" then return end        -- see § Visibility below
    -- First-show-in-combat defer: see § Combat-defer below.
    if not f and InCombatLockdown() then …queue on PLAYER_REGEN_ENABLED… ; return end

    local t = preparePopup()  -- D:OpenTimer("popup", "open"), buildFrame() (lazy: first call
                    -- only), ApplyFrameSize / Scale / Alpha, PopulateFields(); test mode shares it
    if not visibilityAllows() then t:Done("declined") return end  -- built, populated, not shown
    f:Show()
    f:Raise()
    t:Mark("show"); t:Done()  -- one [TIMING] line per open (performance-§13; debug.md)
end
```

The other master-control seams are one function each: `WhatGroup:ApplyFrameVisibility(inCombat)` (re-applies the gate to a popup that already exists — the `visibility` row's `onChange` **and** both combat-transition events) and `WhatGroup:ResetFramePosition()` (the Master controls tab's *Reset position* button: drops `db.global.windows.popup` **and** re-anchors the live frame to the shipped `CENTER` point; the re-anchor is combat-guarded, dropping the stored point is not, because either half alone is a reset the next login undoes).

Test mode adds four: `WhatGroup:SampleInfo(variant)` (`core/TestPreview.lua`, the sample capture, a fresh table per call; `"sparse"` answers the sparse sample, `"long"` the long one, `"raid"` the raid one), `WhatGroup:TestModeCheckbox()` (the Master controls row's get/set), `WhatGroup:HoldTestSample(word)` (the pick of which sample the mode holds, from `/wg test sparse`, `long` or `raid`) and `WhatGroup:EndTestModeForCombat()` (the `PLAYER_REGEN_DISABLED` half). See § Test mode.

## Fade

The window fade (LibKa0s#98, LibKa0s v1.134.0's `WidgetsFade`; FF-2 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`). `buildFrame` attaches the library's fader to the popup with
`secure = true` and `alpha = restingAlpha`, and every real show and hide goes through it:
`showPopup`'s `fadeShow()` and `hidePopup`'s `fadeHide()`. The settings are the **General > Window**
tab's (`profile.window`), handed to the library by `W.RegisterFade` in `OnInitialize`.

- **Fade in only.** The popup parents the `SecureActionButtonTemplate` teleport button, so it is
  protected: the fader fades it in on a show and hides it **at once** (plan call C4), and in combat it
  refuses both. Neither seam reaches it in combat: `showPopup` defers or only restores the alpha, and
  `hidePopup` soft-hides. *Fade-out duration (s)* therefore applies to the library's own windows (the
  debug console, its copy window), never to the popup.
- **The resting alpha is the master opacity, or 0 while soft-hidden.** The fader ends a fade-in at
  `restingAlpha()`, read at every step, so a *Master opacity* write mid-fade is where the fade ends
  (`ApplyFrameAlpha` leaves the ramp alone). The 0 matters in combat: the fader ends a protected
  frame's fade at once when combat starts, at its resting alpha, so a popup closed mid-fade-in in
  combat stays invisible instead of coming back at the fade's end.
- **The toggle reads the logical state.** `onScreen()` asks `fadeShown()`; the popup never fades out,
  so it agrees with `IsShown()`, but the launcher toggle and the key binding read it the way the fader
  asks of every host. A second press mid-fade-in closes the popup at once; a third fades it in afresh.
- **Not faded:** the ESC proxy (`WhatGroupFrameEscape`, an invisible stand-in with no art), the test
  and preview strips, the teleport note and every region inside the popup (parts of the window, plan call C8), and
  the key binding's hidden button. With no library, `fadeShow` / `fadeHide` are the plain calls.
- **No folded mode word** (plan call C6): the popup has no `W.Fold` (carved out as a popup, ruling D7 of
  the 2026-12-13 minimize rollout), so there is no folded title-bar marker to replace.

Tests: `tests/test_frame_fade.lua`. Smoke: FADE-1 to FADE-8 in [smoke-tests.md](./smoke-tests.md).

## Visibility

`visibility` gates every path the popup takes to the screen — the join notify, `/wg show`, the chat link, `/wg test notify` — because every one of them comes through `ShowFrame`. It is **two** checks rather than one, and the split is deliberate:

- **`never` refuses before anything is built.** Adding the secure button and the `UISpecialFrames` entry to a session for a window the player has said they never want is exactly the taint surface this file defers to avoid.
- **`inCombat` / `outOfCombat` gate the `Show`, not the build.** Refusing the build would deadlock `Only in combat`: the first show is always out of combat, so the frame would never be built, and the in-combat show would then meet the never-built defer instead of a popup. Under `inCombat` the frame is therefore built and populated out of combat and simply left off screen.

Anything the addon does not recognize — a hand-edited SavedVariable, a profile written by a future version — answers **yes**, along with `always`. A display setting that failed closed would make the addon look broken rather than configured.

### The gate is re-asked on the combat transition

`inCombat` and `outOfCombat` are the only two settings in the addon whose answer changes without the player touching the panel, so they are the only two that need an **event** rather than an `onChange`. `core/WhatGroup.lua`'s `OnEnable` registers `PLAYER_REGEN_DISABLED` and `PLAYER_REGEN_ENABLED`, both to one `OnCombatStateChanged` handler, which calls `WhatGroup:ApplyFrameVisibility(event == "PLAYER_REGEN_DISABLED")`.

`ApplyFrameVisibility` is symmetric in intent and **asymmetric in combat**, because the client makes it so. `buildFrame` parents a `SecureActionButtonTemplate` button — the teleport button — to `f`, and the client refuses `Hide` on a protected frame *and on every ancestor of one* during a lockdown. So the two combat-driven values are not equally serviceable:

| Value | Wants to go off screen on | `Hide` legal there? |
|---|---|---|
| `inCombat` | combat **ending** | Yes — `InCombatLockdown()` is already false on that edge |
| `outOfCombat` | combat **starting** | **No** — inside the lockdown, refused |

**Alpha is what closes it, and that is this file's own ruling rather than a trick.** `ApplyFrameAlpha` is deliberately not combat-guarded — opacity moves nothing, so the secure child stays exactly where it is — while `ApplyFrameSize` and `ApplyFrameScale` both refuse for the same reason `Hide` is refused. So a close during a lockdown takes the frame to **alpha 0** and owes the real `Hide` to the next legal edge, which `ApplyFrameVisibility` settles before it asks the gate anything. While the popup is soft-hidden, `ApplyFrameAlpha` itself answers 0: `preparePopup` re-applies the opacity before `ShowFrame` asks the gate, and a mid-fight `/wg set alpha` or panel write lands too, so an unconditional master-alpha write would put a popup the gate declined back on screen while `onScreen()` says it is gone, and the launcher toggle and Escape could not close it (WHATGROUP-R-02). `showPopup` and `hidePopup`'s real route clear `softHidden` first, so they still get the master alpha.

The player therefore gets what they asked for in both directions: **Close works in combat**, and `outOfCombat` takes the popup off screen on the pull rather than a fight later and **puts it back by itself when combat ends**.

What alpha does not buy is the frame leaving hit-testing. Alpha 0 is invisible, not absent. The soft hide makes the title bar, its settings and close marks and the Close button mouse-dead (`setControlsMouse(false)` in `hidePopup`'s combat branch, so nothing drags; COMBAT-13), but until the lockdown lifts the body and the secure teleport button still take a click, which the teleport cannot act on — a teleport cannot be cast in combat anyway. That residue is why `pendingHide` exists and why the soft state is never a resting one.

**Show is protected too, and this document said otherwise until 2026-09-09.** The rule is about changing a protected frame's visibility, and showing an ancestor changes it exactly as hiding one does; `/wg test` during a lockdown raised `ADDON_ACTION_BLOCKED` on `WhatGroupFrame:Show()`. So `ShowFrame` now refuses in combat and defers to `PLAYER_REGEN_ENABLED`, with the one exception that needs no protected call: a popup still shown at alpha 0 comes back on its alpha alone, which is what makes closing in combat reversible rather than one-way.

**`inCombat` cannot be delivered from a hidden frame, and that is a limitation rather than a bug to fix quietly.** The value asks for a popup that appears *during* a lockdown, which is the one thing Show cannot do. Honoring it would mean keeping the frame shown at alpha 0 for the whole time the player is out of combat, so the combat edge needs only an alpha change — at the cost of an invisible 420x280 click-target at rest. That is a trade for the addon's owner to make; until it is made, `inCombat` builds the popup, keeps it off screen, and does not open it.

**Every path off screen goes through `hidePopup()`**, and `gateWithheld` records *who* put it there — the gate, or the player. `OnHide` clears that flag on every real hide and the gate's two sites re-assert it immediately afterwards. The three **player** hides — the Close button's `OnClick`, the ESC proxy's `OnHide` and the launcher menu's **Show window** entry (`WhatGroup:ToggleFrame`, the descriptor's `toggleWindow`) — share one body, `dismissPopup()`, which takes the popup off screen, clears `gateWithheld` itself (in combat `hidePopup` takes the alpha route and no `OnHide` fires) and ends test mode. So ESC, the button and the launcher menu are exactly as durable as each other, in combat and out.

### ESC-to-close

`UISpecialFrames` holds **`WhatGroupFrameEscape`**, a small unprotected proxy frame, and never `"WhatGroupFrame"`. This is a ratified deviation from `standalone-windows` ("register the window in `UISpecialFrames`"); the row is in [ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations).

**Why a proxy.** Blizzard's `CloseWindows` (Escape → `ToggleGameMenu`) calls a bare `:Hide()` on every shown `UISpecialFrames` entry. The popup parents the secure teleport button, so that `Hide` is protected during a lockdown, and the tainted entry blamed WhatGroup. The player saw `[ADDON_ACTION_BLOCKED] AddOn 'WhatGroup' tried to call the protected function 'WhatGroupFrame:Hide()'` on 2026-09-12 after pressing Escape in combat. Escape went around the `hidePopup()` seam that the Close button and the gate had already been routed through.

**How it behaves.**

- **The proxy.** Built in `buildFrame()`, exactly where the insert always was, so nothing is registered at load (§ Lazy creation). It is parented to `UIParent`, with no textures, no mouse and no secure children, and it is hidden at creation before its `OnHide` is set.
- **It mirrors `onScreen()`.** `showPopup()` shows it, both on a full `f:Show()` and on an alpha restore from soft-hidden. `hidePopup()`'s soft route and `f`'s `OnHide` hide it. Its `Show` and `Hide` are unprotected, so both are legal in combat.
- **Its `OnHide` closes the popup** when the popup is still on screen: `hidePopup()`, then `gateWithheld = false`. Out of combat that is a real `Hide`. In combat it is the alpha-0 soft hide with `pendingHide`, and the real `Hide` lands at `PLAYER_REGEN_ENABLED`. The `onScreen()` check is the recursion guard, because every other hide of the proxy happens after the popup has already left the screen.
- **The game menu.** `CloseWindows` reports a closed window, so Escape with the popup up closes the popup and does not open the game menu on that press. Escape with the popup soft-hidden or gone finds the proxy hidden, and the menu opens.

This section has been wrong twice, both times found by a player rather than by the suite, and both corrections are worth keeping. It claimed `f:Hide()` was unprotected — it never was, and `ApplyFrameSize` and `ResetFramePosition` sit two functions away already combat-guarded for exactly that reason. It then claimed the popup simply had to stay up for the fight, which was true only of `Hide` and not of the requirement: alpha closes it, and the addon's own rule about opacity was on the page the whole time.

Three conditions bound the show half:

- **`f` must already exist.** A transition never builds the popup — the lazy build is the taint contract, and tripping it from a combat edge would be the worst possible moment.
- **`pendingInfo` must be set.** A "No data" popup appearing the moment the player pulls is worse than no popup at all.
- **The frame must not already be shown**, so a transition that changes nothing does nothing.

The `inCombat` argument overrides the live `InCombatLockdown()` read and exists for one caller. `PLAYER_REGEN_DISABLED` fires at the *start* of the lockdown and the API can still answer `false` on that same frame, so a handler that asked the API would evaluate the gate against the state the player has just left — wrong in both directions. The **event name** is the authority on which edge this is; every other caller passes nothing and gets the live read, which is correct for them because they are not on an edge.

`ShowFrame` re-populates from the current `pendingInfo` every call — so toggling `pendingInfo` and re-calling `ShowFrame` updates the visible rows without recreating widgets. The `Raise()` call ensures the dialog comes to the front of its strata when re-opened over another popup.

## Test mode

The popup is a display the player places, so it ships a **test mode** (options-ui-§15, preview-mode): the popup up with sample group info, left up until it is turned off, so it can be dragged into place without joining a group. The switch is the session-only **Test mode** checkbox in General > Master controls. `settings/Panel.lua` composes it from `testModePath = "state.testMode"`, and `settings/Schema.lua`'s `SESSION` table routes that path to `WhatGroup:TestModeCheckbox()`. The flag is `NS.State.testMode`. `/wg test` drives the same row through the same `Helpers.Set` (`settings/Slash.lua`): bare toggles, `on|off` sets, and the held state word `sparse` sets it on holding the sparse sample (TS-2 of `docs/test-sim/2026-12-09/`): no leader, instance path, short name, role, playstyle or teleport, so Leader and Instance read `Unknown`, Type the derived `Dungeon`, Role and Playstyle the dim dash, and the Teleport button hides; the word `long` does the same holding the long sample (TS-3), the default one with the longest title and instance path and the server's own playstyle text; and `raid` the raid sample (TS3-2 of `docs/test-sim/2026-12-30/`), a current raid whose Type is worked out (`Raid (Current)`), with the healer role and a real map that has no teleport. Every value is one line anchored to the content frame's right edge (`modules/FrameLayout.lua`, `MakeLabel`; LibKa0s#135 TS-SF-1), so a long one is cut off there at any width, 320 included. With the mode already on, the word swaps the held sample in place; the end clears it, so the next start holds the default.

- **Its own record.** The sample is `WhatGroup:SampleInfo()`, held in the file-local `previewInfo`. Every read of "what does the popup show" (`PopulateFields`, the `OnShow` teleport configure, the debug line) goes through `shownInfo()`, which answers `previewInfo or pendingInfo`. The sample therefore takes the same render path as a real capture, and **`pendingInfo` is never written**: a real capture the player is still holding survives a round of placing.
- **Its marker.** The popup is a window, so its marker is the library's amber strip (preview-mode, *Where the strip sits*, v2.110.0; anti-pattern #97). `FrameLayout.MarkTest` makes `W.TestStrip` (`kind = "test"`, the line `TEST MODE: sample group info, not a real group.`) on test mode's first start, docked by the library under the title bar (`dock = "title"`), and keeps it for the session; it is not built with the popup, because the library's title dock re-anchors the strip on every show and hide of the window, shown or not, which charged every combat-gate flip three anchor calls in a session that never used test mode (AT-SF-1, `tests/perf.lua`'s `combatGateFlipping`). `startTestMode` shows it and `endTestMode` hides it through `FrameLayout.MarkTest`, before the hide, since a strip on a popup already off screen fires no `OnHide`. While it shows the body (`content`) hangs `strip:BodyOffset()` lower and the secure teleport button re-anchors beside its label through `Look.AnchorTeleport`, queued to combat end when the strip comes down at `PLAYER_REGEN_DISABLED`. The title carries no mode word while the strip shows (*One marker per mode on screen*); a load with no Widgets library has no strip and puts ` — Test mode` in the title instead (`FrameSkin.MarkTest`). The strip's right-click opens **End test mode**, the same end the checkbox's untick runs. The sample title's *Test Group* wording does not stand in for the strip in a window. Until TS-1 the popup carried no strip, read as compliant by the sample title alone, which the standard rules out for a window. The one-shot preview wears a strip of its own (see [One-shot preview](#one-shot-preview)); only one of the two ever shows, since a preview ends test mode and `startTestMode` takes the preview strip down before it shows its own (`placeBody` moves the body by whichever is shown).
- **Its leader.** The sample's `leaderName` is one of the collection's shared sample characters (preview-mode, *Sample characters*; LibKa0s#87): the set's tank, `Mockshield-Mockrealm`, read at call time from LibKa0s-Sim-1.0's `Sim.Sample("retail")` (WhatGroup ships Retail only) and found by role, not by row number. A load without the Sim major shows `Unknown`, what a live capture with no leader shows: the addon keeps no copy of a library name (preview-mode, *Every name comes from the library*, v2.120.0; LibKa0s#104). It replaced `Testadin-Silvermoon`, which paired a made-up name with a real realm.
- **Start.** Refused under `InCombatLockdown()` with one gray line, `cannot start test mode during combat`, because the start needs a protected `Show`; the flag stays false, so the box stays unticked. That guard is what refuses `/wg test`. The checkbox never reaches it in combat: since LibKa0s v1.46.1 the library's combat lock (options-ui-§2) refuses the click first, with its own gray `COMBAT_LOCKED_NOTICE` line, so the host adds no second guard for the settings surface. Otherwise `preparePopup()` (the build, size, scale, alpha and fields `ShowFrame` uses) and `showPopup()`. It skips `frame.autoShow` and the `visibility` gate, since it is an explicit request to see the popup, and `ApplyFrameVisibility` returns early while it is on. `locked` is still read at drag time.
- **Stop.** `endTestMode(why)` clears the flag and `previewInfo`, then takes the popup down through `hidePopup()`. Out of combat that is a real `Hide`; if the lockdown has already begun on the `PLAYER_REGEN_DISABLED` frame, it is the alpha-0 soft hide, settled at `PLAYER_REGEN_ENABLED` like any other. Out of combat it then refills the fields from the real capture. In combat it does not: the next show refills them anyway. (The secure button's protected `Hide` is no longer the reason; `PopulateFields` routes it through `ConfigureTeleportButton`, which defers it itself.)
- **What ends it.** Unticking (`Test mode off`); the strip's **End test mode**; Close or ESC; an explicit show (`ShowFrame` from `/wg show` or the chat link, since the player asked for the real popup, or from `/wg test notify`, whose one-shot preview takes the popup over); *Reset all settings* (the row's `default = false` in the `sessionOnly` sweep); and `PLAYER_REGEN_DISABLED` (`OnCombatStateChanged` → `EndTestModeForCombat`, one line: `Test mode off — combat started`). Every stop that is not a write through the settings seam repaints the panel itself, so the box follows.
- **The skin picker drives it too.** The first-run skin picker previews in test mode (`spec.preview`, `core/SkinSetup.lua`): shown while the popup is off screen and test mode is off, it turns test mode on, its eye toggles it, and every close puts back the state it opened with. Each step is the same `Helpers.Set("state.testMode")` write `/wg test on|off` makes, so the combat refusal and the box both follow. See [skins.md](./skins.md).
- **What does not.** The **join popup**. The mode stays on until the player turns it off, so `_TryFireJoinNotify` holds the popup while it is on. The chat summary still prints, and the capture waits in `pendingInfo` for the chat link or `/wg show`.

## One-shot preview

`/wg test notify` and the panel's **Test notification** button (`WhatGroup:RunTest()`, core/TestPreview.lua) play the join notice and the popup once on `WhatGroup:SampleInfo()` (`/wg test notify sparse|long|raid`, on that sample). The sample is never written to `pendingInfo`: `RunTest` hands it to `ShowNotification(info)` and to `ShowFrame(preview)`, which holds it in the same `previewInfo` test mode uses, so it renders through `shownInfo()` like any capture. Unlike test mode it is an ordinary show: it meets the `visibility` gate (a preview the gate declines, or hides on a combat edge, is dropped, never withheld for the re-show arm), and a request in combat is deferred and replayed as the preview at `PLAYER_REGEN_ENABLED`.

- **It ends when the popup is put away.** `endPreview()` runs from f's `OnHide` (every real hide), from `dismissPopup` (Close, ESC and the launcher's **Show window**, including the alpha-0 soft hide in combat, where `OnHide` never fires), from the next `ShowFrame` and from the stand-down. Out of combat it refills the fields from the real capture. So `/wg show`, the chat details link and the launcher's **Show window** open the real group afterwards, or nothing.
- **Its marker** (preview-mode, *A preview that is not the test mode wears the test strip*, v2.129.0; anti-pattern #97; TS2-1 of `docs/test-sim/2026-12-16/`). The popup is a window, so the preview wears a second amber `W.TestStrip`, `f.previewStrip` (`kind = "test"`, the line `PREVIEW: sample group info from a test notification, not a real group.`), built by `FrameLayout.MarkPreview` on the first preview (never with the popup, for AT-SF-1's reason) and docked under the title bar like test mode's. A second strip rather than test mode's re-labeled, because the library fixes a strip's end label and `onEnd` at birth. `ShowFrame(preview)` shows it once the gate allows the show, just before the popup goes up, so a declined or deferred preview never shows it; `endPreview()` hides it on every end above. The alpha-only re-show of a soft-hidden popup in combat shows it too: it is a plain frame, the body's re-anchor is plain, and `Look.AnchorTeleport` queues itself to combat end. Its right-click opens **End preview**, which runs `dismissPopup`, the Close button's body. The title carries no mode word while it shows; a load with no Widgets library has no strip and puts ` — Preview` in the title instead (`FrameSkin.MarkPreview`). Until TS2-1 the preview carried no marker (the 2026-12-09 re-look's Q4 kept the strip to test mode, right under v2.128.0).
- **Stood down, it is chat only.** With the addon disabled the panel's Test notification button still prints the notice, but `RunTest` calls no `ShowFrame`: no popup, secure teleport button or `UISpecialFrames` proxy is built, and nothing is withheld for the re-enable to bring back.

## Combat-defer

`SecureActionButtonTemplate` attribute writes (`type`, `macrotext`) and `Show`/`Hide` are protected during `InCombatLockdown()` — silently dropped, not erroring. Two call sites are guarded:

- **`ConfigureTeleportButton`** (called every `PopulateFields`, i.e. every `ShowFrame`). When in combat: stash `info` on `f._pendingTeleportInfo` (a file-scope `NO_CAPTURE` sentinel when `info` is nil, since the replay runs only `if pending` and a nil stash would be dropped), queue the replay on the file's **combat-end queue** (`NS.FrameQueueForCombatEnd("teleport", …)`), and return. `core/WhatGroup.lua`'s `OnCombatStateChanged` drains that queue first thing on `PLAYER_REGEN_ENABLED` (`NS.FrameDrainCombatEnd`), which reruns `ConfigureTeleportButton` with the most recently-stashed info. Repeated calls during the same combat window safely overwrite the stash, and the queue holds one slot per key, so re-queueing replaces rather than stacks. The button retains its prior visual state until the rerun.
- **`WhatGroup:ShowFrame` first-build** (the `not f and InCombatLockdown()` branch above). Creating the popup itself is fine in combat, but `buildFrame()` creates a `SecureActionButtonTemplate` and inserts the ESC proxy's name into `UISpecialFrames` — both protected. So the very first show is queued on the same combat-end queue (`"firstShow"`, drained after `"teleport"`), with a `[WG] Popup deferred until combat ends.` chat hint. The `pendingInfo` of the moment is stashed on `WhatGroup._deferredShowInfo` and restored on combat-end only if it was cleared mid-wait (group-leave during the window). No private frame watches `PLAYER_REGEN_ENABLED` for either replay, and `NS.FrameStandDown` wipes the queue and both stashes, so a disable in combat drops them. Subsequent in-combat shows route through `ConfigureTeleportButton`'s guard, since `f` already exists.

`Settings.Register()` in `settings/Panel.lua` is deliberately **not** a third site. Registering a canvas Settings category is not a secure write and never taints, and `options-ui-§9` makes eager registration at load a MUST; a guard there only meant a `/reload` taken in combat left the addon out of the Settings → AddOns list. Panel *open* is still refused under lockdown, inside the library's `OpenOptionsPanel`.

There is intentionally no programmatic Hide method. The frame is closed by:

- The Close button at the bottom (`UIPanelButtonTemplate`, 90×24, painted as the skin's flat button by `NS.FrameSkin.Button`, Ka0s Default included) — goes through `hidePopup()`, never a bare `f:Hide()`, so a press in combat soft-hides instead of raising `ADDON_ACTION_BLOCKED`.
- The ESC key — through the `WhatGroupFrameEscape` proxy's `OnHide`, which calls the same `hidePopup()` (§ ESC-to-close).
- The **launcher menu's Show window entry** — `WhatGroup:ToggleFrame`, the descriptor's `toggleWindow` (`launcher-§2`, standard v2.67.0), with `WhatGroup:IsFrameOnScreen` as its `isWindowShown`: `onScreen()` decides, the open arm is `ShowFrame` (gate, combat defer and test-mode handover intact) and the close arm is the shared `dismissPopup()`. A popup soft-hidden at alpha 0 counts as off screen, so a click on one OPENS rather than hiding what the player cannot see.
- The `addon:WhatGroup:show` chat link → `WhatGroup:ShowFrame()` (re-opens, doesn't close).
- The end of test mode — an untick, combat, a reset, an explicit show — through the same `hidePopup()` (§ Test mode).

## Shared label helpers

`GetGroupTypeLabel` and the `PLAYSTYLE` enum→string table live on the shared `WhatGroup.Labels` namespace (filled in `core/Labels.lua`). Both `ShowNotification` (chat output) and `PopulateFields` (popup) read from the same source so a new playstyle enum or group-type rule lands in one place. `WhatGroup.lua` loads before `modules/Frame.lua` per the TOC, so `WhatGroup.Labels` exists by the time the popup file runs `PopulateFields`.

## Frame layering

The addon's one layers table is `NS.Constants.LAYERS` in `core/Constants.lua` (frame-layering-§5);
its header comment holds the whole stack, library and Blizzard tiers included, and every
`SetFrameStrata` reads it. The tiers the addon's own frames take:

- **DIALOG (`MODAL`)**: the group info popup `WhatGroupFrame`, not toplevel, `Raise()`d on an
  explicit show out of combat: frame-layering-§1's event-raised-notice exception (a ratified row in
  [ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations)). Its children inherit the strata at the popup's level + 1, with no explicit level, because
  none of them overlap.
- **Exempt (T0)**: the ESC proxy `WhatGroupFrameEscape` and the binding button
  `WhatGroupTogglePopup`, with no visuals and no mouse.

The popup body keeps the mouse, so a click on the visible popup stays on it. The combat soft hide
makes the title bar, its two marks and the Close button mouse-dead and every show restores them
(frame-layering-§4); the body and the teleport button are the soft-hide residual (a ratified row in
[ARCHITECTURE.md → Documented deviations](./ARCHITECTURE.md#documented-deviations)). The addon sets no frame level, and
`tests/test_frame_layers.lua` pins all of this.

**The popup's title-bar marks** (**lock · settings · close**, `W.HeaderButtons`, AD-86-WG) join the
combat soft hide's mouse-dead set: [Title-bar marks](#title-bar-marks).

## Frame dependencies

- **`WhatGroup` addon object** (`NS.addon`, aliased file-locally as `local WhatGroup = NS.addon` — not a `_G.WhatGroup` global) — read at `PopulateFields` time for `WhatGroup.pendingInfo`, `WhatGroup:GetTeleportSpell`, and `WhatGroup.Labels.{GetGroupTypeLabel, PLAYSTYLE}`. Read at file-load time to attach the `ShowFrame` method. Also calls `NS.Debug("Frame", …)` (the on-screen debug console) and reads `WhatGroup._print` for the combat-deferred chat hint.
- **WoW API** — `CreateFrame`, `BackdropTemplate`, `UISpecialFrames`, `GameFontNormalLarge` / `GameFontNormal` / `GameFontHighlight`, `GameTooltip`, `InCombatLockdown`, `PLAYER_REGEN_ENABLED` and `PLAYER_REGEN_DISABLED` events. The version-variant spell lookups (`GetSpellName` / `GetSpellTexture` / `IsSpellKnown`) go through `NS.Compat.*`, not the raw `C_Spell.*` / legacy globals directly — `Compat.lua` (and, behind it, `LibKa0s-Compat-1.0`) is the sole caller. Casting itself is delegated to Blizzard's secure action handler via `type="macro"` + `macrotext="/cast <SpellName>"` — `CastSpellByID` is never called from non-secure code.
- **The skin** — `NS.FrameSkin` (`modules/FrameSkin.lua`, loaded directly above, a file-scope upvalue) for every string's color and face, the Close button and the teleport anchor, and `NS.ApplySkin` with the owner for the window; both read the owner's facade, `NS.Skin` (`core/SkinSetup.lua`, `LibKa0s-Skin-1.0`). Without the library the facade's degraded arm draws the pre-skin colors.
- **No Ace3 dependencies.** The popup uses raw Blizzard `Frame` / `FontString` / `Texture` / `Button` — no AceGUI. (AceGUI is only used in the Settings panel.)
