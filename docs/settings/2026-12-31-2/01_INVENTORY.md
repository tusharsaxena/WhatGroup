# 01 - Inventory (2026-12-31, second bundle of the day)

- **Addon:** Ka0s WhatGroup 2.2.0 (`WhatGroup.toc`), branch `feat/2026-12-30-pre-release`, read at `caaf738`.
- **Vendored LibKa0s:** v1.152.0 (the root `CLAUDE.md` provenance line).
- **Standard:** v2.154.0
- **Standard's source:** the sibling checkout `../WowAddonStandards`, clean, at `e0d5927`, equal to `origin/master`.
- **Clients:** Retail only, so every table below is for one client.
- **Follows:** `docs/settings/2026-12-31/`, read at `ef5fbef`.
- **How it was read:** the row table was produced again from the loaded schema and compared with that bundle's: all 33 rows are the
  same in path, type, label, tooltip, default and range. The searches for looks, sizes and timers were run again over the addon's
  code, and the line numbers below are today's. The rest of the element and knob tables is carried over, because the files behind it
  did not change.
- **Requests:** the one open issue on GitHub, #2, is about map and spell ids, not a setting. The CurseForge journal was not read
  again.

## What changed since the bundle it follows

| Change | Effect on the panel |
|---|---|
| LibKa0s v1.152.0 takes the save box off settings pages | none: this addon has no text row. The profile handler and the library-absent stub lose calls nothing drew |
| options-ui-§36, new in v2.154.0: no save box on a settings page | met: no text row, and no code here names one |
| The debug coverage items DC-1 to DC-9 | none: log lines and report rows only |
| The README names *Tool window scale* | none: a document |

## The renderer's rules, as read in v1.152.0

- Tabs come from `group`, in declaration order (`OptionsTabbed.lua`). *Master controls* is spliced in at the head and
  *Window* before the first `skin.*` row (`settings/Panel.lua:261`, `:294`).
- A heading is drawn when `subgroup` changes inside a group. A row with no `subgroup` draws none, which is how the delay
  leads its tab.
- `afterGroup` fires once after a group's last row: the *Test notification* button, and the reset pair.
- A host tab keyed by a group takes that group's place. *Skin* takes `Appearance`; *Keybindings* has no group and is last.
- The library adds *Default: <value>.* only to rows it composes (`OptionsDefaultLine.lua`). A host row has to say it itself, and
  since D-3 each one on *Notifications* does.

## Baseline

| Check | Result |
|---|---|
| `lua tests/run.lua` | 1251 passed, 0 failed, 1 skipped |
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors, 86 files |
| `lua tests/perf.lua` | 15 checks, 0 over. `tabNotifications` draws 38 widgets of 38 allowed |

## Density (options-ui-§34) and the two-line floor (options-ui-§13)

| General > tab | Sections | Rows per section | Result |
|---|---|---|---|
| Master controls | 1 | 8, and the two reset buttons | met |
| Notifications | 2, and the unheaded delay | Chat summary 9, Popup window 3 | met |
| Window | 1 | 4 | met |
| Skin | the library's tab | 7 of its 8 rows are drawn | met |
| Keybindings | the library's tab | 1 | exempt (options-ui-§13) |

The longest label is *Notification delay (seconds)*, 28 characters of 40. The *Profiles* page is AceDBOptions' and holds
no schema rows. Every key in `defaults/Profile.lua` has a row with the same default, checked by a headless walk.

## Settings rows

