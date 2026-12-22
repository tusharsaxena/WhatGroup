# Skins

How WhatGroup wears a LibKa0s skin. A Tier 3 doc (see
[ARCHITECTURE.md → Documentation map](./ARCHITECTURE.md#documentation-map)); the hub keeps a summary
under [`## Skins`](./ARCHITECTURE.md#skins).

WhatGroup wears a LibKa0s skin (skinning-§1 to §3; Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, items WG-01 to WG-04). Everything the addon draws paints
through the `LibKa0s-Skin-1.0` facade with the folder name, `"WhatGroup"`, as its **owner**, and no
surface carries a typed look value.

- **The seam.** `core/SkinSetup.lua` registers the owner at **file load** (so the EllesmereUI
  provider can offer it before EllesmereUI dispatches, skinning-§5), with the label `NS.BRAND_NAME`,
  the read and write seams `NS.SkinChoice` / `NS.WriteSkinChoice` (both through `Helpers.Get` /
  `Helpers.Set`, the one write seam) and three **owner tokens**: `wg.brand` and `wg.label` (the
  popup's FFD700 gold, following `title.text` and `text.heading`) and `wg.placeholder` (its 888888
  gray, following `text.disabled`). Each keeps Ka0s Default's exact pixel and follows its role token
  under every other skin (the rollout's X1, X2 and X12). It publishes `NS.Skin` (the owner's facade),
  `NS.SkinPaintAce` / `NS.SkinPaintAceTree`, and `NS.ApplySkinChoice` /
  `NS.ApplySkinIgnore` / `NS.ApplySkinOverride` / `NS.ApplySkinOutline`. Its degraded arm answers
  every facade name from `NS.SKIN_FALLBACK`, a host copy of the Ka0s Default tokens the addon reads,
  which `tests/test_skinsetup.lua` holds to the library's values; `tests/test_surface_parity.lua`
  holds the degraded facade to the live one key for key.
- **The stored choice.** Eight profile keys under `skin.*` ([schema.md](./schema.md)): `source`
  (`ka0s` or `eui`) and `skin`, whose default is `NS.DEFAULT_SKIN`, `Skin:DefaultSkin()` read once
  at file load (skinning-§2: Ka0s Default on Retail, `ka0s` without the library), the Scope's `ignorePanel` (on in a new profile: the settings pages
  stay the client's) and `ignoreFonts`, the two overrides `font` and `texture` (an LSM key each, `""`
  for the skin's own), the Font outline `outline` (`all`, `hud` or `off`; LibKa0s v1.82.0) and
  `pickerSeen`. All are `skipRender` schema rows on the **Appearance** group,
  drawn by the library's **Skin** tab (`Helpers.AppearanceTab`, key `Appearance`) on the General page,
  after Notifications and before Keybindings ([settings-panel.md](./settings-panel.md#the-skin-tab)).
  New keys with defaults, so no migration is owed. WhatGroup has **no HUD**, so there are no style
  settings, no `fromSkin` companions and no HUD style reset (owner ruling O2 has nothing to reset
  here). For the same reason the font-setting minimum (size, color, flags, shadow; ruling D-07) and
  the HUD size scale (`S.HudFontSize`, D-09) reach nothing here: the addon stores no font setting,
  and the degraded facade's `FontFlags` and `HudFontSize` exist only to keep it whole.
- **Repaint flow.** `NS.ApplySkinChoice` runs right after `AceDB:New` in `OnInitialize` and on every
  profile event (`core/WhatGroup.lua`'s `reloadProfile`), applying the stored Scope, overrides and outline with
  the stored skin, and from each Skin tab row with only its own half (the reason is in
  `core/SkinSetup.lua`'s header). It calls `Skin:SetChoice`, which repaints every frame recorded for
  this owner and then fires `NS.Skin.OnLooksChanged`. No reload, no OnUpdate, no events.
- **The popup.** `modules/FrameSkin.lua` owns its look: the window through `NS.ApplySkin(f, nil,
  addonName)` (the skin's Shell: body, edge, title color; no line under the title, R4-SEP), the title bar through
  `S.TitleBar` (`title.bg`; the Shell then runs with `noTopBar`, so the band draws once), the
  header through `S.Header` on the library's band (LibKa0s R5-L3: the bar takes the band's rect, in
  by Shell's inset and `title.height` high, and the title is anchored by `title.align` to the band's
  middle at y 0, in every skin; since LibKa0s v1.138.0, #140, the title is laid between the band's
  ends and the header marks, so it stays centered while it fits and ends in an ellipsis before the
  marks otherwise), the teleport icon's edge through `S.IconBorder` with
  `fromSkin` on the icon's Texture, which also crops the spell art 0.08 a side (the library's
  `ICON_CROP`, skinning-§11, LibKa0s v1.138.0; no hand-written crop in this addon); the library hangs the edge on a plain child of the secure button; the labels in `wg.label`, the values in `text.highlight`, the placeholders and the teleport note in
  `wg.placeholder`, and **Close** as the skin's `Button` (the flat control under Ka0s Default too,
  inventory D4). Its `OnLooksChanged` hook does the two things the library cannot replay: it re-sets
  the title, whose "WhatGroup" span is the facade's `S.Escape("wg.brand", …)`, and it re-anchors the
  **secure teleport button** beside its label, because a skin's font moves the label and the offset
  is read from where the label renders. `SetPoint` on the secure button is refused in combat, so the
  anchor waits on the popup's combat-end queue (key `teleportAnchor`). While the addon stands down
  the re-anchor is skipped, because the stand-down wiped that queue and nothing drains it, and
  `NS.StandUp` re-anchors once on the way back up. Nothing on a skin switch runs
  `PopulateFields` or `ConfigureTeleportButton`.
- **The first-run skin picker.** `NS.MaybeShowSkinPicker` shows the library's picker
  (`Helpers.SkinPicker`, `NS.SkinPickerSpec`) while the profile's `skin.pickerSeen` is false (owner
  ruling O3): two seconds after `OnEnable` through the addon's AceTimer, and after every profile
  event. Never while the addon stands down; in combat it waits on the popup's combat-end queue (key
  `skinPicker`). A pick previews; Apply, the gear and another addon's Apply to all save through
  `NS.WriteSkinChoice`; the close mark and Escape put the stored skin back. Only the player's close
  writes `pickerSeen`; `NS.HideSkinPicker` (the stand-down, and first on every profile event) takes
  it down without writing. **The preview** (R6-PV; LibKa0s OptionsSkinPicker minor 11,
  `spec.preview` with `mode = "test"`): a picker that shows while the popup is off screen and test
  mode is off turns test mode on; the eye toggles it, lit while on and dimmed while off; every close
  (Apply, the gear, the close mark, Escape, `NS.HideSkinPicker`) puts back the state it opened with.
  Each enter and exit is the session row `/wg test on|off` writes (`Helpers.Set("state.testMode")`),
  so the Master controls box and the launcher follow and the combat refusal still prints; a refused
  enter moves nothing and leaves nothing to undo. A real popup up at open is left alone; if the eye
  starts test mode over it, the exit shows it again, as `/wg show` does; every close drops that mark,
  so a test mode combat or the popup's Close ended cannot hand a later picker's eye a real popup that
  was never under it. The one-shot `onPreview`
  is gone.
  Since LibKa0s v1.81.0 the window is titled *Choose a skin*, and the addon's label (`NS.BRAND_NAME`,
  given as `RegisterOwner`'s `label`) has its own line above the dropdown, `frame.ownerLabel`, never
  cut off; `NS.SkinPickerSpec` passes no label of its own. Since LibKa0s v1.83.0 the window also
  carries the Skin tab's rows (Font, Texture, Font outline, the Scope): a change previews and writes
  nothing, Apply and the gear write what moved through the spec's `set`, `NS.WriteSkinChoice`, and a
  dismissal puts back what the window opened with.
- **Owners on every library surface.** The debug console and its copy window follow the owner
  through the DebugLog descriptor's `addonName` (no `skin` or `applySkin` is passed). They are
  windows, so they wear the skin whatever *Ignore settings panel* says; since LibKa0s v1.81.0
  *Ignore fonts* reaches the console's title-bar labels too, and their resize grips take the
  skin's `icon.grip` (the client's art under Ka0s Default and WoW Default). The settings
  chrome through the Options instance's `addonName`; the **Test notification** button
  (`settings/Panel.lua`) through `NS.SkinPaintAce`, and the Profiles page's AceConfigDialog tree
  (`settings/Profiles.lua`) through `NS.SkinPaintAceTree` after every `Open`. The library's release
  chain hands both back to AceGUI's pool stock; the addon sets no `OnRelease`.
  `tests/test_skin_tools.lua` pins each.
- **The EllesmereUI provider.** The library's (`SkinEUI.lua`); `EllesmereUI` is an `OptionalDeps`
  entry. With source `eui` and its gate holding, EllesmereUI paints the vocabulary it has; otherwise
  the addon wears its Ka0s skin and the Skin tab names the failing condition. Ka0s to EllesmereUI
  applies live; EllesmereUI back to Ka0s asks for a reload.
- **The gates.** The kit's `tests/_kit/test_skin_values.lua` (kit revision 50, anti-pattern #107)
  fails on a typed color or texture outside its categories and the rows in `tests/run.lua`, each
  naming a cause. Those rows are **chat output** only (cause L13): chat is not a skinned surface, so
  the chat summary's spell-link fallback and teleport tag and the test-mode refusal stay as they are.
  Its `tests/_kit/test_skin_switch.lua` fails a surface `tests/skin_surfaces.lua` declares that does
  not change under a probe skin, each setter family on its own since kit revision 58. The popup's
  window and its Close button draw skin art, so they declare `expect = "texture"`; no surface holds
  a StatusBar or a family a ruling keeps fixed.
- **What stays Blizzard's** (skinning-§7): the secure teleport button and its spell icon (no edge is
  added to a protected frame, D5), the cooldown swipe, the spell tooltip, the StaticPopups, the
  launcher's menu and the LibDBIcon button, and the `SettingsPanel` chrome. The library-absent path
  draws the popup through `core/CoreSetup.lua`'s fallback, in the `win.bg` and `win.border` of
  `NS.SKIN_FALLBACK` (`core/SkinSetup.lua`), the one host copy of Ka0s Default's tokens.