| # | Page | Tab | Section | Path | Type | Label | Chars | Tooltip | Default | min / max / step | Conditions | Composed by | Read by | Surface |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | General | Master controls |  | `enabled` | bool | Enable WhatGroup | 16 | Turn the addon off without unloading it. Default: on. | true |  | startsLine | MasterControls (options-ui-§15) | core/LifecycleSetup.lua, core/WhatGroup.lua (stand-down latch) | the whole addon |
| 2 | General | Master controls |  | `visibility` | string | General visibility | 18 | When this addon's display is shown at all. Here, that is the group info popup. Default: Always. | always |  |  | MasterControls (options-ui-§15) | modules/Frame.lua (visibilityAllows) | the popup |
| 3 | General | Master controls |  | `scale` | number | Master scale | 12 | Scales the whole addon's display. Scales the group info popup; not changed in combat, applied on the next open. Default: 1. | 1 | 0.5 / 2 / 0.05 | startsLine | MasterControls (options-ui-§15) | modules/Frame.lua (ApplyFrameScale) | the popup |
| 4 | General | Master controls |  | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. Opacity of the group info popup. Default: 100%. | 1 | 0 / 1 / 0.05 | isPercent | MasterControls (options-ui-§15) | modules/Frame.lua (ApplyFrameAlpha) | the popup |
| 5 | General | Master controls |  | `locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. Stops the group info popup being dragged by its title bar. Default: off. | false |  | startsLine | MasterControls (options-ui-§15) | modules/FrameLayout.lua (drag, lock mark), core/LauncherSetup.lua | the popup |
| 6 | General | Master controls |  | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | false |  | sessionOnly | MasterControls (options-ui-§15) | session pair (NS.DebugLog) | the debug console |
| 7 | General | Master controls |  | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | true |  | startsLine | MasterControls (options-ui-§15) | core/LauncherSetup.lua | the minimap button |
| 8 | General | Master controls |  | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. Here, it shows the group info popup with sample group info, until you untick this, close the popup, or combat starts. Untick Lock frame first if you want to move it. Default: off. | false |  | sessionOnly | MasterControls (options-ui-§15) | session pair (modules/Frame.lua) | the popup |
| 9 | General | Notifications |  | `notify.delay` | number | Notification delay (seconds) | 28 | How long to wait after you join before printing the chat summary and showing the popup. Applies to both the chat summary and the popup, and lets the zone-in settle. Default: 0 seconds. | 0 | 0 / 10 / 0.5 | solo, fmt %.1fs | host | core/WhatGroup.lua (_TryFireJoinNotify) | the chat summary and the popup |
| 10 | General | Notifications | Chat summary | `notify.enabled` | bool | Print to chat | 13 | Print the group-details summary to chat after joining a group. The rows below choose what that summary contains. The popup always shows every line; these choose the chat summary only. Default: on. | true |  | solo | host | core/WhatGroup.lua (ShowNotification) | the chat summary |
| 11 | General | Notifications | Chat summary | `notify.showGroup` | bool | Group | 5 | Include the Group line, the listing's title, in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 12 | General | Notifications | Chat summary | `notify.showInstance` | bool | Instance | 8 | Include the Instance line in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 13 | General | Notifications | Chat summary | `notify.showType` | bool | Type | 4 | Include the Type line (Mythic+, Raid, Dungeon, ...) in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 14 | General | Notifications | Chat summary | `notify.showLeader` | bool | Leader | 6 | Include the Leader line in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 15 | General | Notifications | Chat summary | `notify.showRole` | bool | Role | 4 | Include the Role line (the role you signed up as: the one the leader assigned, else the one your application carried, else the roles you offered) in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 16 | General | Notifications | Chat summary | `notify.showPlaystyle` | bool | Playstyle | 9 | Include the Playstyle line (Learning / Fun (Relaxed) / Fun (Serious) / Expert) in the chat summary. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 17 | General | Notifications | Chat summary | `notify.showTeleport` | bool | Teleport spell | 14 | Include a Teleport line in the chat summary, with the dungeon's teleport spell link (and a "not learned" tag if you don't have it). Skipped silently when the dungeon has no known teleport. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (NOTIFY_ROWS) | the chat summary |
| 18 | General | Notifications | Chat summary | `notify.showClickLink` | bool | Details link | 12 | Include the clickable "Click here to view details" link in the chat summary; it re-opens the popup. Disable if you only want the summary lines. Default: on. Needs Print to chat. | true |  | disabledIf | host | core/WhatGroup.lua (ShowNotification) | the chat summary |
| 19 | General | Notifications | Popup window | `frame.autoShow` | bool | Open on join | 12 | Open the group info popup automatically when joining. With this off, you can still open it with /wg show, or with the link in the chat summary when that is printed. Default: on. | true |  | solo | host | core/WhatGroup.lua (_TryFireJoinNotify) | the popup |
| 20 | General | Notifications | Popup window | `frame.width` | number | Width (px) | 10 | Width of the group info popup, in pixels. Tick Test mode on General > Master controls to see the popup while you size it. Default: 420 px. Multiplied by Master scale on General > Master controls. | 420 | 320 / 700 / 10 | fmt %d px | host | modules/Frame.lua (popupSize) | the popup |
| 21 | General | Notifications | Popup window | `frame.height` | number | Height (px) | 11 | Height of the group info popup, in pixels. Tick Test mode on General > Master controls to see the popup while you size it. Default: 280 px. Multiplied by Master scale on General > Master controls. | 280 | 200 / 520 / 10 | fmt %d px | host | modules/Frame.lua (popupSize) | the popup |
| 22 | General | Window |  | `window.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | true |  |  | FadeRows (options-ui-§24) | the library's fader, through RegisterFade | the popup (fade in only) and the tool windows |
| 23 | General | Window |  | `window.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | FadeRows (options-ui-§24) | the library's fader, through RegisterFade | the popup (fade in only) and the tool windows |
| 24 | General | Window |  | `window.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf | FadeRows (options-ui-§24) | the library's fader, through RegisterFade | the popup (fade in only) and the tool windows |
| 25 | General | Window |  | `window.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy and skin picker windows. Separate from Master scale. Default: 1. | 1 | 0.5 / 2 / 0.05 |  | FadeRows (options-ui-§24) | the library's fader, through RegisterFade | the tool windows |
| 26 | General | Skin (key `Appearance`) |  | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 27 | General | Skin (key `Appearance`) |  | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes the popup and the settings pages right away. | ka0s |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 28 | General | Skin (key `Appearance`) |  | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. The popup still wears the skin. | true |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 29 | General | Skin (key `Appearance`) |  | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 30 | General | Skin (key `Appearance`) |  | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. | "" |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 31 | General | Skin (key `Appearance`) |  | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. | "" |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 32 | General | Skin (key `Appearance`) |  | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. The popup is window text. | hud |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |
| 33 | General | Skin (key `Appearance`) |  | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false |  | skipRender | host row, drawn by the library's Skin tab | core/SkinSetup.lua | the popup, the tool windows and the settings pages |

Not schema rows: the *Reset position* and *Reset all settings* buttons (library), the *Test notification* button
(`settings/Panel.lua:319`), the *Skin* tab's controls, the *Toggle group popup* key row, the landing page and the
*Profiles* page. The header Defaults on General is *Reset all settings* and uses the library's text for it. No control is drawn
twice.

## Elements a player sees

Marks: `R` a settings row, `T` a skin token, `L` a library field, `K` a row in the test kit's typed-value list, `F` a row of
`docs/settings-panel.md`'s `## Fixed by design` table, `—` neither covered nor registered. No `—` is left.

| # | Element | Where | Value today | Kind | Mark |
|---|---|---|---|---|---|
| E1 | Popup width and height | `modules/Frame.lua:856` | 420 by 280 px | size | `R:frame.width`, `R:frame.height` |
| E2 | Popup scale and opacity | `modules/Frame.lua` (ApplyFrameScale, ApplyFrameAlpha) | 1, 100% | size | `R:scale`, `R:alpha` |
| E3 | Popup position | `modules/FrameLayout.lua:210`, `modules/Frame.lua` (anchorDefault) | dragged; starts a quarter of the screen above center | position | the drag, `R:locked`, *Reset position* |
| E4 | When the popup may show | `modules/Frame.lua` (visibilityAllows) | Always | what shows | `R:visibility` |
| E5 | Popup background, border, title and fonts | `modules/FrameSkin.lua:110` | the skin's | look | `T` (`win.*`, `title.*`, `font.*`) |
| E6 | Popup label, value and placeholder colors, and the brand in the title | `modules/FrameSkin.lua:76-108` | gold, white, gray | look | `T:wg.label`, `T:text.highlight`, `T:wg.placeholder`, `T:wg.brand` |
| E7 | Which rows the popup shows | `modules/Frame.lua:977` | all seven | what shows | `F` |
| E8 | Spacing inside the popup: label column, row gap, margins, title bar, *Close* button, teleport button | `modules/FrameLayout.lua:22`, `:23`, `:126`, `:199`, `:290`, `:342` | 72, 18, 14, 30, 90 by 24, 24 px | window geometry | `F` |
| E9 | Teleport button while not ready | `modules/Frame.lua:955` | gray, 50% opacity | look | `F` |
| E10 | The teleport countdown beside the button | `modules/Frame.lua:687`, `:713` | text, once a second | what shows | `F` |
| E11 | Popup layer | `core/Constants.lua:36` | Dialog | layer | `F` |
| E12 | Popup fade in | `modules/Frame.lua:875` | 0.2 seconds | look | `R:window.fade`, `R:window.fadeIn` |
| E13 | Popup closing at once, with no fade | `modules/Frame.lua:875` | no fade out | behavior | `F` |
| E14 | Header marks: lock, settings, close | `modules/FrameLayout.lua:63` | drawn | window chrome | `T` for the look; the set is the standard's |
| E15 | Test and preview strips | `modules/FrameLayout.lua:143` | shown with sample data | what shows | `L` (`W.TestStrip`); must show (preview-mode) |
| E16 | Chat summary on or off | `core/WhatGroup.lua:892` | on | what shows | `R:notify.enabled` |
| E17 | Chat lines Instance, Type, Leader, Role, Playstyle, Teleport, link | `core/WhatGroup.lua:857` | on | what shows | `R:notify.show*` |
| E18 | Chat line Group (the listing's title) | `core/WhatGroup.lua` (NOTIFY_ROWS) | on | what shows | `R:notify.showGroup` |
| E19 | Chat headline *You have joined a group!* | `core/WhatGroup.lua:902` | always printed | what shows | `F` |
| E20 | Chat summary colors: gold labels, green link | `core/WhatGroup.lua:810`, `:918` | FFD700, 00FF7F | look | `F` |
| E21 | Chat summary's fallback spell link and gray teleport tag, and the gray test mode refusal | `core/WhatGroup.lua:830`, `:844`, `modules/Frame.lua:1111` | typed | look | `K` (chat is not skinned) |
| E22 | Teleport tooltip | `modules/Frame.lua:607` | the game's spell tooltip beside the popup | what shows | `n/a`, the game's own content |
| E23 | Minimap button | `core/LauncherSetup.lua:109` | shown | what shows | `R:global.minimap.shown` |
| E24 | Minimap tooltip and menu | `core/LauncherSetup.lua` | the library's | what shows | `L`; fixed by the launcher rules |
| E25 | Debug console, copy window, skin picker size | the library | 1 | size | `R:window.toolScale` |

## Knobs the addon decides by

| # | Knob | Where | Value today | Mark |
|---|---|---|---|---|
| K1 | Wait before the chat summary and the popup | `core/WhatGroup.lua:1020` | 0 seconds | `R:notify.delay` |
| K2 | Popup opens on join | `core/WhatGroup.lua:1046` | on | `R:frame.autoShow` |
| K3 | How long the popup stays up | `modules/Frame.lua:482` | until the player closes it | `F` |
| K4 | Which joins it reports | `core/WhatGroup.lua:997` | every group joined through the Premade Group Finder | `F` |
| K5 | How long the group's details are kept | `core/WhatGroup.lua:1081` | until the player leaves the group or reloads | `F` |
| K6 | Which chat window the summary prints to | `core/CoreSetup.lua` (the library's printer) | the default chat window | `F` |
| K7 | A popup asked for in combat | `modules/Frame.lua:1257` | waits for combat to end | `F` |
| K8 | Skin picker at login | `core/SkinSetup.lua:436` | 2 seconds in | `F` |
| K9 | Which sample test mode shows | `modules/Frame.lua:1180` | the full sample; `sparse`, `long` and `raid` by command | `F` |

No sound is played and nothing is sent to a chat channel. Nothing reads a setting in an `OnUpdate` or per frame, so no knob is
marked `hot`.
