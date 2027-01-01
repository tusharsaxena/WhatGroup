# Smoke tests — Ka0s WhatGroup

These are the in-client checks the headless suite cannot make: AceGUI rendering, the secure teleport
button, taint, combat lockdown, what the client's own strings look like, and art that draws nothing
when it is wrong. `lua tests/run.lua` and `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` cover the logic ([testing.md](./testing.md)).
Start each session from a `/reload` with the settings at their defaults (`/wg resetall` → **Yes**)
and run with BugGrabber installed or `/console scriptErrors 1` set, or a taint check cannot fail
visibly. Turn debug logging on (`/wg debug on`) only where a step says so; it is session-only and
off after every `/reload`. Record each check on its `Result:` line (pass, or what you saw, plus the
date and client build). IDs are `<THEME>-<n>`, stable across edits: a retired check keeps its
number out of use rather than handing it to a new one.

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1 – INSTALL-5 | [Install](#install) | Cold load, `/reload`, the GameMenu Logout taint check, patch day |
| SLASH-1 – SLASH-13 | [Slash commands](#slash-commands) | Help, alias, the schema CLI, reset verbs, `show` with nothing captured, `lock` and `unlock` (`/wg skin` is SKIN-27) |
| PANEL-1 – PANEL-25 | [Settings panel](#settings-panel) | Landing page, the General tab strip, widgets, Defaults, the frame rows, raw-key trap, the pooled strip, the folder name on the Options descriptor, the item 020 layout and wording, the kept tab bodies, the Group line's checkbox |
| PROFILE-1 – PROFILE-14 | [Profiles](#profiles) | The Profiles page, `/wg profile`, persistence, what a switch leaves alone, the page in combat |
| STATE-1 – STATE-8 | [Enable and disable](#enable-and-disable) | The stand-down, refusals while disabled, the way back, the chat-link callback |
| COMBAT-1 – COMBAT-16 | [Combat](#combat) | Reset popup and Settings registration in combat, the reset refused when accepted in combat, Close and ESC in combat, the visibility gate on combat edges, a soft-hidden popup's mouse-dead controls and its residual, the visible popup's drag refused in combat |
| POPUP-1 – POPUP-16 | [The popup](#the-popup) | `/wg test notify`, reopening, the chat link, ESC, drag, position, the window chrome, the Role row at the minimum height, the popup's layering, the body-mouse probe, the title bar's settings and close marks, its lock mark and its face after many toggles |
| TEST-1 – TEST-20 | [Test mode](#test-mode) | The sample popup, its checkbox and verb, every way it ends, the sample role, the sample leader, the amber strip under the title bar, the sparse sample, the sample's game content on the live client, the long sample cut off at the popup's edge, no real character name, the one-shot preview's strip, the raid sample |
| TELE-1 – TELE-10 | [The teleport button](#the-teleport-button) | Casting, not learned, the cooldown display and its ticker, the rows the 2026-11-15 seed validation moved, where the spell tooltip opens, and what the leave hides |
| LFG-1 – LFG-9 | [Real Group Finder flow](#real-group-finder-flow) | A real application, its details link, concurrent applications, leaving, the signed-up role, a loading screen while an application is out |
| LAUNCH-1 – LAUNCH-20 | [The launcher](#the-launcher) | The AddOns icon, the minimap button, its menu and tooltip, broker displays, the Show window key binding |
| DIAG-1 – DIAG-37, WT-1 | [Debug console and diagnostics](#debug-console-and-diagnostics) | The console window, logging, the buffer, shared art, `/wg diagnostics` and the logging it turns on, resizing the console and its copy window, the console's Diagnostics link, the library's own lines in the console, the console's fold to its title bar, the popup's [TIMING] lines and the timing section, the debug review's new lines |
| SKIN-1 – SKIN-47 | [Skins](#skins) | Ka0s Default as before but for its face, title band, Close button and teleport icon edge; the Skin tab; each skin live on the popup; the teleport button beside its label; fonts, corners, the settings panel's Scope, the debug console; what stays Blizzard's; EllesmereUI on and off; copy, profiles, combat, the overrides; the first-run skin picker; other addons unchanged; the popup without the library; the Font outline, no font settings of its own, `/wg skin`, width parity across skins, the picker and the overrides; every media picker previewing its entries; the one picker every media row draws; a stored pick of the deleted Friz; a dropdown's list closing on an outside press; the dark gold title band, no line under it and the icon's outline; the popup built with no divider; the teleport icon keeping the window outline beside HUD icons; the teleport icon cropped 0.08; the bounded popup title |
| FADE-1 – FADE-11 | [Window fade](#window-fade) | The General > Window tab, the popup's fade-in and its close at once, a double toggle, 0 s and the setting off, the opacity it fades to, a close in combat mid-fade, the library windows that fade out; Tool window scale, a composed row's default sentence and the windows the scale's tooltip names |
| DEGRADED-1 – DEGRADED-5 | [Library-absent install](#library-absent-install) | Running with `libs/LibKa0s` missing |
| LOC-1 – LOC-6 | [Non-English client](#non-english-client) | A deDE or frFR client, and the `IsSpellKnown` readers |

## Before you start

- **Tools.** A training dummy to start and end combat on demand; a Mythic+ teleport you have
  learned and one you have not (`/wg test notify` uses Windrunner Spire, `Path of the Windrunners`);
  a second character on the same account; for the LFG theme, a live Group Finder.
- **When to run what.**

  | Occasion | Run |
  |---|---|
  | A non-trivial commit | The theme the change touches, plus INSTALL-3 and INSTALL-4 when it touches hooks, the popup, the panel or the StaticPopup table |
  | An `## Interface:` bump | INSTALL-1 to INSTALL-5, COMBAT-1, COMBAT-2, POPUP-1, POPUP-3 to POPUP-5, TELE-1 to TELE-4, TELE-6, COMBAT-6 to COMBAT-10, COMBAT-12, LFG-1 and LOC-5. If a Blizzard API broke, [data-flow.md → Captured info](./data-flow.md#captured-info) lists every field the capture reads |
  | A `libs/` refresh | INSTALL-2, PANEL-1, PANEL-2, POPUP-1. If an Ace3 module was added or removed, match `WhatGroup.toc`'s lib block to the folders (AceConfig's `.xml` must stay below AceGUI's, and `LibKa0s.xml` loads last) |
  | A LibKa0s re-vendor, or a change to a seam file | The row above, plus PANEL-4, PANEL-5, PANEL-14 to PANEL-19, SLASH-9 to SLASH-11, POPUP-6 to POPUP-8, DIAG-11 to DIAG-16, DIAG-19, DIAG-25 to DIAG-34 and all of DEGRADED |
  | A change to the look of a surface, to `core/SkinSetup.lua` or `modules/FrameSkin.lua`, or a re-vendor that moves the Skin major | SKIN-1, SKIN-3, SKIN-4, SKIN-8 and SKIN-10, plus the SKIN checks for what changed |
  | A release | The release pass below; the whole suite for a release carrying feature work |

- **Release pass.** INSTALL-3, INSTALL-4, COMBAT-2, SLASH-1, SLASH-2, SLASH-9, SLASH-11, PANEL-5,
  PANEL-14 to PANEL-19, PROFILE-3, PROFILE-4, PROFILE-6, POPUP-1, POPUP-7, COMBAT-7, COMBAT-9 to
  COMBAT-11, TEST-2, TEST-6, TEST-7, TELE-1 to TELE-4, LFG-1, LFG-2, STATE-7, STATE-8, LAUNCH-2 to
  LAUNCH-4, LAUNCH-11, DIAG-5, DIAG-12, DIAG-17 to DIAG-22, and the whole non-English pass, LOC-1
  to LOC-6.
  These run on every release, signed off or not.

## Install

- **INSTALL-1. Cold load.** Quit the game completely, launch, log in to any character and open
  chat → no Lua error and no `[WG]` debug chatter: logging is off by default and nothing routes
  to the console until `/wg debug on`. Result: pass (owner-marked 2026-10-10)
- **INSTALL-2. `/reload` health.** `/reload` and watch chat → no Lua error and no taint warning.
  Result: pass (owner-marked 2026-10-10)
- **INSTALL-3. GameMenu Logout on a clean boot (critical).** `/reload`, run nothing, press **ESC**,
  click **Logout**, then cancel the countdown → the countdown starts normally, with no Lua error and
  no `ADDON_ACTION_FORBIDDEN ... 'callback()'` line. `Settings.Register` runs at `OnEnable`, so this
  is the case that proves the login-time registration adds nothing to the secure chain. If it
  fails, see [midnight-quirks.md → Lazy popup and secure button (GameMenu Logout taint)](./midnight-quirks.md#lazy-popup-and-secure-button-gamemenu-logout-taint).
  Result: pass (owner-marked 2026-10-10)
- **INSTALL-4. GameMenu Logout after each surface (critical).** Repeat INSTALL-3's ESC → Logout →
  cancel after each of these: `/wg test notify`; `/wg config`; `/wg resetall` →
  **Yes** (the lazy `StaticPopupDialogs["WHATGROUP_RESET_ALL"]` write); a click on the popup's
  teleport button; applying to a real Group Finder listing → the same clean countdown every time.
  ESC in combat is COMBAT-7's last step and `/wg disable` + `/wg enable` is STATE-7. Result: pass (owner-marked 2026-10-10)
- **INSTALL-5. Patch day.** After bumping `## Interface:` in `WhatGroup.toc`, log in on the patched
  client and open the AddOns list → no "out of date" warning on WhatGroup. Result: pass (owner-marked 2026-10-10)

## Slash commands

- **SLASH-1. Help and the long alias.** `/wg help`, then `/whatgroup help` → both print the same
  index, every line tagged `[WG]`: a header `v<version> — slash commands (/whatgroup is an alias
  for /wg)` with **no** trailing colon, then one row per command, eighteen in all, including
  `version`, `profile` and `diagnostics`, `lock` and `unlock` right after `test` (AF-HDR-WG), and
  `skin — Choose a skin: open the skin picker` right after `config` (LibKa0s v1.82.0). Result:
- **SLASH-2. Bare `/wg` and `/wg config`.** `/wg`, close the panel, then `/wg config` → each opens
  Settings on the **Ka0s WhatGroup** landing page with the **General** and **Profiles**
  subcategories visible in the sidebar. No help index prints. Result: pass (owner-marked 2026-10-10)
- **SLASH-3. `/wg version`.** → prints `[WG] v<version>` on its own line, matching the TOC's
  `## Version`. Result: pass (owner-marked 2026-10-10)
- **SLASH-4. `/wg list`.** → a green **Available settings** header, azure `[section]` group
  headers, and each row as `key = value` with a gold key and white value. Result: pass (owner-marked 2026-10-10)
- **SLASH-5. `/wg get enabled`.** → `enabled = true`, gold key and white value. Result: pass (owner-marked 2026-10-10)
- **SLASH-6. `/wg set` a number.** `/wg set notify.delay 2.5`, then `/wg get notify.delay` → both
  print `notify.delay = 2.5s`. `/wg reset notify.delay` afterwards. Result: pass (owner-marked 2026-10-10)
- **SLASH-7. `/wg set` toggle.** `/wg set notify.enabled toggle`, `/wg get notify.enabled`, then
  the toggle again → the value flips each time and ends where it started. Result: pass (owner-marked 2026-10-10)
- **SLASH-8. An enum refuses a bad value.** `/wg set visibility nonsense` → refused, naming the
  four legal values; `/wg get visibility` is unchanged. Result: pass (owner-marked 2026-10-10)
- **SLASH-9. Bare `/wg reset` resets nothing.** `/wg set notify.delay 3`, then `/wg reset` with no
  argument → three lines: `/wg reset now takes a setting PATH.`, how to reset one setting
  (`/wg reset <path>`), and how to reset everything (`/wg resetall` or the **Defaults** button).
  `/wg get notify.delay` still reads `3.0s`. Result: pass (owner-marked 2026-10-10)
- **SLASH-10. `/wg reset <path>`.** With `notify.delay` at 3, `/wg reset notify.delay` → that row
  goes back to its default with no confirmation, and nothing else moves (`/wg list`). Result: pass (owner-marked 2026-10-10)
- **SLASH-11. `/wg resetall`.** Change two settings, then `/wg resetall` → the same confirmation
  popup the **Defaults** button raises (PANEL-5). **No** changes nothing; **Yes** puts every
  setting back to its default. Result: pass (owner-marked 2026-10-10)
- **SLASH-12. `/wg show` with nothing captured.** After a `/reload`, before any group or test,
  `/wg show` → `No group info available. Use /wg test to preview.` and no popup. Result: pass (owner-marked 2026-10-10)
- **SLASH-13. `/wg lock` and `/wg unlock` (AF-HDR-WG).** `/wg test` (the sample popup) → `/wg lock`
  → chat prints `locked = true` on one `[WG]` line, the popup's title bar no longer drags, the
  **Lock frame** checkbox on Master controls reads ticked, and the popup's header lock mark shows the
  closed padlock. `/wg lock` again → `locked = true` again, still locked (not a toggle).
  `/wg unlock` → `locked = false`, the title bar drags again, the checkbox clears and the mark shows
  the open padlock. `/wg disable`, then `/wg unlock` → the one `WhatGroup is disabled` refusal line
  naming `/wg enable`, and nothing changes; `/wg enable` afterwards. Fail: a second line, a verb
  that toggles, a checkbox or mark that disagrees with the verb, or a write while disabled. Result:

## Settings panel

- **PANEL-1. Landing page.** `/wg config` → the logo renders, the one-line notes are visible, then
  a **Slash Commands** heading and one row per command, each `/wg <verb> — <description>` with a
  single space either side of the dash. The scrollbar is visible, grayed when the content fits.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-2. General page layout (SM-WG-LY).** Click **General** in the sidebar → a tab strip
  reading **Master controls | Notifications | Window | Skin | Keybindings**, left to right, with **Master controls**
  selected and drawn as the disabled (current) tab; a two-column grid under it and no group
  headings; **Defaults** in the top-right corner; hovering any widget shows its tooltip. **Master
  controls** reads, in order, *Enable WhatGroup | General visibility*, *Master scale | Master
  opacity*, *Lock frame | Debug console*, *Minimap button | Test mode*, then the **Reset position |
  Reset all settings** buttons. **Notifications**: *Notification delay (seconds)* alone at the top,
  with no heading over it; a **Chat summary** heading over *Print to chat* alone, then *Group | Instance*, *Type |
  Leader*, *Role | Playstyle*, *Teleport spell | Details link*; a **Popup window** heading over *Open on
  join* alone, then *Width (px) | Height (px)*; then the **Test notification** button. No **Timing**, **Chat**,
  **Popup**, **Text**, **Behavior** or **Layout** label is left anywhere. Each tab swaps the content rather
  than scrolling; clicking the current tab does nothing; the **Test notification** button shows on
  Notifications only and the reset pair on Master controls only. **Skin** is the library's tab
  (SKIN-2 walks it). (Amended by WG-05, 2026-10-29, the skinning rollout: the Skin tab; the
  2026-10-24 pass covered three tabs. Amended at the LibKa0s v1.130.0 re-vendor, 2026-12-09: the
  delay leads Notifications unheaded. Amended by FF-2, 2026-12-15, the window fade: the **Window**
  tab between Notifications and Skin, which FADE-1 walks; the 2026-12-10 pass covered four tabs.
  Amended by D-1 of `docs/settings/2026-12-30/`: *Group* leads the line toggles, so their pairs moved;
  the 2026-12-16 pass mark came off.)
  Result:
- **PANEL-3. Widget and CLI round-trip.** **Notifications** → untick *Open on join*, then
  slide *Notification delay (seconds)* to 3.0s; close Settings. `/wg get frame.autoShow` → `false`;
  `/wg get notify.delay` → `3.0s`. Reopen the Notifications tab, then `/wg set frame.autoShow on` with it
  open → the checkbox ticks in place, without a rebuild. Restore both. Result: pass (owner-marked 2026-10-10)
- **PANEL-4. A slider commits on release.** Drag *Notification delay (seconds)* slowly and watch the value
  → the stored value changes when you release, not on every frame of the drag. Reopen the page: it
  kept what you released on. Result: pass (owner-marked 2026-10-10)
- **PANEL-5. Defaults button.** Open **General** for the first time this session → the
  **Defaults** button appears a frame after the page, styled like every other button on it (a red
  stone Blizzard button means it was built before a UI skin hooked AceGUI). Change several
  settings, click **Defaults**, then **Yes** → every changed widget snaps back, `/wg list` shows
  defaults, and chat prints `[WG] all settings reset to defaults`. Result: pass (owner-marked 2026-10-10)
- **PANEL-6. Test notification button.** **Notifications** tab → **Test notification** → the same chat summary and popup as
  `/wg test notify` (POPUP-1); the button runs `WhatGroup:RunTest()`. Result: pass (owner-marked 2026-10-10)
- **PANEL-7. Popup size defaults and live resize.** On a profile that never touched them, the
  **Notifications** tab reads **Width (px)** `420 px` and **Height (px)** `280 px`. `/wg test notify`, leave the popup
  open, drag **Width (px)** to 600 and release, then **Height (px)** to 340 → the open popup resizes on
  release, its rows and teleport button stay anchored to its corners, and the Close button stays
  12px off the bottom edge. Result: pass (owner-marked 2026-10-10)
- **PANEL-8. Popup size clamps.** `/wg set frame.width 4000`, `/wg show` → drawn 700 wide, not off
  screen; `/wg set frame.height 10` → drawn 200 high. `/wg reset frame.width` and
  `/wg reset frame.height` → back to 420 × 280. Result: pass (owner-marked 2026-10-10)
- **PANEL-9. Master scale.** With the popup open, **Master scale** → 1.5 → the popup grows at once
  and `/wg get scale` reads `1.5`. `/wg set scale 40` → drawn at 2×, not 40×. `/wg set scale 1`.
  Result: pass (owner-marked 2026-10-10)
- **PANEL-10. Master alpha.** **Master alpha** → 40% → the popup fades at once. Restore 100%, pull
  a dummy, then `/wg set alpha 0.4` (the slider sits under the combat cover, COMBAT-4) → the popup
  fades in combat too, unlike scale. Drop combat and `/wg set alpha 1`. Result: pass (owner-marked 2026-10-10)
- **PANEL-11. Lock frame.** Drag the popup by its title bar, tick **Lock frame**, drag again → the
  first drag moves it, the second does nothing, and the same holds with **Test mode** ticked.
  Untick both; dragging works again. Result: pass (owner-marked 2026-10-10)
- **PANEL-12. Reset position.** Drag the popup somewhere odd, click **Reset position** → it jumps
  back to the shipped anchor (centered, raised a quarter of the screen). `/reload`, `/wg show` → it
  is still there, because the stored point was dropped too. Result: pass (owner-marked 2026-10-10)
- **PANEL-13. General visibility: Never.** Set *Never*, `/wg show` → nothing opens and nothing
  errors; `/wg test notify` prints the chat summary and shows no popup. Set *Always*, open the
  popup, then set *Never* with it open → it closes on the spot. Restore *Always*. Result: pass (owner-marked 2026-10-10)
- **PANEL-14. No raw keys on screen.** Read the landing page and every tab of **General**: every
  label, every tooltip (hover each), the tab labels and the **Defaults** button. `/wg debug`: the
  title, the `Debug: ON`/`OFF` toggle, the copy and clear controls, the `N / 3000 lines` counter,
  and the copy window's title; `/wg diagnostics` and its chat line. `/wg help`, `/wg list`,
  `/wg set notify.showLeader nonsense`, `/wg profile` → not one `SCREAMING_SNAKE_CASE` string
  anywhere. One means a library descriptor was handed `NS.L`, whose fallback answers every key
  with itself. Result: pass (owner-marked 2026-10-10)
- **PANEL-15. Pooled tab strip: labels.** `/wg config` → **General**, then cycle every tab three
  times, ending on the first → each tab shows its own label on every pass; a label carried over
  from another tab is a pooled button handed back half-dressed. Result: pass (owner-marked 2026-10-10)
- **PANEL-16. Pooled tab strip: selection.** During PANEL-15, watch the highlight → it is on the
  tab you pressed every time; a highlight on another button means `OnClick` was not re-set. Result: pass (owner-marked 2026-10-10)
- **PANEL-17. Pooled tab strip: band height.** During PANEL-15, watch the strip's band → its height
  never changes between passes. No headless case can pin this yet (the shared mock answers
  `GetHeight` with 0). Result: pass (owner-marked 2026-10-10)
- **PANEL-18. Pooled tab strip: body.** During PANEL-15, watch the content under the strip → it is
  always the selected tab's rows, never a panel still parented to the previous selection. Result: pass (owner-marked 2026-10-10)
- **PANEL-19. Pooled tab strip: a fresh build.** **ESC**, `/wg config` again, walk the strip once
  more → PANEL-15 to PANEL-18 hold on the second build, where a released frame can come back
  dressed for another tab. Result: pass (owner-marked 2026-10-10)
- **PANEL-20. The Options descriptor names the folder.** `/reload`, `/wg debug on`, then `/wg config`
  → no Lua error on load or on open, and the landing page, every **General** tab and the
  **Profiles** page render exactly as before. The console shows no `[Cfg] help art:` line: no list
  in this addon carries help, so the library never asks for the art (LibKa0s#42, CA-WG-NM). Result: pass (owner-marked 2026-10-10)
- **PANEL-21. The item 020 wording, and nothing lost (SM-WG-LY).** Note `/wg list` first. Then on
  **General**: hover **Defaults** → the same words as **Reset all settings**' tooltip (a reset of
  this profile, pointing at Profiles → Reset Profile), then `Key bindings are not changed.`
  Master controls: *General visibility* ends `Here, that is the group info popup.`, *Master scale*
  ends `Scales the group info popup; not changed in combat, applied on the next open.`, *Master
  opacity* ends `Opacity of the group info popup.`, *Lock frame* ends `Stops the group info popup
  being dragged by its title bar.`, and *Test mode* opens with the library's own sentence and ends
  `Untick Lock frame first if you want to move it.` Notifications: *Notification delay (seconds)* reads
  on one line and opens `How long to wait after you join`; every tooltip on the tab states its default,
  which matches the value on a fresh profile (`Default: 0 seconds.`, `Default: on.`, `Default: 420 px.`,
  `Default: 280 px.`), and no text follows it but the closing sentences named here; *Open on join* says
  the chat link works when the summary is printed; every line toggle says `chat summary`, never
  `chat notification` and ends `Needs Print to chat.`; *Width (px)* and *Height (px)* say `Tick Test
  mode on General > Master controls to see the popup while you size it.` and end `Multiplied by Master
  scale on General > Master controls.`; **Test notification**'s tooltip names `/wg test notify` and
  Test mode. Untick *Print to chat* → the eight line toggles gray out at once and each still shows its
  tooltip on hover; *Notification delay (seconds)*, *Open on join*, *Width (px)* and *Height (px)* stay
  live. Tick it → the eight come back, holding the values they had. Now `/reload` and `/wg list` again
  → the same paths, in the same sections, with the same values as before the change: no setting lost, no key moved, no default changed. (Amended by the
  settings rework 2026-12-09: the two tails and the dimmed line toggles; the 2026-10-24 pass covered
  the wording before them. Amended by D-3 of `docs/settings/2026-12-30/`: the delay's new label, the
  default sentences and *Open on join*; the 2026-12-10 pass mark came off.)
  Result:
- **PANEL-22. The landing page's command words (SM-WG-LY).** `/wg config` → the landing list reads
  `/wg show — Show the group info popup again`, `/wg config — Open the Ka0s WhatGroup settings`
  and `/wg resetall — Reset this profile to defaults`; `/wg help` prints the same three lines. The
  verbs themselves act as before. Result: pass (owner, 2026-10-24)
- **PANEL-23. No Sim mode box on the round 6 sim checkbox cut (R6-RV2; LibKa0s R6-SIM-L,
  OptionsCompose minor 19).** `/wg config` → General → **Master controls** → the rows end as
  before: *Lock frame* and *Debug console*, then *Minimap button* and *Test mode* side by side, then
  the reset pair. There is no *Sim mode* box, since WhatGroup has no simulation. Tick and untick
  *Test mode* → the sample popup opens and closes as before. Fail: a *Sim mode* box, a row moved or
  missing, or a Lua error. Result:
- **PANEL-24. The tab bodies are kept across switches (LibKa0s#160, IR-R-WhatGroup, LibKa0s
  v1.138.0).** General opts in (`keep = true` in `settings/Panel.lua`). `/wg config` → General →
  click through every tab in the strip twice → each tab draws at once on the second visit with its
  rows and values as left, scrolled to the top as a first visit is. Change a value with `/wg set`
  while another tab shows (`/wg set notify.delay 3`), then return to Notifications → the row shows
  the new value. Untick *Print to chat* on Notifications, switch to Master controls and back → the
  eight line toggles are still grayed. Switch profiles on the Profiles page, then return to General
  → every tab shows the new profile's values. Switch skins with the panel open → the panel repaints
  in the new skin with no row missing or doubled. Fail: a blank or half-drawn tab, a stale value or
  gray state, a row drawn twice, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **PANEL-25. The Group line has a checkbox (D-1 of `docs/settings/2026-12-30/`).** On a profile that
  never touched it, General → **Notifications** → *Group* is ticked, first under *Print to chat* and
  beside *Instance*. **Test notification** → the summary reads as POPUP-1 has it, *Group* first. Untick
  *Group*, **Test notification** → *You have joined a group!* is followed by *Instance*, every other line
  is as before, and the popup still shows its Group row. Untick *Print to chat* → *Group* grays out
  with the other line toggles. Tick both again. Result: pass (the owner's word, 2027-01-01)

## Profiles

Setup: on the Profiles page create `Alt` (creating a profile switches to it) and set its
**Notifications** → *Width (px)* to 600; create `My Main` (with the space); then choose `Default` again.

- **PROFILE-1. The Profiles page.** Settings → AddOns → **Ka0s WhatGroup** → **Profiles** → it is
  the last subcategory, below **General**; it has no **Defaults** button; its body is Ace's
  profile controls and nothing else, each under Ace's own line of explanation: **Reset Profile**,
  `Current Profile: Default` on a fresh install, **New**, **Existing Profiles**, **Copy From** and
  **Delete a Profile**. **Existing Profiles** also offers this character's, realm's and class's
  profile names beside `Default`, as Ace always does. Result: pass (owner-marked 2026-10-10)
- **PROFILE-2. A switch on the page.** With `/wg debug on` and the popup open (`/wg test notify`),
  choose `Alt` on the Profiles page → the popup resizes to 600 wide, **General** → **Notifications** reads
  600, and the console shows one `[Profile] switched to 'Alt'` line and no `[Set]` line. Result: pass (owner-marked 2026-10-10)
- **PROFILE-3. `/wg profile` lists.** `/wg profile` → a green `Profiles` header with no trailing
  colon, one indented row per profile sorted ignoring case (`Alt`, `Default`, `My Main`), the
  current one suffixed `(current)`, then `/wg profile <name> switches profile`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-4. `/wg profile <name>` switches.** With `/wg debug on` and **General** → **Notifications**
  open, `/wg profile Default` → `Switched to profile 'Default'.`; the open page re-reads its
  widgets at once (width 420); the Profiles page names `Default` as current; the console shows one
  `[Profile] switched to 'Default'` line and nothing from the verb itself. Result: pass (owner-marked 2026-10-10)
- **PROFILE-5. The current profile.** `/wg profile Default` again → `Already on profile
  'Default'.` and no `[Profile]` line. Result: pass (owner-marked 2026-10-10)
- **PROFILE-6. An unknown name is refused.** `/wg profile alt` → `No profile named 'alt'.`, then
  `Did you mean 'Alt'?`, then the list. `/wg profile Nope` → the refusal and the list with no
  did-you-mean. Open the Profiles page's profile dropdown → no `alt` and no `Nope`: a typo never
  creates a profile. Result: pass (owner-marked 2026-10-10)
- **PROFILE-7. Quotes and spaces.** `/wg profile "My Main"` → `Switched to profile 'My Main'.`;
  `/wg profile 'My Main'` and `/wg profile My Main` → `Already on profile 'My Main'.`. Result: pass (owner-marked 2026-10-10)
- **PROFILE-8. While disabled.** On `My Main`, `/wg disable`, then `/wg profile` → it lists with no
  disabled refusal. `/wg profile Alt` (whose *Enable WhatGroup* is still ticked) → it switches and
  the addon is running again with no `/wg enable` and no reload: `/wg show` answers normally and
  the Master controls checkbox reads ticked. `/wg profile "My Main"` → the addon stands down
  again. `/wg enable` afterwards. Result: pass (owner-marked 2026-10-10)
- **PROFILE-9. Not in combat.** Pull a dummy, then `/wg profile Alt` → `Can't switch profiles
  in combat.` and nothing switches (`/wg profile` still lists, with the same profile current).
  Result: pass (owner-marked 2026-10-10)
- **PROFILE-10. Settings persist.** `/wg profile Default`, `/wg set notify.delay 4.5`, `/reload`,
  `/wg get notify.delay` → `4.5s`. Log in on a second character on `Default` (the Profiles page
  names it) → still `4.5s`; switch that character to `Alt` → `Alt`'s own value. `/wg reset
  notify.delay` on `Default` afterwards. Result: pass (owner-marked 2026-10-10)
- **PROFILE-11. The popup position is account-wide.** Drag the popup to a corner, then
  `/wg profile Alt`, `/wg show` → the popup is where you left it: its position is
  `db.global.windows`, not a profile row. Result: pass (owner-marked 2026-10-10)
- **PROFILE-12. Copy and reset on the page.** With `/wg debug on`, on `Alt`, **Copy From**
  `Default` → one `[Set] copied profile 'Default' → 'Alt'` line and `Alt` now reads `Default`'s
  values. **Reset Profile** → one `[Set] reset profile 'Alt' to defaults` line, and the General
  widgets read defaults. Result: pass (owner-marked 2026-10-10)
- **PROFILE-13. Reset all settings touches one profile.** `/wg profile Default`,
  `/wg set notify.delay 2`; `/wg profile Alt`, `/wg set notify.delay 4`, then `/wg resetall` →
  **Yes** → `Alt` reads `0.0s`. `/wg profile Default` → still `2.0s`, and `/wg profile` lists the
  same three profiles. `/wg reset notify.delay` afterwards. Result: pass (owner-marked 2026-10-10)
- **PROFILE-14. The Profiles page in combat.** Open Settings → AddOns → **Ka0s WhatGroup** →
  **General**, pull a dummy, then click **Profiles** in the sidebar (the route that reaches it
  mid-fight; `/wg config` is refused, COMBAT-3) → the page is covered (*Settings are locked during
  combat.*), clicking its dropdowns and buttons does nothing, no profile changes, and at most one
  gray `settings are locked during combat` line prints for the fight. Drop combat with the page
  open → the cover lifts and the profile controls answer again, naming the current profile.
  Result: pass (owner-marked 2026-10-10)

## Enable and disable

- **STATE-1. Disabled is inert, not quiet.** `/wg set enabled false`, apply to a Group Finder
  listing and join → no capture, no chat summary, no popup. Still disabled, start and end combat,
  then join and leave a group → nothing appears, nothing is logged under `/wg debug on`, and no
  error names WhatGroup: the event registrations are gone, not gated. `/wg set enabled true`.
  Result: pass (owner-marked 2026-10-10)
- **STATE-2. Feature verbs refuse.** `/wg disable`, then `/wg show`, `/wg test on`,
  `/wg test notify` → each answers exactly one `[WG] Ka0s WhatGroup is disabled — enable it with
  /wg enable` line and does nothing else: no popup, no chat summary, and the *Test mode* checkbox
  stays unticked. Result: pass (owner-marked 2026-10-10)
- **STATE-3. Everything else answers while disabled.** Still disabled: `/wg help`, `/wg version`,
  `/wg list`, `/wg get enabled`, `/wg set notify.delay 2`, `/wg reset notify.delay`, `/wg debug`,
  `/wg profile` and a bare `/wg` → each answers normally and none is refused. `/wg help` prints
  the refusal line once, unindented, straight under its header, as a note on the index: the
  header, that line, then all fifteen rows. No other command here prints it. Result: pass (owner-marked 2026-10-10)
- **STATE-4. The Test notification button while disabled.** Still disabled, **Notifications** tab → **Test notification** → it
  previews as usual; it is the panel route that replaced `/wg test notify`'s old master-switch
  bypass. Result: pass (owner-marked 2026-10-10)
- **STATE-5. A typo while disabled.** Still disabled, `/wg shwo` → `unknown command 'shwo'`, then
  the help index with the refusal line under its header (as in STATE-3); never the refusal line
  alone. Result: pass (owner-marked 2026-10-10)
- **STATE-6. The way back.** Still disabled, **Notifications** → drag *Width (px)* to 600, then `/wg enable` and
  `/wg test notify` → it acts at once with no reload, and the popup opens 600 wide, the width you
  set while off. `/wg reset frame.width`. Result: pass (owner-marked 2026-10-10)
- **STATE-7. The chat-link callback comes back without taint (critical).** `/wg disable`,
  `/wg enable`, then ESC → **Logout** and cancel → no `ADDON_ACTION_FORBIDDEN` or
  `ADDON_ACTION_BLOCKED` naming WhatGroup, and the countdown starts normally. If it fails, the
  re-registration in `NS.StandUp` is the cause: revert it and record a slash-commands-§7 row
  under `docs/ARCHITECTURE.md` → `## Documented deviations`. Result: pass (owner-marked 2026-10-10)
- **STATE-8. The chat-link callback goes away.** `/wg test notify` (or a real join), click the
  summary's `[Click here to view details]` → the popup opens. Close it, `/wg disable`, click the
  same link → nothing: no popup, no hint, no error. `/wg enable`. Result: pass (owner-marked 2026-10-10)

## Combat

- **COMBAT-1. The reset popup in and out of combat (critical).** `/reload`, so nothing has raised
  the popup this session. Pull a dummy and, in combat, `/wg resetall` → **Yes**. The verb is not
  combat-refused, so this first raise makes `Settings.EnsureResetPopup`'s one `StaticPopupDialogs`
  write happen in combat (the **Defaults** button sits under the combat cover, COMBAT-4). The
  **Yes** is refused (COMBAT-16): at most one gray `settings are locked during combat` line, and
  nothing is reset. Drop combat, then **General** → **Defaults** → **Yes** → the popup shows and
  this time accepts. Out of combat, ESC → **Logout** → cancel → no "Interface action failed because
  of an AddOn" and no `ADDON_ACTION_FORBIDDEN` at any step. `Settings.EnsureResetPopup` writes one
  key into `StaticPopupDialogs` and never assigns the table itself. Result: pass (owner-marked 2026-12-10)
- **COMBAT-2. A `/reload` in combat registers Settings at combat end.** Pull a dummy, `/reload`
  mid-fight, and open Settings → AddOns while still in combat → **Ka0s WhatGroup** is missing.
  Leave combat and look again without running `/wg config` → it is there, with its **General**
  and **Profiles** subcategories. ESC → **Logout** → cancel → no Lua error and no taint line. Result: pass (owner-marked 2026-10-10)
- **COMBAT-3. `/wg config` in combat.** Pull a dummy, `/wg config` → a gray `[WG] cannot open
  settings during combat — Blizzard's category-switch is protected` and no panel. Result: pass (owner-marked 2026-10-10)
- **COMBAT-4. The panel locks in combat.** Open **General**, pull a dummy, then click any widget →
  the page is covered (*Settings are locked during combat.*), the click does nothing, and at most
  one gray `settings are locked during combat — changes are refused until it ends` line prints
  for the whole fight. Result: pass (owner-marked 2026-10-10)
- **COMBAT-5. Size and scale wait for combat end.** With the popup open, pull a dummy, then
  `/wg set frame.width 500` and `/wg set scale 1.5` (a CLI write is not combat-locked; the
  **Master scale** slider sits under the combat cover) → the open popup neither resizes nor
  rescales, with no error and no "action blocked". Drop combat, `/wg show` → width 500 and scale
  1.5 apply. `/wg reset frame.width` and `/wg set scale 1`. Result: pass (owner-marked 2026-10-10)
- **COMBAT-6. Close works in combat.** `/wg test notify`, pull a dummy, press **Close** → the popup
  goes at once, with no error and no chat line. Drop combat → it stays gone. Until combat ends the
  frame is invisible but present (alpha 0); COMBAT-13 checks its controls are mouse-dead.
  Result: pass (owner-marked 2026-10-10)
- **COMBAT-7. ESC works in combat (critical).** `/wg test notify`, pull a dummy, press **ESC** →
  the popup closes at once, the game menu does **not** open, and nothing in BugGrabber names
  WhatGroup (no `ADDON_ACTION_BLOCKED` on `WhatGroupFrame:Hide()`). Press **ESC** again in combat →
  the game menu opens; close it. Drop combat → the popup is really gone (its area catches no
  clicks) and does not spring back. Pull and drop combat again → still closed. Then ESC →
  **Logout** → cancel → no `ADDON_ACTION_FORBIDDEN`. Result: pass (owner-marked 2026-10-10)
- **COMBAT-8. A dismissed popup stays dismissed.** *General visibility* = *Always* (the default).
  `/wg test notify`, **Close**, pull a dummy, drop combat → the popup stays closed throughout.
  Repeat, closing with **ESC** instead → the same: ESC reaches the popup through the
  `WhatGroupFrameEscape` proxy and is exactly as durable as the button. Result: pass (owner-marked 2026-10-10)
- **COMBAT-9. *Only out of combat* follows the pull.** Set it, `/wg test notify`, then pull without
  closing the popup → it goes off screen on the pull, with no taint line. Drop combat → it comes
  back by itself, all seven rows still filled in (not "No data"). Result: pass (owner-marked 2026-10-10)
- **COMBAT-10. *Only in combat*.** Set it, `/wg test notify` out of combat → the chat summary
  prints and nothing shows; `/wg show` → nothing shows. Pull a dummy → no error; the popup does
  **not** open, because Show is protected in combat and a hidden frame cannot be revealed there
  (a known limitation, [frame.md](./frame.md)). If it does open, record that. If it did not, still
  in combat, `/wg show` → one line, `Popup deferred until combat ends.`, no popup and no error.
  Drop combat → nothing opens (out of combat the gate withholds the deferred show) and no popup is
  left behind. Restore *Always*. Result: pass (owner-marked 2026-10-10)
- **COMBAT-11. No capture, no popup on a combat edge.** *Only out of combat* set, `/reload` so
  nothing is captured, then pull and drop combat → nothing opens: an empty popup must never
  appear on a combat edge. Restore *Always*. Result: pass (owner-marked 2026-10-10)
- **COMBAT-12. A popup requested in combat is deferred.** With the popup closed, pull a dummy,
  `/wg test notify` → no error and no popup; chat prints the join summary (POPUP-1's nine
  lines), then one more line, `Popup deferred until combat ends.` Drop combat → the popup opens
  now, with that capture. Result: pass (owner-marked 2026-10-10)
- **COMBAT-13. A soft-hidden popup's controls are mouse-dead (SM-WG-ZS).** `/wg test notify`, pull
  a dummy, press **Close** → the popup goes. Still in combat, drag where its title bar was → nothing
  moves; click where its Close button was → nothing happens and no error. Clicks there do **not**
  reach what is underneath: the popup body and the 24px teleport button still catch clicks while
  soft-hidden, which is the documented residual (`docs/ARCHITECTURE.md`'s register; POPUP-10 is the
  probe that could lift it for the body). Drop combat → the owed Hide lands and clicks there reach
  the world again. Repeat with *General visibility* = *Only out of combat* and the popup up when the
  pull starts → the same. No `ADDON_ACTION_BLOCKED` at any step. Result: pass (owner, 2026-10-24)
- **COMBAT-14. A reopen in combat gives the controls back (SM-WG-ZS).** After COMBAT-13's
  **Close**, still in combat, press the Show window key (or the launcher's Show window) → the popup
  is back and its **Close** button works on the first click. Drop combat → the title bar drags
  again. Result: pass (owner, 2026-10-24)
- **COMBAT-15. A visible popup does not drag in combat (WHG-1).** **Lock frame** off, *General
  visibility* = *Always*, `/wg debug on`. `/wg test notify` and leave the popup on screen, pull a
  dummy, then press and drag the popup's title bar → it does not move, no error, nothing in
  BugGrabber names WhatGroup (no `ADDON_ACTION_BLOCKED` on `WhatGroupFrame:StartMoving()`), and
  the debug console shows `[Frame] popup drag refused: in combat`. Drop combat and drag again → the
  popup moves; `/reload` keeps the new position. If the client turns out to permit the move in
  combat, record that here: the guard is then only conservative. Result: owner reported pass (2026-12-25)
- **COMBAT-16. The reset popup accepted in combat resets nothing (options-ui-§2).** Out of combat,
  change *Notification delay (seconds)*, then **General** → **Defaults** → the confirmation shows;
  leave it up. Pull a dummy and click **Yes** → nothing is reset (the delay keeps its value), no
  `[WG] all settings reset to defaults` line, and at most one gray `settings are locked during
  combat` line this combat. With `/wg debug on`, the console shows one `[Cfg] reset all settings
  refused (in combat)`. Drop combat, **Defaults** → **Yes** → the reset runs and prints its line.
  Result: pass (owner-marked 2026-12-10)

## The popup

- **POPUP-1. `/wg test notify`.** → with the default toggles, chat prints:

  ```
  [WG] You have joined a group!
  [WG]   - Group: Test Group — Windrunner Spire +12
  [WG]   - Instance: Dungeons > Mythic+ > Windrunner Spire
  [WG]   - Type: Mythic+
  [WG]   - Leader: Mockshield-Mockrealm
  [WG]   - Role: <damage icon>Damage
  [WG]   - Playstyle: Fun (Serious)
  [WG]   - Teleport: [Path of the Windrunners]
  [WG]   - [Click here to view details]
  ```

  The Teleport row adds `(not learned)` or `(on cooldown)` when either applies; in a group where the
  leader assigned you a role, Role shows that one instead. The popup shows all seven rows (Group,
  Instance, Type, Leader, Role, Playstyle, Teleport); the teleport icon is at full alpha
  when the spell is learned and ready, desaturated at 50% otherwise. (Amended by AD-87-WG,
  2026-11-18: the Leader row is the shared sample tank, `Mockshield-Mockrealm`, where it read
  `Testadin-Silvermoon`; the 2026-10-10 pass mark came off.) The popup wears the amber preview strip
  under its title bar (TEST-19), and the title has no mode word. (Amended by TS2-1 of
  `docs/test-sim/2026-12-16/`.) Result: pass (owner-marked 2026-12-17)
- **POPUP-2. `/wg show` reopens.** Close the popup, `/wg show` → the same popup with the same data.
  Result: pass (owner-marked 2026-10-10)
- **POPUP-3. The test link.** Click `[Click here to view details]` in POPUP-1's summary → the popup
  reopens with the same data, with no ItemRef tooltip and no error. A test link does not stand in
  for a real join's (LFG-2). Result: pass (owner-marked 2026-10-10)
- **POPUP-4. ESC out of combat.** With the popup open, press **ESC** → the popup closes and the
  game menu does not open. **ESC** again → the game menu opens, because the escape proxy went down
  with the popup. Result: pass (owner-marked 2026-10-10)
- **POPUP-5. Drag.** Drag the popup by its title bar → the whole popup, teleport button included,
  moves; dropped near a screen edge it clamps on screen. Result: pass (owner-marked 2026-10-10)
- **POPUP-6. The position survives a reload.** Drag it somewhere, `/reload`, `/wg show` → it
  reopens where you left it, not re-centered. Result: pass (owner-marked 2026-10-10)
- **POPUP-7. The footer Close button.** → the word `Close` alone, centered, with no mark beside it.
  A mark means something draws `NS.Icon("close")` again, and the `standalone-windows` row in
  `docs/ARCHITECTURE.md` → `## Documented deviations` needs revisiting. Result: pass (owner-marked 2026-10-10)
- **POPUP-8. The shared window edge.** Open the popup and the debug console side by side → both
  wear the same edge: a hard 1px black outer border with a lighter gray line inside it. Result: pass (owner-marked 2026-10-10)
- **POPUP-9. The Role row at the minimum height.** `/wg set frame.height 200`, `/wg test notify` →
  all seven rows (Group to Teleport, Role fifth) fit above the Close button with nothing clipped or
  overlapping, and the teleport button sits beside the `Teleport:` label. `/wg reset frame.height`
  → the popup is 280 tall again. Result: pass (owner, 2026-10-02)
- **POPUP-10. The popup's layering, and the body-mouse probe (SM-WG-ZS).** Out of combat,
  `/wg test notify`, then click the popup's empty body over a unit or the world → the click stays
  on the popup (the body keeps the mouse); the title bar still drags it and **Close** still closes
  it. Open Settings → **Ka0s WhatGroup** → General, tick *Test mode* → the popup shows over the
  Settings panel and stays over it while you drag the Width slider. Open the debug console
  (`/wg debug`) where it overlaps the popup and click the console → the console comes to the
  front. **Probe (WHA-Z01's condition):** with the popup up, pull a dummy and, in combat, run
  `/run WhatGroupFrame:EnableMouse(false) print(WhatGroupFrame:IsMouseEnabled())`. Record whether
  the call is refused (an `ADDON_ACTION_BLOCKED` / *Interface action failed* in BugGrabber, and
  `true` printed) or not (`false` printed, no error). Drop combat and run
  `/run WhatGroupFrame:EnableMouse(true)` to put the body back. Not refused → the soft hide may take
  the body too (a follow-up change); refused → the residual stands. This is a probe: record what
  it showed, never mark it passed. Result: run (owner, 2026-10-24): reported
  passing; no observation text captured
- **POPUP-11. The popup after its regions moved (FX-WG-SIZE).** `modules/Frame.lua` gave its regions to
  `modules/FrameLayout.lua`, by a pure move. `/wg test notify` → the title, the six value rows, the
  `Teleport:` row with its button beside the label, and **Close**, each where it was. The title bar
  drags the popup, the teleport tooltip shows on hover, and **Close** closes it. Fail: a missing or
  shifted row, a button off its label, or a Lua error. (The title sits 2px higher since FS-WG-FIX:
  SKIN-1.) Result: Passed (owner, 2026-11-02)
- **POPUP-12. A repeated show keeps its colors (FX-WG-PERF).** A value now takes its color only when
  its token moves. `/wg show` with nothing captured → the rows read `No data` in gray. `/wg test
  notify` → the same rows read white, with no gray left on any row that has data. With it open, pick
  another skin → the values take that skin's text color at once. Close it and `/wg test notify`
  again → still that skin's color. Fail: data in the placeholder's gray, or a value that keeps the
  old skin's color. Result: owner reported pass (2026-12-25)
- **POPUP-13. The title bar's marks (AD-86-WG, LibKa0s#86).** `/wg test notify` → the title bar's
  right end carries three small marks, a padlock (POPUP-14), a gear, then an X in the corner, gray at rest. Hover the gear →
  it lights in the skin's link color (orange under Ka0s Default) and "Open settings" shows above it;
  hover the X → it turns red and "Close" shows above it. Click the gear → the **Ka0s WhatGroup**
  settings open and the popup stays up over them. Click the X → the popup closes, as **Close** and
  ESC do. Pick another skin with the popup open → both marks rest in that skin's icon color, still
  vertically centered on the title band, and the title text does not overlap them. In combat, with
  the popup up, click the X → the popup vanishes with no *Interface action failed* error, and
  hovering where the marks were shows no tooltip. Fail: no marks, a mark off the band, settings
  that open nothing or close the popup, or a Lua or blocked-action error. **Owner's call:** the popup
  staying up over the top of the panel is by design (the Width/Height sliders and Test mode preview
  it live there). If you would rather the gear close the popup first, say so here and it becomes a
  `dismissPopup` before the opener. In combat, click the gear → the settings refuse to open (the
  panel's own combat message) and the popup stays up, unchanged. Result: owner reported pass (2026-12-25)
- **POPUP-14. The header lock mark (AF-HDR-WG; standalone-windows, *Which marks a window owes*).**
  With **Lock frame** unticked, `/wg test` → the title bar's leftmost mark, inward of the gear, is an
  **open** padlock, gray at rest. Hover it → it lights in the skin's link color (orange under Ka0s
  Default) and "Lock the popup in place" shows above it. Click it → chat prints `locked = true`
  (as the launcher's **Locked** entry does), the mark turns to a **closed** padlock, its tooltip now
  reads "Unlock the popup so it can be dragged", and dragging the title bar no longer moves the
  popup. Click again → `locked = false`, the open padlock, and the drag works. With the popup up,
  tick **Lock frame** on Master controls, then use the minimap button's **Locked** entry, then
  `/wg unlock` → the mark follows each change at once, without reopening the popup. Lock it, switch
  to a profile with the popup unlocked (`/wg profile <name>`) → the mark shows the open padlock.
  Pick another skin → the padlock rests in that skin's icon color, centered on the band beside the
  gear. In combat, with the popup up, click the X → the popup vanishes, and hovering where the
  padlock was shows no tooltip and a click there changes nothing. The bottom **Close** button stays
  (the owner's waiver, `docs/ARCHITECTURE.md` → Documented deviations) and still closes the popup.
  Fail: no padlock, a closed padlock on an unlocked popup or the reverse, a mark that lags a change
  made elsewhere, a drag that ignores the lock, or a Lua or blocked-action error. Result: owner reported pass (2026-12-25)
- **POPUP-15. Every non-companion window carries the gear (FB-T-WG; standalone-windows,
  *Title-bar controls*, v2.119.0).** `/wg test notify` → the popup, this addon's only window, shows the
  gear between the padlock and the X, and clicking it opens the **Ka0s WhatGroup** settings. Then
  `/wg resetall` → the confirm is a Blizzard StaticPopup, a
  companion, and shows no gear: Accept and Cancel only. Cancel it. Fail: a popup with no gear, a gear
  on the confirm, or a Lua error. Result: owner reported pass (2026-12-25)
- **POPUP-16. The lock mark keeps its face through many toggles (RV124A-WG, WidgetsHeader minor 3
  `SetArt`).** `/wg test notify`, then click the padlock ten times, ending unlocked → each click
  swaps open and closed padlock with no flicker, the art is the same size and centered on the band
  every time, and it ends on the **open** padlock. Pick another skin with the popup up, then click it
  twice more → the padlock keeps that skin's icon color and its size. Fail: a padlock that shrinks,
  shifts, shows the wrong state, or goes blank, or a Lua error. Result: owner reported pass (2026-12-25)

## Test mode

- **TEST-1. The checkbox at rest.** `/reload`, **Master controls** → *Test mode* is unticked, and
  its tooltip talks about the popup. Result: pass (owner-marked 2026-10-10)
- **TEST-2. Ticking it shows the sample.** Tick *Test mode* → the popup opens on the sample group
  (*Test Group — Windrunner Spire +12*), one chat line says test mode is on, and no join summary
  prints. Result: pass (owner-marked 2026-10-10)
- **TEST-3. Unticking closes it.** Drag the popup somewhere new, then untick → the popup closes and
  `Test mode off` prints. `/wg test notify` opens it where you left it. Result: pass (owner-marked 2026-10-10)
- **TEST-4. The verb.** With the panel open, `/wg test` → the box ticks and the sample opens;
  `/wg test` again → it unticks and closes. `/wg test on` twice leaves it on; `/wg test off` turns
  it off; `/wg test sideways` prints a six-line usage naming `on|off`, `sparse`, `long`,
  `raid` and `notify [sparse|long|raid]`. (Amended by TS3-2 of `docs/test-sim/2026-12-30/`; the
  2026-12-16 pass mark came off.) Result:
- **TEST-5. It overrides the gates.** *General visibility* → *Never* and **Notifications** → *Open
  on join* off, then tick *Test mode* → the popup opens anyway. Untick and restore both.
  Result: pass (owner-marked 2026-10-10)
- **TEST-6. Close and ESC end it.** Tick it, press **Close** → the box unticks. Tick it, press
  **ESC** → the same. Result: pass (owner-marked 2026-10-10)
- **TEST-7. A pull ends it.** Tick it and pull a dummy → the popup goes as combat starts, one line
  reads `Test mode off — combat started`, the box is unticked, and there is no
  `ADDON_ACTION_BLOCKED`. Drop combat → it does not come back. Result: pass (owner-marked 2026-10-10)
- **TEST-8. Not in combat.** In combat, `/wg test` → one gray `cannot start test mode during
  combat`, no popup, box unticked. Result: pass (owner-marked 2026-10-10)
- **TEST-9. `/wg test notify` takes over.** Tick it, then `/wg test notify` → the box unticks and
  the one-shot flow runs: the chat summary, then the popup showing that capture, the test strip
  replaced by the preview strip (TEST-19), never both. (Amended by TS2-1 of
  `docs/test-sim/2026-12-16/`; the 2026-10-10 pass mark came off.) Result: pass (owner-marked 2026-12-17)
- **TEST-10. Resets and reloads end it.** Close the skin picker if it is up, tick *Test mode*,
  `/wg resetall` → **Yes** → your test mode ends, and the skin picker the reset re-offers opens with
  its own preview over the popup (SKIN-45). Close the picker → test mode is off. Tick it, `/reload` →
  unticked afterwards, and `WhatGroupDB` has no `state` table. Result: pass (owner-marked 2026-12-16)
- **TEST-11. A real join during test mode.** Tick it, then join a group through the Group Finder
  → the chat summary prints, the popup keeps the sample, and the box stays ticked. Click the
  summary's details link → the real group's popup replaces the sample and the box unticks. Result: pass (owner-marked 2026-10-10)
- **TEST-12. The sample role.** Out of a group, `/wg test` → the popup's `Role:` row reads the
  damage icon and `Damage`, and `/wg test notify` prints `Role: Damage` in the summary. In a group
  where the leader assigned you a role, the assigned role shows instead. Result: pass (owner, 2026-10-02)
- **TEST-13. The sample leader (AD-87-WG, LibKa0s#87).** Out of a group, `/wg test` → the popup's
  `Leader:` row reads `Mockshield-Mockrealm`, and `/wg test notify` prints
  `Leader: Mockshield-Mockrealm` in the summary. No real realm name (never `Silvermoon`) appears
  anywhere on the popup or in the summary. Result: owner reported pass (2026-12-25)
- **TEST-14. The amber strip (preview-mode, TS-1).** Tick *Test mode* → an amber strip reading
  `TEST MODE: sample group info, not a real group.` spans the popup directly under the title bar.
  The rows sit below it, nothing is covered, the title reads `WhatGroup — Group Info` with no mode
  word, and the teleport icon stays beside its `Teleport:` label. Right-click the strip → a menu
  with **End test mode**; click it → test mode ends, `Test mode off` prints and the box unticks.
  Tick it again and untick it → the strip is gone and the rows move back up. Repeat at
  `/wg set frame.height 200`: the Teleport row and the Close button do not overlap. Tick it and pull
  a dummy → the strip goes with the popup and there is no `ADDON_ACTION_BLOCKED`; after combat
  `/wg show` opens the real popup with the rows at their normal place and the icon beside its label.
  Result: pass (owner-marked 2026-12-10)
- **TEST-15. The sparse sample (TS-2).** Out of a group, `/wg test sparse` → test mode turns on
  (the box ticks, the amber strip shows) on *Test Group — sparse listing*, one chat line says it holds
  the sparse sample, and the popup reads `Instance: Unknown`, `Type: Dungeon`, `Leader: Unknown`, the dim `—` for Role
  and Playstyle, and an empty Teleport row: no icon, no note. `/wg test` ends it, and the next
  `/wg test` shows the usual Windrunner Spire sample. With test mode on, `/wg test sparse` swaps to
  the sparse sample without closing the popup. `/wg test notify sparse` prints the summary with
  `Instance: Unknown`, `Leader: Unknown` and no Role, Playstyle or Teleport line. In a group where
  the leader assigned you a role, Role shows that role instead of the dash. (Amended by TS3-1 of
  `docs/test-sim/2026-12-30/`; the 2026-12-10 pass mark came off.) Result:
- **TEST-16. The sample's game content is current (TS-4).** On the client the TOC's `## Interface`
  names, `/wg test` → the Instance row reads `Dungeons > Mythic+ > Windrunner Spire`, and the
  Teleport icon is *Path of the Windrunners* (hover it, or the note if unlearned), never
  *Unknown spell*, a question mark or a blank icon. Check that Windrunner Spire is in this season's
  Mythic+ rotation (the sample's title says `+12`). If it is not, record that here: the sample moves
  to a rotation dungeon from `defaults/TeleportSpells.lua` in a follow-up. Result: pass (owner-marked 2026-12-10)
- **TEST-17. The long sample, cut off at the popup's edge (TS-3, LibKa0s#135 TS-SF-1).** Out of a
  group, `/wg set frame.width 320`, then `/wg test long` → test mode turns on, one chat line says it
  holds the long sample, and the popup's Group and Instance rows each stay on one line and end in
  `...` at the popup's right edge, inside its border; no text runs past the edge or onto a second
  line. Every other value (Type, Leader, Role, Playstyle) still reads in full, and Playstyle reads
  `Beat the timer`, the text a listing carries from the server. `/wg set frame.width
  700` → the same two rows read further, still on one line. `/wg test notify long` prints the whole
  title and instance path in chat. Restore the width with `/wg set frame.width 420`. (Amended by TS3-3 of
  `docs/test-sim/2026-12-30/`; the 2026-12-16 pass mark came off.) Result:
- **TEST-18. Test mode never shows your character (LibKa0s#138).** On a character whose name and
  realm you know, `/wg test`, `/wg test sparse`, `/wg test long`, `/wg test raid` and
  `/wg test notify` → neither the popup nor the chat summary shows your character's name or realm
  anywhere; the leader reads `Mockshield-Mockrealm`, or `Unknown` on the sparse sample. (Amended by
  TS3-1 and TS3-2 of `docs/test-sim/2026-12-30/`; the 2026-12-16 pass mark came off.) Result:
- **TEST-19. The one-shot preview's strip (TS2-1, preview-mode).** Out of a group with test mode off,
  `/wg test notify` → an amber strip reading
  `PREVIEW: sample group info from a test notification, not a real group.` spans the popup directly
  under its title bar, the rows sit below it with the teleport icon beside its `Teleport:` label, and
  the title reads `WhatGroup — Group Info` with no mode word. Right-click the strip → a menu with
  **End preview**; click it → the popup closes, and `/wg show` then opens the real capture (or says
  there is none) with no strip. Repeat with the **Test notification** button, `/wg test notify sparse`
  and `/wg test notify long`: each wears the same strip. Close it with **Close**, then with **ESC**:
  the strip goes each time. With a preview up, tick *Test mode* → the preview strip is replaced by the
  `TEST MODE` strip, never both; `/wg test notify` then swaps them back. No `ADDON_ACTION_BLOCKED` at
  any step. Result: pass (owner-marked 2026-12-17)
- **TEST-20. The raid sample (TS3-2).** Out of a group, `/wg test raid` → test mode turns on, one chat
  line says it holds the raid sample, and the popup reads *Test Group — The Venomous Abyss Heroic*,
  `Instance: Raids > Midnight > The Venomous Abyss (Heroic)`, `Type: Raid (Current)`, the healer icon
  and `Healer`, and an empty Teleport row: no icon, no note. Check that The Venomous Abyss is a raid
  the Group Finder lists for this season; if it is not, record that here. `/wg test long` swaps to
  the long sample without closing the popup. `/wg test notify raid` prints the summary with
  `Type: Raid (Current)` and no Teleport line, and the popup wears the preview strip. Result: pass (the owner's word, 2027-01-01)

## The teleport button

- **TELE-1. A learned teleport casts.** With `/wg debug on`, `/wg test notify` (or a real popup)
  for a teleport you know and is ready. Hover the icon, then click → the tooltip shows the spell;
  the cast starts (or fails for zone or combat, which still proves the secure click reached the
  cast); no `ADDON_ACTION_FORBIDDEN`; the console shows exactly one `[Frame] teleport button
  pressed → /cast <Spell> (spellID=<N>, button=<btn>)` line per press. Result: pass (owner-marked 2026-10-10)
- **TELE-2. Not learned.** A popup for a teleport you have not learned → the icon is desaturated at
  50% with no swipe; beside it `Teleport spell not learned`, never the cooldown wording; hovering
  shows no tooltip; clicking does nothing, with no error. Result: pass (owner-marked 2026-10-10)
- **TELE-3. On cooldown.** Cast `Path of the Windrunners`, then `/wg test notify` → the icon is
  desaturated at 50% under a sweeping cooldown swipe; beside it a dim `On cooldown — 7h 58m 12s`
  that matches the spell tooltip's own remaining time; hovering still shows the tooltip; clicking
  casts nothing and raises nothing; `/wg debug on` shows one `[Frame] teleport on cooldown, <time>
  remaining (spellID=<N>)` line; the chat summary's row is tagged `(on cooldown)` with no figure.
  Result: pass (owner-marked 2026-10-10)
- **TELE-4. The countdown ticks once.** With TELE-3's popup open, watch for five seconds → the text
  drops one second per second, smoothly. Close it, wait ten seconds, reopen → it has dropped by
  about ten. Open and close it five times, then leave it open → still one second per second, not
  five (a stacked ticker shows no other way). Result: pass (owner-marked 2026-10-10)
- **TELE-5. No ticker behind a hidden popup.** *Only in combat* set, teleport on cooldown,
  `/wg test notify` out of combat so the popup is held off screen. Wait a minute, set *Always*,
  `/wg show` → the time shown has dropped by the real elapsed amount: the ticker arms only on
  `OnShow`, the invariant the `performance-§12` deviation row rests on. Result: pass (owner-marked 2026-10-10)
- **TELE-6. The cooldown expires live.** Leave a cooldown popup open across the expiry → the button
  rearms itself: no swipe, no note, full alpha, and a click that casts, with no close and reopen.
  Result: pass (owner-marked 2026-10-10)
- **TELE-7. Brackenhide Hollow gets its teleport.** With `/wg debug on`, apply to a real Group
  Finder listing for Brackenhide Hollow and join → the `[Apply]` line shows `map=2520`; the chat
  summary has a `Teleport: [Path of the Rotting Woods]` row and the popup's teleport icon is that
  spell (desaturated if you have not learned it). Before the 2026-11-15 seed validation the row was
  keyed `2080`, which is no map, and this group showed no teleport at all. Result: owner reported pass (2026-12-25)
- **TELE-8. The Scarlet pair is the right way round.** Apply to and join a Scarlet Halls group →
  `map=1001` and `Path of the Scarlet Blade`; then a Scarlet Monastery group → `map=1004` and
  `Path of the Scarlet Mitre`. On a character that owns either, click the icon → it lands at the
  entrance of the dungeon the group is for. Before 2026-11-15 the two were swapped. Result: owner reported pass (2026-12-25)
- **TELE-9. Where the spell tooltip opens (AD-92-WG, LibKa0s#92).** `/wg test notify` with a teleport
  you know, the popup in the middle of the screen. Hover the teleport icon → the spell tooltip (its
  own text, unchanged) opens **right of the popup**, just outside its right edge with a small gap,
  its top level with the icon's top; it covers no part of the popup and does not move when the
  pointer moves over the icon. Drag the popup to the screen's right edge and hover again → it opens
  **left of the popup**, just outside its left edge, top still level with the icon. Drag the popup to
  the bottom of the screen → the tooltip stays on screen, sliding up only as far as it must. With
  TELE-3's cooldown popup the tooltip opens in the same place. Never at the pointer and never off the
  icon's top-right corner, where it opened before. Result: owner reported pass (2026-12-25)
- **TELE-10. The spell tooltip follows the button and leaves other tooltips alone (RV124A-WG,
  LibKa0s-Tooltip-1.0 minor 2 `PlaceOr`, `FollowGrowth`, `HideFor`).** `/wg test notify` with a
  teleport you know, the popup in the middle of the screen. Hover the icon → the tooltip opens where
  TELE-9 says, and if it grows a line or two after it appears (the cooldown text filling in), it stays
  beside the popup with its top level with the icon's, never hanging off a stale point. Move the
  pointer off → it hides. Drag the popup to the top edge of the screen and hover again → still beside
  the popup and on screen. Then hover the icon, and while its tooltip is up press a key that shows
  another tooltip (or mouse straight onto the title-bar gear, so its "Open settings" tip takes over)
  → leaving the icon does not hide the gear's tooltip. Fail: a tooltip off the popup's edge after it
  grows, one left up after the leave, another frame's tooltip hidden by the leave, or a Lua error.
  Result: owner reported pass (2026-12-25)

## Real Group Finder flow

- **LFG-1. A single application.** `/reload`, `/wg debug on`, apply to a Mythic+ or raid listing,
  accept the invite, then open the console with `/wg debug` → after `notify.delay` seconds the
  chat summary and popup show the real group's name, leader and mapID-resolved teleport, and the
  console holds, in roughly this order:

  ```
  [Init] WhatGroup v<ver>, schema v<N>, profile '<name>' (enabled=true, notify.delay=0s, ...)
  [Apply] id=<N> captured "<title>" (activity=<A> map=<M> m+=true)
  [LFG] appID=<N> status=applied
  [LFG] appID=<N> status=invited            (some flows skip this)
  [LFG] appID=<N> status=inviteaccepted
  [Invite] accepted appID=<N> → "<title>" map=<M> role=<ROLE> (source=fresh)
  [Roster] inGroup=true wasInGroup=false hasPending=true
  [Notify] scheduling in <delay>s (<reason>)
  [Notify] fired
  [Frame] teleport spellID=<S> known=<true|false> (activity=<A> map=<M>)
  [Frame] popup shown "<title>" map=<M>
  ```

  `<ROLE>` is the role you signed up as (`TANK`, `HEALER` or `DAMAGER`). Result:
- **LFG-2. The real join's details link.** After LFG-1, close the popup and click that join's own
  `[Click here to view details]` → the popup reopens with the real group's data, no ItemRef tooltip
  and no error. Close it and **shift-click** the link, once with the chat edit box closed and once
  with it open → it reopens the same way and nothing is inserted into the edit box. The console
  logs `[ChatLink] clicked hasPending=true` for each click; if the popup does not open, record
  whether that line appeared at all. Result: pass (owner-marked 2026-10-10)
- **LFG-3. Concurrent applications.** `/wg debug on`, apply to two listings (different dungeons)
  in quick succession, and let one be accepted and one declined, the decline first if you can;
  three listings if easy → the summary and popup name the group you joined, not the first or the
  latest applied; the console shows one `[LFG] dropped the capture for appID=<N> (declined)` line
  when the decline lands, not at group leave; the rest are wiped at `inviteaccepted`. Result: pass (owner-marked 2026-10-10)
- **LFG-4. Leaving the group.** Leave (portrait → **Leave Group**, or `/leavegroup`) → the console
  shows `[Roster] inGroup=false wasInGroup=true hasPending=true`, and `/wg show` then prints
  `No group info available. …`: the capture is cleared on leave. Result: pass (owner-marked 2026-10-10)
- **LFG-5. DPS only.** Sign up for a premade as **Damage** only and get invited and accept → the
  popup and the chat summary both show `Role:` with the damage icon and `Damage`. Result: pass (owner, 2026-10-02)
- **LFG-6. Two roles offered, one assigned.** Sign up as **Tank** and **Healer**, and have the
  leader set you to healer after the join → the popup shows `Healer` (reopen it with `/wg show`
  if it opened before the leader's change). Before any assignment, record what it showed (the
  application's role, or `Tank / Healer`). Result: pass (owner, 2026-10-02)
- **LFG-7. The chat row's toggle.** **Notifications** → *Role* off, then repeat LFG-5 or `/wg test notify`
  → the chat summary has no `Role:` line and the popup still shows the role. Turn it back on.
  Result: pass (owner, 2026-10-02)
- **LFG-8. Where the client keeps the role.** With an application pending (after the invite,
  before accepting), `/wg diagnostics` → the `client applications:` line reads
  `<id>=invited role=TANK` (or `HEALER` / `DAMAGER`). Record exactly what `role=` shows: anything
  but one of the three tokens means `GetApplicationInfo`'s 5th return is not the role on this
  client, and the Role row is living on its other two sources. Result: pass (owner, 2026-10-02)
- **LFG-9. A loading screen while an application is out (WHG-3).** Solo, `/wg debug on`, apply to
  a dungeon listing whose teleport you know as one role (e.g. **Damage** only). Before the invite
  arrives, take a portal or hearth (a loading screen). Then accept the invite → the popup and the
  chat summary name that group, with `Role:` and the teleport filled in, not `No data`. Record
  whether the console showed a `[Roster] inGroup=false wasInGroup=false` line across the loading
  screen: that is the solo tick this row exists for, and it must not have dropped the capture.
  Leave the group → `/wg show` answers `No group info available. …` (LFG-4). Result: owner reported pass (2026-12-25)

## The launcher

- **LAUNCH-1. The AddOns list icon.** ESC → AddOns → the WhatGroup row carries the addon's logo,
  not a bag icon or a blank square. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-2. The minimap button draws.** → a round button wearing the same logo. A blank or green
  square means a wrong `.tga` format (regenerate it with layout-§4's recipe). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-3. Left-click.** → Settings opens on the landing page, as `/wg config` does. With the
  popup open, the panel opens and the popup stays. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-4. Right-click menu and Show window.** Right-click → a menu titled **Ka0s WhatGroup**
  with four checkboxes in order: **Enabled** (ticked), **Locked**, **Test mode**, **Show window**.
  Click **Show window** → the popup opens ("No data" if nothing is captured); reopen the menu → it
  reads ticked; click it again → the popup closes. No error or taint line. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-5. Menu: Test mode.** Click **Test mode** → the sample popup opens, chat says what
  `/wg test` says, and the Master controls checkbox follows. Click again to end it. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-6. Menu: Locked.** Click **Locked** → chat prints `locked = true`, exactly as
  `/wg set locked toggle` does, and the popup's title bar no longer drags. Click again to unlock.
  Result: pass (owner-marked 2026-10-10)
- **LAUNCH-7. Menu: Enabled.** Click **Enabled** → chat prints what `/wg disable` prints and the
  addon stands down. Reopen the menu → **Enabled** is unticked and clickable; **Locked**, **Test
  mode** and **Show window** are grayed, each reading `(enable the addon first)`, and clicking one
  does nothing. Click **Enabled** to switch it back on. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-8. Left-click while disabled.** `/wg disable`, left-click the button → the settings
  panel opens as it does when running, and nothing prints. The button stays on the minimap.
  `/wg enable`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-9. Drag it.** Drag the button around the minimap, `/reload` → it comes back where you
  left it (`db.global.minimap`). Result: pass (owner-marked 2026-10-10)
- **LAUNCH-10. The Minimap button row.** Untick *Minimap button* on **Master controls** → the button
  goes at once, not at the next reload. Tick it → it returns at the same angle. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-11. Hidden survives every reset.** With the button hidden, run in turn: `/wg profile Alt`
  (the profile from the [Profiles](#profiles) setup; create it first if that theme has not run) and
  back, `/wg resetall` → **Yes**, the page's **Defaults**, and **Reset all settings** on
  Master controls → it stays hidden through all of them, and returns at the same angle when you
  tick the row. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-12. A broker display.** In Titan Panel, ElvUI data texts or Bazooka, if you run one →
  one entry labeled exactly `Ka0s WhatGroup` in plain text (so it files beside the rest of the
  collection), wearing the same logo, whose left click and right-click menu do what the minimap
  button's do. There is deliberately no addon setting for its visibility. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-13. The tooltip.** Hover the button → top to bottom: `Ka0s WhatGroup  v<version>`,
  `Enabled: Yes` (green), `Locked: No`, `Test mode: Off`, `Left-click: Open settings`,
  `Right-click: Options menu`, nothing drawn twice. Tick **Lock frame** and **Test mode** →
  `Locked: Yes`, `Test mode: On`. `/wg disable` → still shows, `Enabled: No` in red, with the same
  two hints. `/wg enable`. Result: pass (owner-marked 2026-10-10)
- **LAUNCH-14. The Show window key binding.** Esc → Options → Key Bindings → AddOns → `Ka0s WhatGroup`
  lists `Toggle group popup` with no key preassigned; bind a key. With no capture, press it → the
  popup opens on its "No data" fallbacks; press again → it closes, as Close and ESC do. One press
  toggles once. `/wg test`, then press the key → the sample popup closes and test mode ends, as the
  menu's Show window does. `/reload` → the key is still bound. Result: pass (owner-marked 2026-10-23)
- **LAUNCH-15. The key while disabled.** `/wg disable`, press the key → exactly one chat line,
  `Ka0s WhatGroup is disabled — enable it with /wg enable`, and no popup. `/wg enable`. Result: pass (owner-marked 2026-10-23)
- **LAUNCH-16. The key in combat.** In combat, press the key → the popup opens or closes exactly as
  the launcher menu's Show window does in combat, with no `ADDON_ACTION_BLOCKED` and no taint line
  in the error frame or `/wg debug`. Result: pass (owner-marked 2026-10-23)
- **LAUNCH-17. The binding's own section (SM-WG-KB1).** Esc → Options → Keybindings → a section
  titled `Ka0s WhatGroup` (no longer under AddOns, which LAUNCH-14 above walked), holding
  `Toggle group popup` and nothing else, with no blank spacer row above or inside it. A key bound
  before this change is still bound. Result: pass (owner, 2026-10-24)
- **LAUNCH-18. The Keybindings tab, both ways (SM-WG-KB2).** `/wg` → General → the strip ends in
  **Keybindings**, after Skin (amended by WG-05, 2026-10-29: Skin sits between Notifications and
  Keybindings); it lists `Toggle group popup` with one key button and Clear
  (SM-WG-RV3). Bind a key on the button → Options → Keybindings shows it on the same action, and the
  bound key toggles the popup; bind a second key there → reopen the tab and the button reads `<first
  key> +1`, and hovering it shows a tooltip naming both keys and saying the other was set on Options →
  Keybindings. Clear → both keys are gone, here and there. Tick **Character Specific Keybindings** in
  Options → Keybindings, then repeat both directions: the tab's line under the rows reads `Saved for:
  this character only` and the keys follow the character set; untick it (Blizzard's own confirm) and it
  reads `Saved for: all characters`. General's Defaults and **Reset all settings** leave the keys alone.
  Result: pass (owner, 2026-10-24)
- **LAUNCH-19. The key, Escape and combat on the tab (SM-WG-KB3).** The key bound on the tab toggles the
  popup, as LAUNCH-14's does. Click the key button so it reads `Press a key...`, press Escape → the
  capture cancels and the Settings window stays open. In combat, click the key button or Clear → nothing
  is bound or cleared and the line reads `Key bindings can be changed after combat.`
  Result: pass (owner, 2026-10-24)
- **LAUNCH-20. The key binding after it moved (FX-WG-SIZE).** The button, its labels and `NS.BINDINGS`
  moved to `modules/FrameBinding.lua`. A key bound before the move still toggles the popup after a
  full client restart, Options → Keybindings still lists the **Ka0s WhatGroup** section, and the
  General page's Keybindings tab still shows the row. Fail: the key lost, the section renamed, or a
  Lua error at load. Result: owner reported pass (2026-12-25)

## Debug console and diagnostics

- **DIAG-1. `/wg debug` opens and closes the console.** → a window titled `WhatGroup — Debug`,
  700×344 by default, monospace. Again → it closes. The logging state is untouched: the title-bar toggle still
  reads `Debug: OFF`. (Amended by WT-WG, 2026-12-18: the title reads the plain name, without
  "Ka0s"; the pass mark is off.) Result: pass (owner-marked 2026-12-19)
- **DIAG-2. `/wg debug on` and `off`.** → each prints `[WG] debug logging ON` / `OFF` with the word
  colored (ON green, OFF red, as on the title-bar toggle) and appends a `[Debug] logging enabled` /
  `disabled` line in the console. `on` also appends one `[Init]` line: `WhatGroup v<ver>, schema
  v<N>, profile '<name>'` and the runtime state (`enabled`, `notify.delay`, `autoShow`, `inGroup`,
  `hasPending`). Result: pass (owner-marked 2026-10-10)
- **DIAG-3. The title-bar controls.** Click the `Debug: OFF`/`ON` toggle → it flips logging with
  the same chat line and console line as the verb. The copy control opens a highlight-ready
  plain-text buffer; the clear control empties both views. Result: pass (owner-marked 2026-10-10)
- **DIAG-4. Scrollbar and counter.** → a thin scrollbar on the log's right edge and an
  `N / 3000 lines` counter bottom-right, in the log's font. First open must not error: a blank
  toggle or a dead ESC means the initial sync threw. With debug on, write lines until the log
  overflows → the counter climbs and the thumb becomes draggable; dragging it scrolls the log and
  the mouse wheel moves the thumb, top oldest and bottom newest. Clear → `0 / 3000` and a parked,
  gray thumb. On a short log the bar shows but is inert. Result: pass (owner-marked 2026-10-10)
- **DIAG-5. The buffer cap.** With debug on, write well past 3000 lines (`/wg diagnostics` run a
  hundred-odd times from a macro) → the counter pins at `3000 / 3000 lines` and the oldest lines
  drop off the top. Copy opens without a hitch and holds exactly the newest 3000 lines, ending on
  the latest report's end marker. Result: pass (owner-marked 2026-10-10)
- **DIAG-6. One `[Set]` line per write.** With debug on, `/wg set notify.delay 3` → exactly one
  `[Set] notify.delay = 3` line; `/wg set notify.delay 0` → one more. A Master controls checkbox
  write logs the same single line. The verbs write through the same seam: `/wg disable` → one
  `[Set] enabled = false` line, `/wg enable` → one `[Set] enabled = true`, `/wg test on` → one
  `[Set] state.testMode = true`, and `/wg test off` → one `[Set] state.testMode = false`. Result: pass (owner-marked 2026-10-10)
- **DIAG-7. Reset all logs once.** With debug on, `/wg set notify.delay 3`, `/wg resetall` →
  **Yes** → the console closes (it is a session-only row the reset sweeps). Reopen it with
  `/wg debug` → after the `[Set] notify.delay = 3` line, exactly one `[Set] reset profile '<name>'
  to defaults (1 rows)` line, no per-row `[Set]` and no `[Reset]`. A second `/wg resetall` straight
  after reads `(0 rows)`. Result: pass (owner-marked 2026-10-10)
- **DIAG-8. The Debug console checkbox shows the window only.** After a login, **Master controls**
  → *Debug console* is unticked. Tick → the window appears; untick → it hides. With
  `/wg debug on` first, tick it → the window shows with no `debug logging` chat line and the header
  still reads `Debug: ON`; untick → logging stays on. Result: pass (owner-marked 2026-10-10)
- **DIAG-9. The checkbox follows the window.** With the panel open, close the console with its own
  close control (or ESC), then reopen **Master controls** → the box reads unticked. Result: pass (owner-marked 2026-10-10)
- **DIAG-10. The checkbox is session-only.** Tick it, log out fully and back in → unticked. `/wg
  list` shows `state.debugConsole`, but `WhatGroupDB` has no `state` table and no `debug` field.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-11. The console forgets its position.** Drag the console somewhere, `/reload`,
  `/wg debug` → it is back at its default position. The library owns the window and offers no
  geometry hook (a known loss, [LIBKA0S-05](https://github.com/tusharsaxena/WhatGroup/issues/11)),
  not a regression. Result: pass (owner-marked 2026-10-10)
- **DIAG-12. The title-bar marks.** `/wg debug` → the three right-hand controls are small square
  marks, not words: copy, clear and close, in the same gray as every Ka0s window, red under the
  pointer. The words `Copy` and `Clear` beside a `×` mean the library fell back because
  `addonName` stopped reaching its descriptor in `core/DebugLogSetup.lua`. A blank square means the
  `CLAUDE.md` `LibKa0s icons:` line misses a name, and the re-vendor pruned that mark (LibKa0s
  v1.75.0). Result: pass (owner-marked 2026-10-23)
- **DIAG-13. The copy window's mark.** Click the copy control → the copy window's close control is
  the same square mark; a `×` here alone means the two windows are built from different
  descriptors. A blank square means the `LibKa0s icons:` line misses a name (`close`). Result: pass (owner-marked 2026-10-23)
- **DIAG-14. The log font.** → monospace, with the `HH:MM:SS | [tag] …` columns aligned: the
  library's JetBrains Mono under `libs/LibKa0s/media/fonts/`. A proportional face means
  `NS.MediaFont` answered nil and `STANDARD_TEXT_FONT` caught it. Result: pass (owner-marked 2026-10-10)
- **DIAG-15. One shared font entry.** Open any Ka0s addon's font dropdown → `JetBrains Mono` is
  listed once: `Media.RegisterLSM` registers one set of bytes for the whole collection. Result: pass (owner-marked 2026-10-10)
- **DIAG-16. Matching consoles.** Open another Ka0s addon's debug console beside this one → the two
  title bars are indistinguishable: same marks, size, pitch and gray. Result: pass (owner-marked 2026-10-10)
- **DIAG-17. The report appends.** `/reload`, `/wg debug on`, `/wg test notify`, close the popup,
  then `/wg diagnostics` → the console opens if closed; the `[Test]` and `[Frame]` lines stay above
  `[Diag] ==== Ka0s WhatGroup diagnostics begin ====`; the sections follow in order (identity,
  settings with its `[Set]` rows, registration, group, capture, pending, teleport, popup, launcher)
  and end on `[Diag] ==== Ka0s WhatGroup diagnostics end: N line(s) ====`. Chat prints one line,
  `Diagnostic report written to the debug console: N lines. Use Copy to share it.`, with the same
  N. `enabled = true (true)`, `notify.enabled = true (true)` and `frame.autoShow = true (true)`
  print at their defaults, and no `section <name> failed:` line appears. Result: pass (owner-marked 2026-10-10)
- **DIAG-18. The copy holds it clean.** Copy, select all, paste into an editor → the trace, the
  begin marker and the whole report to the end marker, with no `|c`, `|r`, `|T` or `|H` escape.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-19. Diagnostics turns logging on for the session.** `/reload` → the title bar reads
  `Debug: OFF`. `/wg diagnostics` → chat prints `[WG] debug logging ON`, then the report's
  line-count line; the console holds `[Debug] logging enabled` and the `[Init]` line just ahead of
  the begin marker, the report's header reads `debug logging: on`, the title bar reads `Debug: ON`,
  and `/wg set notify.delay 2` writes one `[Set]` line. `/wg diagnostics` again → a second full
  report under the first with no second `logging enabled` line. `/reload` → `Debug: OFF` again, and
  `/wg set notify.delay 3` writes nothing; `/wg debug diagnostics` → logging on for the session, the
  same way. `/wg debug off` → logging stops, and nothing turns it back on until the next report or
  `/wg debug on`. `/wg reset notify.delay`. Result: pass (owner-marked 2026-10-10)
- **DIAG-20. Both forms, the alias, no short form.** `/wg debug diagnostics`,
  `/whatgroup diagnostics`, `/whatgroup debug diagnostics` → each writes the report. `/wg diag` →
  `unknown command 'diag'` and the help index; `/wg debug diag` → the three-line `debug` usage;
  neither writes a report. Result: pass (owner-marked 2026-10-10)
- **DIAG-21. While disabled.** `/wg disable`, then `/wg diagnostics` and `/wg debug diagnostics` →
  both run with no refusal; identity reads `enabled=false stoodDown=true` and names the `disabled`
  hold; capture is the one line `capture: stood down, runtime state released`. `/wg enable`.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-22. The report never builds the popup.** `/reload`, `/wg diagnostics` before anything
  opens the popup → `popup: not built` and nothing on screen. `/wg test notify`, close it, run it
  again → `built=true` and a live point. Result: pass (owner-marked 2026-10-10)
- **DIAG-23. In combat.** Pull a dummy, `/wg diagnostics` mid-fight; again with a captured group
  whose teleport is on cooldown if you have one → no Lua error and no `ADDON_ACTION_BLOCKED`; the
  header reads combat `true`; a secret or unreadable value prints `<secret>` or `unreadable`; the
  teleport line is `teleport cooldown start=… duration=…` or `teleport cooldown unreadable`.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-24. The README steps.** `/reload`, close the console, and follow the README's
  `## Reporting a bug` word for word → every step works as written, and the one Copy holds the
  trace and the whole report. Result: pass (owner-marked 2026-10-10)
- **DIAG-25. The console resizes from its grip.** `/wg debug` → a small size grip in the
  bottom-right corner, clear of the `N / 3000 lines` counter. Drag it out on both axes → the window
  follows the pointer; the log reflows to the new width, the scrollbar runs the full new height with
  its thumb resynced, the counter stays bottom-right, and the title-bar controls stay placed. The
  buffer and the scroll position are kept. Result: pass (owner-marked 2026-10-10)
- **DIAG-26. The console's minimum holds.** Drag the grip as far up and left as it goes → it stops
  where the title and every title-bar control still fit side by side without overlap, with the
  status bar and a few log lines showing. Result: pass (owner-marked 2026-10-10)
- **DIAG-27. The size lasts the session, and only the session.** Resize the console, close it,
  `/wg debug` → it reopens at the size you left it. `/reload`, `/wg debug` → back at 700×344, and
  nothing in `WhatGroupDB` holds a size. Result: pass (owner-marked 2026-10-10)
- **DIAG-28. The copy window resizes too.** Click the copy control, then drag the copy window's
  bottom-right grip → it resizes on both axes and the text re-wraps to the new width; it will not
  shrink below 240×140. The scroll bar's down button sits above the grip and takes a click on its
  whole face. Close it and copy again → the same size; after a `/reload` → its default size.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-29. Another addon's console is its own.** Resize this console, then open another Ka0s
  addon's debug console → it opens at its own default size; resize it → this one does not move.
  Result: pass (owner-marked 2026-10-10)
- **DIAG-30. The Diagnostics link.** `/reload`, `/wg debug` → in the title bar, top left, the word
  `Diagnostics` sits just right of the `Debug: OFF` toggle with a small gap, drawn orange in the same
  plain text as the toggle: no button art, border or background. Hover it → it brightens; move off →
  orange again. Click it → logging turns on first (the toggle reads `Debug: ON`, chat prints
  `[WG] debug logging ON`, the console gains `[Debug] logging enabled` and the `[Init]` line), then
  the diagnostics report is written after them, begin to end marker as in DIAG-17, with the one chat
  line giving its line count. Click it again → the report appends once more, with no second
  `logging enabled` line. Flip the toggle between `ON` and `OFF` → the gap after it holds for either
  word. Drag the grip in as far as it goes (DIAG-26) → the link still fits beside the toggle and the
  title. Result: pass (owner-marked 2026-10-10)
- **DIAG-31. A slash refusal shows in the console.** `/wg debug on`, `/wg debug`, then `/wg nope` →
  chat says the command is unknown, as before, and the console gains one line,
  `[Cmd] refused nope: unknown verb`. `/wg disable`, then `/wg show` → chat prints the disabled
  line, and the console gains one `[Cmd] refused show: disabled` line and no second refusal line.
  `/wg enable` afterwards. Result: pass (owner-marked 2026-10-10)
- **DIAG-32. A stand-down and a stand-up show in the console, once each.** `/wg debug on`,
  `/wg debug`, then `/wg disable` → the console gains
  `[Lifecycle] stood down: added disabled (holds: disabled)`, before the teardown's own lines, and no
  `[State]` line. `/wg enable` → one `[Lifecycle] stood up: released disabled (holds: none)` line.
  A second `/wg enable` writes no `[Lifecycle]` line. Result: pass (owner-marked 2026-10-10)
- **DIAG-33. The launcher's registration lands when logging is turned on.** `/reload`, then
  `/wg debug on`, `/wg debug` → after `[Debug] logging enabled` and the `[Init]` line, the console
  holds one `[Launcher] registered` line. `/wg debug off`, `/wg debug on` → no second
  `[Launcher] registered` line. Result: pass (owner-marked 2026-10-10)
- **DIAG-34. The console folds to its title bar (RV133-WG, LibKa0s v1.133.0, DebugLogWindow minor 6,
  LK-139; standalone-windows, ruling D9 of Ka0sAddonsCommonTasks
  `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`).** `/wg debug` → the title bar's right end reads
  Copy, Clear, a minimize mark (a `-`), the settings mark and close, left to right, every mark drawn.
  Drag the grip to make the console taller. Hover the minimize mark → *Minimize window*. Click it → the
  log, the scrollbar, the footer and the grip hide and the window shrinks to its title bar, which stays
  where it was; the mark turns to an expand mark (a `+`) reading *Expand window*. Drag the folded bar →
  it moves. Click expand → the log comes back at the height the grip set, the width unchanged. Fold it,
  close it, `/wg debug` → it reopens folded; `/reload`, `/wg debug` → it opens expanded. Fold and expand
  once in combat → both work. The popup (`/wg test`) still shows lock, settings and close only (carved
  out, D7). **Fail:** a blank square for either mark, a title bar that jumps on the click, a size lost
  on expand, or a Lua error naming a file under `libs/LibKa0s/`. Result: pass (owner-marked 2026-12-16)
- **DIAG-35. The popup's open prints a [TIMING] line.** `/reload`, `/wg debug on`, then `/wg test
  notify` → the console gains one line tagged `[TIMING]` that reads `popup (first): <ms> ms (build
  <ms>, apply <ms>, fill <ms>, show <ms>) heap <+MB> MB preview`. Close the popup and run `/wg test
  notify` again → a second `[TIMING]` line without `(first)`, its `build` part near 0. Untick and
  tick General > Test mode → a line ending `test mode`. Pass: each open's ms is well under 50 and no
  line says `(over the 50 ms budget)`; write the first open's ms in the Result. **Fail:** no line,
  two lines for one open, or a line with logging off (`/wg debug off`, then `/wg test notify` writes
  nothing tagged `[TIMING]`). Result: owner reported pass (2026-12-25)
- **DIAG-36. The diagnostics report lists the timed opens.** After DIAG-35, `/wg diagnostics` → the
  report carries a `timing` section with a line `popup: <n>x, first <ms> ms, last <ms> ms, largest
  <ms> ms`, `<n>` the opens since the `/reload`. **Fail:** no `timing` section, a count that
  misses an open, or a Lua error naming `DebugLogTiming.lua`. Result: owner reported pass (2026-12-25)
- **DIAG-37. The lines and report rows of the 2026-12-30 debug review.** `/reload`, `/wg debug on`.
  In a Mythic+ group that you joined through the Group Finder, `/wg diagnostics` → the pending
  section has one `pending role:` line whose application, offered and assigned roles, type and
  playstyle match the sign-up and the popup. Set **General visibility** to *Only in combat* and, out
  of combat, `/wg show` → no popup, and one `[Frame] popup not shown "<title>" …: visibility =
  inCombat` line with no `popup shown` line beside it; set it back. On **Profiles**, make a profile,
  switch back and delete it → one `[Set] deleted profile '<name>'` line. Bind **Toggle group popup**,
  `/wg disable`, press the key → chat prints the disabled line and the console gains one `[Frame]
  popup key refused: addon stood down (holds: disabled)` line. `/wg diagnostics` now reads `pending:
  stood down, runtime state released`, and the same for `teleport`. `/wg enable` afterwards. **Fail:**
  a missing or doubled line, `<secret>` for a role out of combat, or a Lua error. Result: pass (the owner's word, 2027-01-01)
- **WT-1. Window titles read the plain name.** `/wg debug` → the console's title bar reads **WhatGroup
  — Debug**, with no "Ka0s"; `/wg test` → the popup still reads **WhatGroup — Group Info — Test mode**.
  `/wg diagnostics` → the report's markers still read "Ka0s WhatGroup diagnostics …"; the settings
  category, the launcher label and the Keybindings section still read "Ka0s WhatGroup". Result: pass (owner-marked 2026-12-19)

## Skins

The skinning rollout's checks (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`, items WG-01
to WG-04). Start from a **fresh client start**, not a `/reload`, after checking out the branch: the
client finds new font and texture files only at start, so a `/reload` leaves a skin's face as
fallback squares. Pick skins on `/wg config` → General → **Skin**. Every check also fails on a Lua
error or a taint warning. WhatGroup has **no HUD**, so the rollout's one-time HUD style reset (owner
ruling O2) does not run here and moves nothing (WG-03 had nothing to do); what changes under Ka0s
Default is SKIN-1's list and nothing else.

- **SKIN-1. Ka0s Default looks as before, in its own face (WG-02, WG-04; the rollout's X1, D4).** On
  **Ka0s Default**, `/wg test` → the popup looks as it did before the run in color, edge and
  spacing: the near-black body, the 1px black edge with its gray inner line, the "WhatGroup" span
  of the title and the seven field labels in the same bright gold, the rest of the title in the
  title gold, the values white, the "No data" and em-dash placeholders and the teleport note in
  the same mid gray. Six things changed, and they are the skin runs': every string reads in
  **Prototype** (a squared, technical face; one weight for labels, values and title alike; LibKa0s
  v1.82.0, ruling D-02) instead of the game's Friz Quadrata, with no outline (the Font outline's
  default is *HUD text only* since LibKa0s v1.83.0, D-10, and the popup is window text); the 30px title band behind the title is the dark gold gradient
  of SKIN-36 (LibKa0s R4-L2), with no line under it (R4-SEP); **Close** is the skin's flat button (a dark fill inside a 1px edge) instead of
  Blizzard's red stone button; the title sits 2px higher, on the band's middle (FS-WG-FIX, cause L9);
  and the teleport icon wears a 1px gray outline (#4D4D57, LibKa0s R4-L3), its art zoomed so its own edge never shows inside it
  (FS-WG-FIX, cause A1; 2px until LibKa0s v1.85.0's R3-FIX). Fail: any other changed color, edge or
  spacing, a label in a different gold from the "WhatGroup" span, a string still in Friz Quadrata
  or in the retired Oxanium, an outlined string, or text clipped or overlapping because the
  face is wider. Re-opened by R3-FIX: the icon's edge is 1 px, where it was 2. Result: not run
- **SKIN-2. The Skin tab (WG-01).** `/wg config` → General → the strip reads **Master controls |
  Notifications | Window | Skin | Keybindings**. **Skin** → a **Skin source** heading over *Ka0s skins* (on)
  and *EllesmereUI* (disabled with a line saying why, unless EllesmereUI is loaded and can skin this
  addon); a **Look** heading over the nine skins, three to a line, each with its swatches and name,
  Ka0s Default on, the note *Skins change every visual element. HUD style options follow the skin
  unless you set them yourself.* leading that section; a **Font and texture** heading over **Font**
  and **Texture**, both *Skin's default (…)* with the skin's face or texture in the brackets, then **Reset font** and **Reset texture** side by side at half
  width (both disabled while each half is the skin's own), then **Font outline** (*HUD text only*); a
  **Scope** heading over **Ignore settings panel** (on) and **Ignore fonts** (off), each half width
  and lined up with the dropdowns above; and an **Other Ka0s addons** heading over **Copy to every
  Ka0s addon…** (LibKa0s v1.82.0, ruling D-11). No heading on the tab reads **Skin**. Pick **Obsidian** → no
  reload; `/wg get skin.skin` → `obsidian`; `/reload` → still Obsidian. Pick **Ka0s Default** again.
  Fail: the tab missing, out of place or labeled Appearance, a pick that does not stick, a reload
  prompt on a Ka0s-to-Ka0s pick, a reset button enabled while its half is the skin's own. (Amended by
  FF-2, 2026-12-15: the **Window** tab before Skin; the 2026-10-31 pass read the strip without it.)
  Result: pass (owner-marked 2026-12-16)
- **SKIN-3. Each skin, live, on the popup (WG-02).** `/wg test`, then pick each skin in turn on the
  Skin tab: Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight, WoW Forever,
  then Ka0s Default → with **no reload** the popup's body, edge, title band, title (the "WhatGroup"
  span included), labels, values, teleport note and **Close** button all repaint, and every
  string stays readable. Repeat once from `/wg show` with nothing captured (the launcher's **Show
  window** after a `/reload`) → the "No data" placeholders repaint too. `/wg set skin.skin azeroth`
  with the popup open → the same repaint, from the CLI. Fail: a part of the popup that keeps the old
  skin until it is closed and reopened, or until `/reload`. Result: pass (owner-marked 2026-10-30)
- **SKIN-4. The teleport button follows its label (WG-02; inventory R2, R4).** `/wg test` on Ka0s
  Default, note where the teleport icon sits beside **Teleport:**, then pick **High Contrast** → the
  icon moves with its label and sits beside it, not over it and not left where
  it was; back to **Ka0s Default** → it returns. Now pull a dummy with the popup up and, in combat,
  `/wg set skin.skin contrast` → no `ADDON_ACTION_BLOCKED` and no *Interface action failed*; the
  strings repaint at once, the icon may stay put until combat ends, and drops beside its label the
  moment you leave combat. `/wg set skin.skin ka0s` to finish. Fail: the icon detached from its label
  after the switch or after combat, or a blocked-action error. Result: pass (owner-marked 2026-10-30)
- **SKIN-5. Labels fit under every skin (inventory R5).** `/wg test` → under **High Contrast**,
  **Azeroth** and **WoW Midnight**, read the label column → *Playstyle:*, *Instance:* and *Teleport:*
  are whole, none cut or ending in an ellipsis, and no value runs over its label. Fail: a clipped
  label. Result: Owner reported pass, 2026-10-31
- **SKIN-6. Fonts (LibKa0s skin faces).** On an English client each skin draws its own family on the
  popup, title and labels alike, with no fallback squares: Ka0s Default **Prototype**, Obsidian
  **Expressway**, Azeroth **Open Sans Semibold** (its title Open Sans Bold), Glass **Avant Garde**, High Contrast
  **Doris PP**, Ember **Emblem**, WoW Midnight **Segoe UI Semibold** (its title Segoe UI Bold), WoW
  Forever **Fira Sans Medium** (its title Fira Sans SemiBold), WoW Default **Ka0s Ubuntu**
  (LibKa0s R3-L6; Ka0s Friz Quadrata TT from LibKa0s v1.83.0, D-01, D-06), which does not look like
  Ka0s Default. Ka0s Default, Obsidian, Glass, High Contrast, Ember and WoW Default draw one weight
  for body and title, their titles differing by size; the others' titles are the family's heavier
  weight, never a different face. Obsidian's title is its primary button's blue. Fail: an empty square where a letter should be, two skins in the same face, or
  Inter or Oxanium anywhere (both left the payload). Fully restart the client first (a new font file).
  Result: not run (re-opened by R3-FRIZ)
- **SKIN-7. Window corners (WG-02).** Under **Azeroth**, **High Contrast** and **WoW Midnight**,
  `/wg test` and look at the popup's four corners → the edge runs unbroken round each one, and the
  title band sits inside it. Ka0s Default's 1px edge is where it was. Result: pass (owner-marked 2026-10-30)
- **SKIN-8. The settings panel, Scope on and off (WG-01, WG-04).** On a non-default skin with
  **Ignore settings panel** on (the default) → WhatGroup's landing page, General's tabs, the **Test
  notification** button and the **Profiles** page stay the game's own look; the popup still wears
  the skin. Untick **Ignore settings panel** → with no reload WhatGroup's pages, the tab strip, the
  check boxes, sliders, dropdowns, the **Test notification** button on Notifications and every
  control on the **Profiles** page take the skin; open Profiles twice (it is redrawn each time) →
  skinned both times. Open another Ka0s addon's settings and a non-Ka0s AceGUI addon's, and flip
  back and forth a few times → those pages stay **stock** every time (the AceGUI pool leak check).
  Tick **Ignore settings panel** again → WhatGroup's pages go back to stock with no reload. Result: pass (owner-marked 2026-10-30)
- **SKIN-9. The debug console follows the skin (WG-04).** On **Azeroth**, `/wg debug`, then its
  **Copy** window → both wear WhatGroup's skin: the window edge and title, the buttons, the scroll
  bar, the line counter, the title-bar labels (the logging toggle, **Diagnostics**, and **Copy** and
  **Clear** where they are words) in Open Sans Semibold, and the bottom-right resize grip tinted to the skin;
  the log lines keep their monospace face (JetBrains Mono) under every skin. Tick **Ignore settings
  panel** → both still wear the skin (they are windows, not the settings panel). Switch to **Ka0s
  Default** with the console open → it repaints with no reload and looks as it did before the run,
  except that the title-bar labels read in **Prototype** (Oxanium until LibKa0s v1.82.0) where they
  were Friz Quadrata (LibKa0s v1.81.0) and the grip is the client's own. Turn **Ignore fonts** on →
  those labels go back to the game's face, live; off → Prototype again. Fail: a console or Copy window that goes stock with Ignore
  settings panel, a title-bar label that ignores Ignore fonts, or the Diagnostics link's click area
  not matching its text. Result: Owner reported pass, 2026-10-31
- **SKIN-10. What stays Blizzard's (inventory § Exceptions; X7).** Under **High Contrast** and
  **Azeroth** → the teleport icon's art (desaturated at 50% when not ready), its cooldown swipe, its
  spell tooltip, the *Reset all settings* confirmation, the minimap button, the frame of its hover
  tooltip and its right-click menu all look as they did before the run. The chat summary is
  unchanged too: the cyan `[WG]` tag, the gold row labels, the green details link and the yellow
  command words in help text. The icon's edge (SKIN-32) and the hover tooltip's lines (SKIN-33) are
  no longer on this list: since LibKa0s v1.85.0 both follow the skin. Fail: any of these recolored.
  Result: Passed (owner, 2026-11-02)
- **SKIN-11. EllesmereUI on (WG-01; LibKa0s's EllesmereUI provider).** With EllesmereUI loaded, its
  third-party skinning on and WhatGroup on in its Third-Party list → Skin → **Skin source** offers
  **EllesmereUI**; choosing it repaints the popup (`/wg test`) in EllesmereUI's look, live; the
  teleport icon stays beside its label. Result: pass (owner-marked 2026-10-30)
- **SKIN-12. EllesmereUI off (WG-01).** Turn WhatGroup off in EllesmereUI's Third-Party list (or
  disable EllesmereUI) and `/reload` → the EllesmereUI choice is disabled, the failing condition and
  its fix are listed, and the popup wears its Ka0s skin. Run without EllesmereUI installed at all →
  the choice is disabled with its reason, and nothing else on the tab changes. Result: pass (owner-marked 2026-10-30)
- **SKIN-13. Back from EllesmereUI needs a reload (WG-01).** With EllesmereUI as the source, pick
  **Ka0s skins** → a reload is offered; after it, the Ka0s skin shows. Switch to a profile on Ka0s
  skins while EllesmereUI painted this session → chat prints one `[WG]` line asking for a
  `/reload`. Result: pass (owner-marked 2026-10-30)
- **SKIN-14. Copy to every Ka0s addon (WG-01).** With another Ka0s addon that uses skins loaded
  (Ka0s Loot History or the Ka0s Skin Tester), set a skin, a font and a texture on WhatGroup's Skin
  tab and press **Copy to every Ka0s addon…** → the confirmation names the other addons; accept →
  each wears the same skin, font and texture with no reload. With WhatGroup the only one loaded →
  the button is disabled with *No other loaded Ka0s addon uses skins yet.* Result: pass (owner-marked 2026-10-30)
- **SKIN-15. Profiles (WG-01).** Give two profiles different skins, switch between them on the
  Profiles page with the popup open (`/wg test`), then reset one → the skin follows the profile each
  time with no reload, and a reset goes back to Ka0s Default. `/wg profile <name>` does the same.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-16. Combat (WG-01).** In combat on a dummy, change the skin with `/wg set skin.skin
  obsidian` → no Lua error and no taint warning (SKIN-4 covers the teleport button); the settings
  page is refused in combat as it is for any other setting. Result: pass (owner-marked 2026-10-30)
- **SKIN-17. Font and texture overrides (WG-01).** With the popup open, pick a clearly different face
  in **Font** → with no reload every popup string takes it, at the size it had; the debug console's
  log lines keep their monospace face; **Reset font** brings the skin's face back. Set the override
  again and pick another skin → the override is cleared and the new skin's own face shows (a skin
  pick that changes the look resets both overrides, LibKa0s v1.82.0, ruling D-10); `/wg set
  skin.skin` is a raw write and leaves it alone. Turn **Ignore fonts** on with an override set → every popup string goes back to
  the game's own face, still in the skin's colors; off → the override returns. Pick any **Texture**
  → nothing on the popup changes (WhatGroup draws no bars) and nothing errors. `/wg get skin.font`
  shows the key while set and an empty value after. Result: Owner reported pass, 2026-10-31
- **SKIN-18. The skin picker at login and on a fresh profile (WG-04; owner ruling O3).** For a
  profile that never closed it (every profile on the first login of this build), log in → about two
  seconds after the world loads a small window titled **Choose a skin** opens about three quarters
  of the way up the screen: **Ka0s WhatGroup** on its own line under the title, whole and never cut
  off, then a dropdown showing the skin worn now, an eye and a gear beside it, **Apply** under it and
  a close mark, plus **Apply to all Ka0s addons** only while another Ka0s addon that uses skins is
  loaded (LibKa0s v1.81.0, owner ruling R-11). Close it, then create a new profile on the Profiles
  page → it opens again; reset that profile → again. It never opens while WhatGroup is disabled
  (`/wg disable`, `/reload`), and a login in combat holds it until combat ends. Fail: a title that
  still carries the addon's name, a name line truncated or ending in an ellipsis, a window on a
  profile that already closed it, none on a new or reset profile, or one while disabled. Result: pass (owner-marked 2026-10-30)
- **SKIN-19. The picker previews, and its eye (WG-04; X6).** Open the dropdown → every skin, each row
  in that skin's face with its swatches. Pick **Obsidian** → the popup and the picker repaint with
  no reload, the picker stays up, and `/wg get skin.skin` still prints the skin it opened with. Press
  the eye → test mode toggles (SKIN-42), the popup showing the sample group in the previewed skin
  while it is on, and the picker stays above it, clickable. Hover the eye → its tooltip says
  whether test mode is on or off. Fail: the popup over the picker, or the preview lost on the eye.
  Result:
- **SKIN-20. Apply, the gear, the close mark and Escape (WG-04).** On a fresh profile: preview
  **Obsidian** and press **Apply** → the picker closes, Obsidian stays and is saved (`/wg get
  skin.skin` → `obsidian`), and `/reload` does not bring the picker back. On another fresh profile,
  preview a skin and press the gear → Settings opens on **General** with its **Skin** tab selected,
  showing the preview saved, and the picker closes. On a third, preview a skin and press the close
  mark → the old skin comes back and nothing is saved; on a fourth, the same with **Escape**. Each of
  these closes counts: the picker does not open again on that profile. Result: pass (owner-marked 2026-10-30)
- **SKIN-21. The picker, the stand-down and a profile switch (WG-04).** With the picker up and a
  preview pending, `/wg disable` → it closes, the stored skin comes back, and nothing is saved;
  `/wg enable`, `/reload` → it opens again, because the player never closed it. Give a second profile
  **Azeroth** and close its picker; on a fresh profile preview **Obsidian**, then switch to the
  Azeroth profile → the picker closes and the popup wears **Azeroth**, never Obsidian or Ka0s
  Default; switch back → Ka0s Default, and the picker opens again. Result: pass (owner-marked 2026-10-30)
- **SKIN-22. One picker at a time across Ka0s addons (WG-04).** With WhatGroup and a second Ka0s addon
  that uses skins both on fresh profiles, `/reload` → one picker opens, its name line under the
  title naming one addon; close it → the other opens at once, naming the other. Reset both and `/reload` → press **Apply to all Ka0s addons** → both addons
  wear the skin and no second picker opens. Reset both again, `/reload`, enter combat and close the
  open picker → the waiting one opens only when combat ends. In combat, a pick, **Apply**, **Apply to
  all** and the gear each say they cannot be done in combat, and the close mark still closes it.
  Result: pass (owner-marked 2026-10-30)
- **SKIN-23. Other Ka0s addons unchanged (WG-01).** With WhatGroup on a non-default skin, open two
  other Ka0s addons' windows, debug consoles and settings pages → each looks and behaves exactly as
  before. Disable WhatGroup, `/reload` and compare → still unchanged. Result: pass (owner-marked 2026-10-30)
- **SKIN-24. The popup without the library (WG-01, WG-02).** Under the [Library-absent
  install](#library-absent-install) setup, `/wg test notify` → the popup draws in the colors it had
  before the run (gold labels, white values, gray placeholders, the 1px black edge) in the game's
  own fonts, with **Close** as Blizzard's button; there is no **Skin** tab, no picker at login, and
  `/wg set skin.skin obsidian` prints the library-absent CLI line. Fail: a Lua error, a blank title
  or a blank label. Result: pass (owner-marked 2026-10-30)
- **SKIN-25. The Font outline (WG-01 of the skin fonts run; LibKa0s v1.82.0, ruling D-06).** `/wg
  test` on **Ka0s Default** → no popup string has an outline, and Skin tab → **Font outline** reads
  *HUD text only* (the default since LibKa0s v1.83.0, D-10; the popup is window text, not a HUD).
  *All text* → with no reload every popup string takes a thin outline; *Off* → none; *HUD text only*
  → still none. `/wg get skin.outline` → `hud`; `/wg set skin.outline all` → the same as the dropdown;
  a profile from before this version keeps a stored *Off*, while *All text* comes back as *HUD text only*: it was
  that version's default, so AceDB never wrote it (D-10); `/wg set skin.outline thick` → refused, the value
  unchanged. Pick *Off*, `/reload` → still off; switch to another profile → that profile's mode
  (*HUD text only* on a new one); back → *Off*. Turn **Ignore fonts** on → the dropdown grays out and the
  popup keeps the game's own face. The debug console's log lines keep their monospace face and are
  never outlined. **Copy to every Ka0s addon…** with *Off* → another Ka0s addon wears *Off* too.
  Fail: a mode that needs a reload, a mode that does not survive `/reload` or a profile switch, an
  outlined log line. Result: Owner reported pass, 2026-10-31
- **SKIN-26. No font settings of its own (WG-01; ruling D-07).** `/wg config` → General's tabs and
  `/wg list` → there is no font size, color, flags or shadow setting anywhere (WhatGroup draws its
  text from the skin), so there is no *From skin* flags choice to check here; every string's
  outline follows SKIN-25's Font outline and nothing else. Fail: a font setting appearing, or a
  string whose outline ignores the Font outline. Result: Owner reported pass, 2026-10-31
- **SKIN-27. `/wg skin` (WG-01; LibKa0s v1.82.0, ruling D-16).** On a profile that has already closed
  the first-run picker, `/wg skin` → the **Choose a skin** window opens, naming **Ka0s WhatGroup**,
  exactly as SKIN-18's; pick, **Apply**, the gear and the close mark behave as SKIN-20 says. `/wg
  skin` again with it open → no second window. In combat on a dummy, `/wg skin` twice → each call
  prints a gray *cannot open the skin picker during combat* and nothing opens. `/wg disable`, then
  `/wg skin` → one line saying WhatGroup is disabled and naming `/wg enable`, and no picker; `/wg
  enable`. With a second Ka0s addon's picker up, `/wg skin` → a line saying it waits, and it opens
  when the other closes. Under the [Library-absent install](#library-absent-install) setup → `/wg
  skin is unavailable: the LibKa0s library did not load.` Fail: a picker that does not open on a seen
  profile, one that opens in combat or while disabled, a Lua error. Result: Owner reported pass, 2026-10-31
- **SKIN-28. Width parity across skins (WG-01; LibKa0s v1.82.0, ruling D-08).** `/wg test` on **Ka0s
  Default** with the Font outline on *All text*, its widest case, note how far the longest value line and the title
  run across the popup; then pick **Obsidian**, **Azeroth**, **Glass**, **High Contrast**, **Ember**,
  **WoW Midnight** and **WoW Forever** in turn → the text runs about as far in each (a few pixels
  either way), no label or value is cut or ends in an ellipsis, *Playstyle:*, *Instance:* and
  *Teleport:* are whole, and the teleport icon sits beside its label. Open `/wg debug` in each → the
  title-bar labels fit their bar and none overlaps the next. Repeat on **Ka0s Default** with the
  outline on *HUD text only*, the default → nothing clips. Fail: a skin whose text is clearly wider or narrower than Ka0s
  Default's, or any clipped string. Result: Owner reported pass, 2026-10-31
- **SKIN-29. The picker and the overrides (WG-01; LibKa0s v1.82.0, ruling D-10).** Set a **Font**
  override on the Skin tab, then `/wg skin` and preview another skin → the override clears and the
  previewed skin's own face shows; press the close mark → the old skin and the override both come
  back. `/wg skin` again, preview another skin and press **Apply** → the override stays cleared, and
  `/wg get skin.font` prints an empty value. Set a **Texture** override too and repeat with
  **Apply to all Ka0s addons** (a second Ka0s addon that uses skins loaded, with its own Font
  override) → every addon whose skin changed loses both overrides; an addon already on that skin
  keeps its own. Fail: an override that survives a preview or an Apply, or one a close does not
  bring back. Result: Owner reported pass, 2026-10-31
- **SKIN-30. Every media picker previews its entries (WG-F01, WG-F02; LibKa0s v1.83.0, D-08).** On a
  fresh client session, the first thing after login, `/wg config` → General → **Skin** → open **Font**
  → every row, the leading *Skin's default (…)* row too, is already drawn in its own face. Open
  **Texture** → every row shows its bar. Under **Azeroth** the pull-out wears the skin. Pick an entry
  from each → the pick lands as it did before and the row shows it; `/wg get skin.font` prints that
  key; **Reset font** and **Reset texture** bring *Skin's default (…)* back. Fail: a row in the wrong
  face or the default face, a texture row with no bar, or a stored key that differs from the name
  shown. Result: Owner reported pass, 2026-10-31
- **SKIN-31. The Font and Texture rows are the one Ka0s picker (M3-MEDIA; LibKa0s v1.84.0, LibKa0s#73,
  ruling of 2026-11-01).** WhatGroup's panel has no border row of its own, so these two rows stand for
  every media kind here. With **Look** on Azeroth, `/wg config` → General → **Skin** → open **Font**,
  then **Texture** → each pull-out and its scrollbar wear the skin, rows previewed as in SKIN-30.
  Switch **Look** to another skin with both pull-outs closed, open them again → they wear the new
  skin. Repeat with another addon loaded that vendors AceGUI-3.0-SharedMediaWidgets → the same picker,
  skinned the same way. Fail: a plain Blizzard-looking pull-out on either row, or a Lua error on open.
  Result:

- **SKIN-32. The title bar and the icon's edge (FS-WG-FIX; causes L9, A1).** `/wg test`, on a mapped
  dungeon so the teleport icon shows, then pick each skin → the title stays on the middle of its
  band, one band with no darker strip along its top and no line under it, and the first row stays where
  it was. The icon's edge takes the skin's own color (rulings of 2026-11-01) and is a flat
  1px outline in every skin (R3-L3, 2026-11-03): each non-default skin's in a color of its palette
  and none of them black, WoW Default's included, with no client tooltip edge, and gray (#4D4D57) on
  Ka0s Default (R4-L3). The icon's art is zoomed inside it, so the spell icon's own beveled edge never shows. Then on a learned teleport: the edge dims with the icon at 50% when
  not ready, hides with the button when no spell maps, and the icon's tooltip and click still work
  through it. In combat, `/wg set skin.skin obsidian` → the edge changes at once, with no
  `ADDON_ACTION_BLOCKED`. Fail: a darker double band, a title off the middle, an edge left behind
  when the icon hides, a click the edge eats, a blocked-action error, or a 2px or tooltip-art edge under any skin.
  (Amended by R3-FIX, 2026-11-03, after R3-L3.) Result: Failed (owner, 2026-11-02): re-opened as R3-L3
- **SKIN-33. What the re-vendor brought (LibKa0s v1.85.0).** Under **High Contrast**, hover the minimap
  button → the tooltip's title, lines and status words take the skin's tooltip colors; under Ka0s
  Default they look as before. `/wg debug` → the console's title bar is 30 high, 4px taller than it
  was, its labels on the middle, and its **Copy** window's bar matches. Clear **Ignore settings
  panel** on a non-default skin → on General, a section heading keeps the skin's face, a row's
  tooltip body takes the skin's tooltip color, the scroll bar's step arrows are the Ka0s chevrons in
  the skin's tint, the landing page's slash command rows take the skin's colors; on **Profiles**, the
  delete confirmation wears the skin. Tick the row again → all of that is stock, and another addon's
  delete confirmation stays stock throughout. Fail: a stock mark or a Blizzard arrow beside a skinned
  control with the Scope cleared, or a skinned box for another addon. Result: Passed (owner, 2026-11-02)
- **SKIN-34. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, schema v2).** Before
  updating, set the Skin tab's **Font** to *Ka0s Friz Quadrata TT* in two profiles and log out. Update and
  fully restart the client (a new font file) → `/wg test`: the popup draws in Ubuntu and the Font row
  reads *Ka0s Ubuntu*; switch to the other profile → the same. Fail: the game's default face, or the row
  still naming Ka0s Friz Quadrata TT. Result: not run
- **SKIN-35. A dropdown's list closes on a press outside it (R4-RV; LibKa0s R4-L1, OptionsCombat minor 4).**
  `/wg config` → Skin tab: open the **Font** picker's list, then left-click empty space on the settings
  page → the list closes and nothing under the click changes. Open it again and click another dropdown
  on the page → the Font list closes and that dropdown's list opens. Open a list and pick a row → it applies and closes as
  before; scroll the list with its scroll bar → it stays open. On **Profiles**, open **Existing
  Profiles** and click outside it → it closes. Repeat once in combat → the same, with no
  `ADDON_ACTION_BLOCKED`. Another addon's AceGUI dropdown outside a Ka0s window keeps its stock
  behavior. Fail: a list that stays open after an outside press, a click that closes the list but
  also lands as a pick, or a blocked-action error. Result:
- **SKIN-36. The dark gold title band, no line under any title, the icon's outline (R4-RV2; LibKa0s
  R4-L2, R4-L3, R4-SEP).** On **Ka0s Default**, `/wg test` on a mapped dungeon → the popup's title band
  is an opaque dark gold gradient, lighter at the top than at the bottom, under the
  gold title, and nothing draws a line between the band and the first row. The teleport icon's 1px
  outline is a mid gray (#4D4D57), no longer black. `/wg debug` → the console's title bar has no line
  under it; its **Copy** window's bar neither. `/wg config` → General → **Skin**: Ka0s Default's
  second swatch is the band's dark gold. Pick **Obsidian**, then **Ka0s Default** → the band
  and the outline follow each skin and no line appears under the title in either. The settings pages'
  own header rule stays. Fail: a black or translucent band under Ka0s Default, a line under the
  popup's or the console's title, a black teleport outline under Ka0s Default, or a Lua error. Result:
- **SKIN-37. The popup is built with no divider (R4-SEP).** `/reload`, then `/wg test` on **Ka0s Default** →
  nothing draws between the title band and the first row, across the band's whole width. Drag the
  popup by its title bar → it moves, and the first row sits 8px under the band as before. Pick
  **High Contrast**, then **Ka0s Default** → the rows stay put under the band, and no line appears in
  either. Fail: a thin line or a gap of another color under the title, a row overlapping the band,
  or a Lua error. Result:
- **SKIN-38. The teleport icon keeps the window outline (R4-RV3; LibKa0s R4-L4).** With CombatTrail,
  MultiMeters or PartyFrameEnhanced also loaded, on **Ka0s Default**, `/wg test` on a mapped dungeon →
  the teleport icon's 1px outline is the window's mid gray (#4D4D57), as in SKIN-36, while those
  addons' HUD icons (Combat Trail's race HUD spell rows, MultiMeters' meter row icons, the party cast bar's
  spell icon) keep a black edge. Pick **Obsidian**, then **Ka0s Default** → the teleport outline
  follows each skin and comes back gray. Fail: a black teleport outline under Ka0s Default, an
  outline that stays on Obsidian's color after the switch back, or a Lua error. Result:
- **SKIN-39. A darker title band, the library windows' band, and the skin list closes on an outside
  press (R5-RV; LibKa0s R5-L1, R5-L2, R5-L3, R5-L4).** On **Ka0s Default**, `/wg test` → the popup's
  title band is the same dark gold gradient, a step darker than round 4, and the gold title still
  reads clearly on it. `/wg debug` → the console's header band is the same darker gold, flush inside
  its edge, with its title and its Close, Clear and Copy buttons on the band's vertical middle; its
  **Copy** window's band and title the same. `/wg skin` → the skin picker window's title and close
  sit on its band's vertical middle. Open its skin list, then press the window's body → the list
  closes; open it again and press the game world → it closes; open it again and press the **Font**
  dropdown → the skin list closes and the Font list opens. Fail: a band as light as round 4's, a
  console or copy window with no band, a title or close above or below the band's middle, a skin list
  that stays open after any of the three presses, or a Lua error. Result:
- **SKIN-40. The popup's header on the band, like Loot History's (R5-WIN; LibKa0s R5-L3).** With Loot
  History's browser open beside it for reference, `/wg test` on **Ka0s Default** → the popup's title
  band sits flush inside the 1 px edge on the top, left and right, with no strip of body color
  between edge and band, and only one band (no darker double band). The title's letters sit on the
  band's vertical middle, as Loot History's do. Pick **WoW Midnight** (the 2 px edge), then
  **Obsidian**, **WoW Default** and back to **Ka0s Default** → in each the band stays flush inside
  that skin's edge, the title stays on its middle (by the skin's alignment), the first row stays 8 px
  under the band, and dragging the popup by its title still moves it. Fail: a gap of body color
  above or beside the band, a title above or below the band's middle in any skin, a band that does
  not move with the skin's edge, a drag that no longer works, or a Lua error. Result:
- **SKIN-41. The skin picker on the round 6 cut (R6-RV; LibKa0s R6-L1, OptionsSkinPicker minor 11).** `/wg
  skin` → the picker opens with its dropdown, eye, gear, **Apply** and close mark, and lists every skin.
  Close it once by each route (**Apply**, the gear, the close mark, **Escape**) → each closes it with
  no Lua error, and `/wg skin` opens it again each time. Fail: a picker that does not open, a close
  route that leaves it up, or a Lua error. Result:
- **SKIN-42. The picker's preview is test mode, and every close puts it back (R6-PV; LibKa0s R6-L1,
  `spec.preview` mode "test").** With the popup closed and test mode off, `/wg skin` → test mode
  turns on: the popup opens with the sample group in the skin worn, the Master controls **Test
  mode** box reads ticked, and the picker stays in front of the popup, clickable. Press the eye →
  test mode turns off and the popup closes; the eye dims and its tooltip says test mode is off.
  Press it again → test mode is on, the popup back, the eye lit, its tooltip saying it is on. Close
  the picker by each route in turn, reopening it with `/wg skin` each time: **Apply**, the gear, the
  close mark, **Escape** → each time test mode turns off and the popup closes. `/wg disable` with
  the picker up → the same, then `/wg enable`. Turn test mode on first (`/wg test`), then `/wg skin`
  → it stays on; press the eye (off), then close → test mode is on again. With a real group's popup
  up (`/wg show` after a join), `/wg skin` → the popup keeps the real group and test mode stays
  off; press the eye → the sample shows; close → the real group's popup is back. Again over the real
  popup: press the eye (the sample shows), enter combat (test mode ends, the popup closes), leave
  combat and close the picker; then `/wg test`, `/wg skin`, press the eye → test mode turns off and
  the popup closes, with no real group's popup coming up; close → test mode is on again. In combat, with
  test mode off, press the eye → the gray "cannot start test mode during combat" line, and nothing
  turns on, so the close turns nothing off. Fail: test mode not on at a show over the closed popup,
  an eye that only turns it on, a close by any route that leaves test mode on or a player's test
  mode off, the real popup lost after the close, the popup over the picker, or a Lua error.
  Result:

- **SKIN-43. A new profile wears the client's default skin (AD-DS-WG, skinning-§2).** On Retail, in
  `/wg config` → Profiles, create a new profile → `/wg get skin.skin` prints `ka0s` and the popup
  (`/wg test`) wears Ka0s Default. Switch back to your own profile → its stored skin comes back
  unchanged. Fail: a new profile on any other skin, a stored choice rewritten, or a Lua error.
  Result:

- **SKIN-44. The skin notice waits out combat through the library's retry (LibKa0s v1.129.0,
  O.SkinNoticeArm, LIB-PCS-25).** With WhatGroup the only Ka0s addon enabled, `/run
  WhatGroupDB.global.skinNotice = nil`, log out, and log back in beside a training dummy; attack it
  at once, before the login start fires → no picker in combat; leave combat → the skin picker shows
  within about five seconds, once. Repeat, typing `/wg disable` while still in combat → leave
  combat and wait ten seconds: no picker. Fail: a picker in combat, a picker twice, a picker on a
  disabled addon, or a Lua error.
  Result:
- **SKIN-45. Reset all re-offers the picker with its preview kept (LibKa0s#135 RV130-SF-1).** Close
  the skin picker, make sure test mode is off, then `/wg resetall` → **Yes** → the skin picker opens
  and its preview shows the popup in test mode under the amber strip. Chat shows `Test mode on` and
  no `Test mode off` straight after it. Close the picker → test mode ends and the popup goes. Fail:
  `Test mode on` then `Test mode off` at once, a picker with no popup behind it, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **SKIN-46. The teleport icon cropped 0.08 (IR-R-WhatGroup, LibKa0s v1.138.0, skinning-§11).**
  `/wg test` on a mapped dungeon so the teleport icon shows, then pick Ka0s Default, WoW Default and
  Glass in turn → the spell art fills the icon cropped a little tighter than before (8% a side, was
  7%): none of the spell icon's own beveled border shows inside the skin's 1px outline, and the art
  is not visibly zoomed past its subject. Then on a teleport on cooldown and one not learned → the
  desaturated icon keeps the same crop. Fail: a sliver of the art's own border inside the outline,
  an uncropped icon after a skin switch or a reopen, or a Lua error.
  Result: owner reported pass (2026-12-25)
- **SKIN-47. The popup title is bounded by its marks (LibKa0s#140, LibKa0s v1.138.0).** `/wg test`
  under each skin → `WhatGroup` (and `WhatGroup — Test mode`) sits on the middle of the title band,
  whole, with no ellipsis and clear of the lock, settings and close marks. `/wg debug` → the console's
  title is whole too. Fail: a title clipped, cut to an ellipsis at the popup's normal width, drawn
  under a mark, or off the band's middle.
  Result: owner reported pass (2026-12-25)

## Window fade

The window fade (LibKa0s#98, LibKa0s v1.134.0; FF-2 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`). The popup parents the secure teleport button, so it is a
protected frame: it **fades in** on every show and **closes at once**, never fading out. The
library's own windows (the debug console, its copy window) fade in and out; the skin picker fades in
only. Escape on a library window still closes it at once. Start each check at the defaults (fade on,
0.2 s in, 0.2 s out).

- **FADE-1. The Window tab (FF-2).** `/wg config` → **General** → **Window** → three rows: *Fade
  windows and displays* (ticked), *Fade-in duration (s)* and *Fade-out duration (s)* (both 0.2, a
  slider from 0 to 1 in 0.05 steps), each with a tooltip. Untick the fade → both sliders gray out;
  tick it again → they come back. `/wg get window.fadeIn` → 0.2; `/wg set window.fadeIn 0.5` → the
  slider reads 0.5. **Defaults** puts all three back. Switch to a second profile → it has its own
  three values. **Fail:** a missing row, a slider that stays live with the fade off, or a Lua error.
  Result: pass (owner-marked 2026-12-16)
- **FADE-2. The popup fades in and closes at once (FF-2).** `/wg test` → the popup fades in over
  about a fifth of a second rather than appearing at once. **Close** → it is gone at once, with no
  fade-out. `/wg test` again → it fades in again. **Fail:** a popup that pops in, one that lingers or
  fades on Close, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FADE-3. A double toggle reverses (FF-2).** Set *Fade-in duration (s)* to 1. Bind **Show window**
  (General > Keybindings) and press it twice quickly → the first press starts the fade-in, the second
  closes the popup at once part-way through; a third press fades it in again from nothing and it ends
  at full opacity. The launcher menu's **Show window** does the same. **Fail:** a second press that
  leaves the popup up, a popup stuck half-faded, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FADE-4. 0 s is instant (FF-2).** Set *Fade-in duration (s)* to 0 → `/wg test` → the popup appears
  at once. Set *Fade-out duration (s)* to 0, `/wg debug`, then close the console → it closes at once.
  **Fail:** any fade at 0 s. Result: pass (owner-marked 2026-12-16)
- **FADE-5. The setting off (FF-2).** Untick *Fade windows and displays* → `/wg test` → the popup
  appears at once; `/wg debug` opens the console at once and its close button hides it at once.
  **Fail:** any fade with the setting off. Result: pass (owner-marked 2026-12-16)
- **FADE-6. The opacity it fades to (FF-2).** Set *Master opacity* to 0.5 → `/wg test` → the popup
  fades in and settles at half opacity, never flashing to full first. Close it, set *Fade-in duration
  (s)* to 1, `/wg test`, and drag *Master opacity* to 0.8 while it fades → it ends at 0.8. **Fail:**
  a popup that ends at full opacity, a jump in its opacity, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FADE-7. A close in combat mid-fade (FF-2).** Set *Fade-in duration (s)* to 1. Beside a training
  dummy, `/wg test`, and attack the dummy while the popup is still fading in → *Test mode off — combat
  started*, and the popup vanishes and stays invisible (combat ends its fade-in at once, at the
  hidden popup's opacity of 0); no `ADDON_ACTION_BLOCKED` naming WhatGroup. Leave combat →
  it is really hidden (Escape opens the game menu). Also: with a group captured (`/wg show` opens it), close the
  popup, then in combat `/wg show` → *Popup deferred until combat ends.*, and it fades in when combat ends. **Fail:** a popup that comes
  back at the fade's end, a blocked-action error, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FADE-8. The library windows fade out (FF-2, LibKa0s v1.134.0).** `/wg debug` → the console fades
  in; its close mark → it fades out over about a fifth of a second. Its **Copy** window fades in and
  out the same way. Press Escape on an open console → it closes at once. Set *Fade-out duration (s)*
  to 1 → the console's close takes about a second. **Fail:** a window that pops in or out, one that
  ignores the Window tab, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FADE-9. Tool window scale (RV-WG, LibKa0s#167).** `/wg config` → **General** → **Window** → a fourth
  row, *Tool window scale*, 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/wg debug`) → the
  console grows around its own center. Open the copy window (the console's **Copy**) and the skin picker
  (`/wg skin`) → both are larger, and each opens where it did before. `/wg test` → the popup keeps its
  size (its own is *Master scale*). Set the row back to 1 → every open window returns to its size.
  **Fail:** a window that jumps, one that opens somewhere else or off screen, the popup changing size, or
  a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-10. A composed row's tooltip says its default (RV-WG, LibKa0s#168).** Hover **Master controls** →
  *Master scale*, then **Window** → *Fade-in duration (s)* and *Tool window scale*. Each tooltip gives the
  default once (`Default: 1.`, `Default: 0.2 seconds.` and `Default: 1.`), before any "Needs ..." line.
  **Fail:** no default, the default twice, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **FADE-11. Tool window scale names this addon's windows (R2-WG, LibKa0s#179).** `/wg config` → **General** →
  **Window** → hover *Tool window scale* → "Scales this addon's debug console, copy and skin picker windows.
  Separate from Master scale.", then "Default: 1." Open each: `/wg debug`, the console's **Copy** and
  `/wg skin`. **Fail:** an export, simulator, performance or icon window named, one of the three missing, or a
  Lua error. Result: pass (the owner's word, 2027-01-01)

## Library-absent install

Quit the game and rename `Interface/AddOns/WhatGroup/libs/LibKa0s` to `libs/LibKa0s.off` first,
and disable every other Ka0s addon on the AddOns list: each ships its own LibKa0s, and LibStub
hands WhatGroup that copy, so nothing here degrades while one of them loads. Rename the folder
back, re-enable the others and `/reload` when done. The eleven seam files (`core/CoreSetup.lua`,
`core/SkinSetup.lua`, `core/Compat.lua`, `core/EnvSetup.lua`, `core/MediaSetup.lua`, `core/DebugLogSetup.lua`,
`core/LauncherSetup.lua`, `core/LifecycleSetup.lua`, `settings/OptionsSetup.lua`,
`settings/SchemaSetup.lua`, `settings/Slash.lua`) each fall back; only a real broken install
proves they do.

- **DEGRADED-1. It loads, and the CLI says it is gone.** Log in, `/wg list` → zero Lua errors at
  load, and `/wg list` prints one `[WG]` line, *The LibKa0s library is missing from this
  installation of Ka0s WhatGroup (expected in libs/LibKa0s), so the settings CLI is unavailable.*,
  not a listing: the schema CLI is the library's. That the schema itself loads whole is headless
  (`tests/test_libka0s_degraded.lua` "degraded: every HAND-WRITTEN schema row survives the options
  library's absence (options-ui-§1)"). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-2. The notices, counted.** `/wg config` twice, `/wg debug on`, `/wg debug` twice →
  every notice is one `[WG]` line starting *The LibKa0s library is missing from this installation
  of Ka0s WhatGroup (expected in libs/LibKa0s)*, with only the tail differing (reduced built-in
  fallbacks; settings panel unavailable; no minimap button and no broker plugin; debug console
  window unavailable; settings CLI unavailable). The printer's notice appears exactly once per
  session; the launcher notice once, at login; the settings notice twice (login and the first
  `/wg config`, not the second); the console notice twice (`/wg debug on` and the first bare
  `/wg debug`, not the second). Result: pass (owner-marked 2026-10-10)
- **DEGRADED-3. The debug flag still flips.** `/wg debug on` → it reports the flag flipping; only
  the window is lost. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-4. Library-owned verbs say so.** `/wg disable`, `/wg enable`, `/wg test on`,
  `/wg diagnostics`, `/wg debug diagnostics`, `/wg profile`, `/wg profile Alt` → each prints one
  `[WG] <verb> is unavailable: the LibKa0s library did not load.` line, raises nothing, and moves
  nothing: the addon stays enabled, no popup opens, no report is written, no profile switches.
  The verb named is `/wg disable`, `/wg enable`, `/wg test`, `/wg diagnostics` for both report
  forms, and `/wg profile` for both profile forms. Result: pass (owner-marked 2026-10-10)
- **DEGRADED-5. The popup without the art.** `/wg debug` → no console window (the window is the
  library's), and nothing prints once DEGRADED-2 has spent the console notice. `/wg test notify`
  → the chat summary and the popup, whose footer still reads `Close` alone. A blank footer button
  or a Lua error is the failure. Result: pass (owner-marked 2026-10-10)

## Non-English client

Run on a client set to **deDE or frFR**, the two locales ConsumableMaster LOC-1 and KickCD LOC-1
use. Nearly everything the addon shows about a group comes from the client in the player's
language: `info.fullName` and `info.shortName` from `C_LFGList.GetActivityInfoTable`,
`info.playstyleString`, the `GROUP_FINDER_GENERAL_PLAYSTYLE1` to `4` globals (read into
`Labels.PLAYSTYLE` once, at file load), and `Compat.GetSpellName`, which goes into the teleport
button's `/cast` macrotext. What the addon prints itself (every `NS.L` label, the banner) is English
on every client, which is its scope and not a defect; PANEL-14 checks those render as prose. The
`/wg test notify` fixture is English by construction, so use a real group. No step here has a
headless stand-in: `tests/wow_mock.lua` answers enUS for every string the capture path reads.

- **LOC-1. A real German or French activity name.** Apply to a group and let the popup appear
  (LFG-1) → the Instance row shows the client's own activity name, Type a short name or the
  group-type label, Playstyle the server's wording. Fail: `Unknown` in Instance (`fullName` came
  back empty and `applyActivityInfo`'s `activityName` fallback missed it), or mojibake or `?`
  glyphs. Result: pass (owner-marked 2026-10-10)
- **LOC-2. Field width.** Read the popup and the chat summary with that longer name → it fits its
  row or truncates cleanly at the field's edge. Fail: text over the border, over the next field, or
  a frame pushed wider than the screen. Result: pass (owner-marked 2026-10-10)
- **LOC-3. Playstyle, including the load-time read.** With the popup up, `/dump
  GROUP_FINDER_GENERAL_PLAYSTYLE1`, then `2`, `3` and `4` → four non-empty strings in the client's
  language, and a Playstyle row that reads as words. Fail: any nil, which stays nil for the whole
  session; record which. Result: pass (owner-marked 2026-10-10)
- **LOC-4. The teleport casts by the client's name.** A popup for a teleport you know: hover, then
  click (TELE-1) → the tooltip is the localized spell tooltip and the click casts. Fail: a click
  that does nothing while the button is drawn ready, meaning the macrotext holds a name this client
  does not answer to. Result: pass (owner-marked 2026-10-10)
- **LOC-5. The two `IsSpellKnown` readers agree.** `Compat.IsSpellKnown` asks
  `C_SpellBook.IsSpellKnown` first, then the `IsSpellKnown` global, then answers false; the first
  rung was built from Blizzard's generated API documentation (12.1.0, build 69587) and has never
  been checked in a client. Pick a teleport you know and one you do not. `/dump
  C_SpellBook.IsSpellKnown(<learned>)`, `/dump IsSpellKnown(<learned>)`, then both for the unlearned
  one, and record on issue #15:

  ```
  client build (/dump GetBuildInfo()):
  client locale (/dump GetLocale()):
  learned spellID:            C_SpellBook.IsSpellKnown = ___   IsSpellKnown = ___
  unlearned spellID:          C_SpellBook.IsSpellKnown = ___   IsSpellKnown = ___
  did C_SpellBook.IsSpellKnown exist at all? (yes / no, it errored)
  ```

  → both resolve and agree: true for the learned spell, false for the other. Fail: either call
  errors, or they disagree, which needs a decision about which reader is right; until then the
  popup's learned and not-learned states are suspect (TELE-2). Re-run on patch day and whenever the
  popup calls a learned teleport unlearned. [compat-layer.md](./compat-layer.md) has the reasoning.
  Result: pass (owner-marked 2026-10-10)
- **LOC-6. Nothing else moved.** On this client run INSTALL-1 to INSTALL-4, COMBAT-1, COMBAT-2,
  POPUP-1, POPUP-3 to POPUP-5, TELE-1 to TELE-4, TELE-6, COMBAT-6 to COMBAT-10, COMBAT-12 and
  LFG-1 → identical to English. Fail: any Lua error, meaning a localized string reached code that assumed
  an English one. Result: pass (owner-marked 2026-10-10)

## Pending sign-off

On 2026-10-10 the owner marked every check in this file as passed, recorded on its
`Result:` line as `pass (owner-marked 2026-10-10)`; a check that already carried a dated owner pass
keeps it. On 2026-10-24 the owner reported that every check of the keybindings, settings layout and
frame layering run passed (PANEL-2, PANEL-21, PANEL-22, COMBAT-13, COMBAT-14, LAUNCH-17 to
LAUNCH-19), recorded on each `Result:` line as `pass (owner, 2026-10-24)`. POPUP-10's probe records
an observation and is never marked passed; its 2026-10-24 run is recorded as reported passing, with
no observation text captured. A check added or rewritten after that date is listed here until its
`Result:` line records a pass.

On 2026-10-30 the owner reported that every check of the skinning rollout (Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, items WG-01 to WG-05) and the skin library follow-ups
(Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, items WG-RV and WG-02, LibKa0s
v1.81.0) passed: PANEL-2 (amended: the Skin tab in the strip) and SKIN-1 to SKIN-24 (SKIN-9, SKIN-18
and SKIN-22 as amended by the follow-ups), each recorded on its `Result:` line as
`pass (owner-marked 2026-10-30)`. LAUNCH-18 (amended: Keybindings after Skin) already recorded a pass
and keeps its `pass (owner, 2026-10-24)`.

On 2026-10-31 the owner reported that every check of the skin fonts and feedback run
(Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`, item WG-01, LibKa0s v1.82.0) and
the font pickers and skin faces run (Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`, items WG-F01 and WG-F02, LibKa0s v1.83.0) passed:
SLASH-1, SKIN-1, SKIN-2, SKIN-5, SKIN-6, SKIN-9, SKIN-17 and SKIN-25 to SKIN-30, each recorded on its
`Result:` line as `Owner reported pass, 2026-10-31`.

Owed from the findings remediation (Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`,
items FX-WG-PERF and FX-WG-SIZE, 2026-10-31): the new POPUP-11, POPUP-12 and LAUNCH-20; and from its
M3-MEDIA item, 2026-11-01: the new SKIN-31.

Owed from the full skinning run (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, items FS-WG-RV
and FS-WG-FIX, LibKa0s v1.85.0, 2026-11-01): the new SKIN-32 and SKIN-33, and SKIN-1 and SKIN-10,
whose expected results changed and which lost their owner pass marks. FS-WG-GATE (the re-cut tag's
per-skin values and `S.IconBorder` on the icon's Texture) moved SKIN-32's expected edge, a check
still owed, so no pass mark moved. This addon draws no bar, glow or cover, so no other check changed.

The owner's third smoke round (Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`, R3-FRIZ) adds SKIN-34 and re-opens SKIN-6, whose WoW Default face is now Ka0s Ubuntu; its pass mark came off.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: POPUP-11, SKIN-1, SKIN-10 and SKIN-33. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SKIN-32.

The round's R3-FIX (LibKa0s v1.85.0 re-cut at fd57b83: every skin's icon border is Solid 1px, and the icon's zoom reaches the teleport icon's Texture) amends SKIN-32's expected edge and re-opens SKIN-1, whose teleport icon edge is 1 px where it was 2; its pass mark came off.

The owner's fourth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, R4-RV: LibKa0s v1.85.0 re-cut at 7404d96, whose OptionsCombat minor 4 closes an AceGUI dropdown's list on an outside press on a Ka0s surface) adds SKIN-35. No addon code moved and no pass mark came off.

The round's second milestone (R4-RV2: LibKa0s v1.85.0 re-cut at bea4ac8, R4-L2's dark gold title band, R4-L3's `icon.outline` and R4-SEP's no line under a window title) adds SKIN-36 and amends SKIN-1, SKIN-3 and SKIN-32, whose title band, divider and Ka0s Default icon edge moved. SKIN-1 and SKIN-32 carried no pass mark. SKIN-3 keeps its 2026-10-30 mark for the repaint it checks, whose list loses only the divider.

R4-SEP (the same round) drops the popup's own `f.divider` texture, which the library already hid, and adds SKIN-37. No pass mark came off.

The round's M2b (R4-RV3: LibKa0s v1.85.0 re-cut at 2a78817, R4-L4's `opts.hud`, which draws a HUD icon's edge in `icon.border` and never `icon.outline`) adds SKIN-38. The popup is a window, so the teleport icon passes no `hud` and keeps SKIN-36's outline. No addon code moved and no pass mark came off.

The owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, R5-RV: LibKa0s v1.85.0 re-cut at 17d18aa, R5-L1's darker title band, R5-L2's band over a backdrop window's fill, R5-L3's `S.Band` and `S.Header`, R5-L4's skin list that closes on an outside press and R5-L5's cropped library icons) adds SKIN-39 and drops SKIN-36's quoted round 4 hexes, which the darker band made stale. The degraded facade gains `Band` and `Header`. No pass mark came off.

R5-WIN (the same round) lays the popup's header on the library's band through `S.Header`: the drag bar takes the band's rect at Shell's own inset and the title is anchored by `title.align` to the band's middle. Adds SKIN-40. No pass mark came off.

The owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, R6-RV: LibKa0s v1.85.0 re-cut at 79d043d, R6-L1's skin picker preview contract, `OptionsSkinPicker.lua` minor 11 and no other file) adds SKIN-41. No facade name, stub or `VOCAB` entry moves, and no pass mark came off.

R6-PV (the same round) moves the picker's eye onto `spec.preview` in test mode: the picker shown over a closed popup turns test mode on, the eye toggles it, and every close puts it back. Adds SKIN-42 and amends SKIN-19, whose eye now toggles; its pass mark came off. Its review added a SKIN-42 step: a real popup the eye covered, once combat ended that test mode, is not brought up by a later picker's eye.

R6-RV2 (the same round, LibKa0s v1.85.0 re-cut at 550ef68, R6-SIM-L's Master controls Sim mode checkbox, `OptionsCompose.lua` minor 19 and no other file) adds PANEL-23. WhatGroup has no simulation and passes no `isSimMode` or `toggleSim`, so its Master controls tab is unchanged. No facade name, stub or `VOCAB` entry moves, and no pass mark came off.

Owed from the first seed validation (`docs/seed-research/2026-11-15-retail/`, Retail build
12.1.5.70783, Ka0sAddonsCommonTasks#1): the new TELE-7 (Brackenhide Hollow moved from `2080` to
`2520`) and TELE-8 (Scarlet Halls and Scarlet Monastery swapped back). No other check changed.

Owed from the LibKa0s v1.105.0 adoption (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`,
item AD-86-WG, LibKa0s#86): the new POPUP-13, the popup's title-bar settings and close marks. No other
check changed: the footer Close, ESC and the drag keep their checks (POPUP-4, POPUP-5, POPUP-7).
Its review amended POPUP-13: the owner's call on the gear leaving the popup up over the panel, and a
combat click on the gear that leaves the popup unchanged.

Owed from the same adoption (item AD-92-WG, LibKa0s#92, standalone-windows *Tooltip placement*): the
new TELE-9, the teleport spell tooltip beside the popup. TELE-1 and TELE-3 keep their checks (the
tooltip shows, on cooldown too) and only TELE-9 says where it opens. The title-bar marks' tooltips
(POPUP-13) and the minimap button's (the launcher's) are the library's and did not change here.

Owed from the same adoption (item AD-87-WG, LibKa0s#87, preview-mode *Sample characters*): the new
TEST-13, the sample group's leader read from LibKa0s-Sim-1.0's shared set (`Mockshield-Mockrealm`,
the set's tank), and POPUP-1 amended to that name, its pass mark off. No other check changed: the
sample title, role and teleport are as they were.

Owed from the adoption feedback run (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, item
AF-HDR-WG, standalone-windows *Which marks a window owes*, v2.115.0): the new POPUP-14, the popup's
header lock mark, and SLASH-13, the `/wg lock` and `/wg unlock` verbs. SLASH-1 is amended to the
eighteen help rows, its pass mark off, and POPUP-13 to the three marks it now sees. The bottom Close
keeps POPUP-4 and its new register row. The re-vendor of LibKa0s v1.107.0 (AF-RV-WG) moves only the
drag strip, which this addon does not build, so it owes no check of its own.

Owed from the skin-defaults run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, item
SD-RV-WG, LibKa0s v1.108.0): no check of its own. The release moves call-outs, arrows, charts, data
bars, footers and option composers, and this addon builds none of them. The library-absent popup now
takes its two edge colors from `NS.SKIN_FALLBACK`, which holds the same values, so it draws as before.

Owed from the feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`, items
FB-RV-WG and FB-T-WG, LibKa0s v1.112.0, standard v2.119.0): the new POPUP-15, the gear on the
non-companion popup. The re-vendor moves class-color resolution (Core minor 20), the disabled
primary button (SkinPaintControls minor 21), the header's companion option (WidgetsHeader minor 2),
the copy window (WidgetsCopyWindow minor 7) and High Contrast's HUD shadow (SkinDefsOthers minor 11).
This addon resolves no class color, has no primary button and draws no HUD text, so no other check
changed and no pass mark came off. The debug console's Copy window now shows the X alone.

Owed from round 2 of the feedback batch (Ka0sAddonsCommonTasks
`docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, item FB2-WG-01, LibKa0s v1.113.0, standard
v2.120.0): no check of its own. The re-vendor moves the simulator (Sim minor 5: every start shows the
step panel, and the shared sample crowd) and the library's own dropdown menu (WidgetsDropdown minor
4: a selected row stands off a plain one). This addon runs no simulator, and its only dropdowns are
the settings page's AceGUI pullouts, which the standard's selected-row rule leaves out of scope. The
sample leader's library-absent copy is gone, so a load without the Sim major shows `Unknown`; with
the major loaded, as the TOC always does, TEST-13's `Mockshield-Mockrealm` is unchanged and no pass
mark came off.

Owed from the LibKa0s v1.124.0 adoptions (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`,
item RV124A-WG): the new TELE-10, the teleport tooltip placed through `PlaceOr`, re-placed as it grows
and hidden on leave only while the button owns it, and POPUP-16, the lock mark's face repainted
through its own `SetArt`. TELE-9's placement is unchanged, so it keeps its check. The keybind test
change is test-only and owes no check.

Owed from the LibKa0s v1.129.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`,
item RV-WhatGroup): the new SKIN-44, the skin notice's combat retry now armed by the library's
`O.SkinNoticeArm` through this addon's AceTimer. The rest of the release reaches this addon as
hygiene: no member it calls changed shape, the popup's header marks draw as before (no tint is set),
and no pass mark came off. The popup title's brand span is now built by the facade's `S.Escape`
with the same bytes (SKIN-1 and the skin-switch title checks cover it).

Owed from the settings rework (`docs/settings-rework/2026-12-09/`, Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`): PANEL-21, re-opened for the tooltip tails (`Needs Print to chat.`
on the seven line toggles, the Master scale location on *Width (px)* and *Height (px)*) and the new
step that grays out the seven line toggles while *Print to chat* is off. No row
moved and no label changed, so PANEL-2 keeps its pass. The landing page's logo now takes the
library's size, the same 300 it passed before, so PANEL-1 keeps its pass.

Owed from the test and sim mode re-look (`docs/test-sim/2026-12-09/`, Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`, TS-1): the new TEST-14, test mode's amber strip docked under the
title bar, its right-click end and the rows moved down while it shows. No other check changed: the
sample, its title and every way test mode ends keep their checks (TEST-2 to TEST-11).

Owed from the same re-look (TS-2): the new TEST-15, the held state word `/wg test sparse` and
`/wg test notify sparse`. TEST-4 is amended to the four-line usage that names the word, its pass
mark off.

Owed from the same re-look (TS-4): the new TEST-16, the sample's dungeon and teleport spell read
on the live client, and the season check that keeps the `+12` sample current.

Owed from the LibKa0s v1.130.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`,
`docs/revendor/2026-12-09-v1.130.0/`, B1): the new COMBAT-16, the reset popup's accept refused in
combat through `O.RefuseInCombat`, and COMBAT-1, amended so its in-combat **Yes** is refused, its
pass mark off.

From the same re-vendor (B3, options-ui-§7 U-05b(c), G-08): PANEL-2, amended so the delay leads
*Notifications* with no **Timing** heading over it, its pass mark off.

On 2026-12-10 the owner reported that every WhatGroup check on the addon polish smoke list
(Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/SMOKE.md`) passed: PANEL-2, PANEL-21, COMBAT-1,
COMBAT-16, TEST-4, TEST-14, TEST-15 and TEST-16, each recorded on its `Result:` line as
`pass (owner-marked 2026-12-10)`. TEST-16's pass confirms Windrunner Spire in this season's Mythic+
rotation.

Owed from the LibKa0s v1.132.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
item RV-WG, `docs/revendor/2026-12-13-v1.132.0/`): the new TEST-17, the long sample (TS-3) and
the popup's values cut off at its right edge (LibKa0s#135 TS-SF-1); the new TEST-18, no real
character name in test mode (LibKa0s#138); and the new SKIN-45, Reset all re-offering the skin
picker after its session sweep (LibKa0s#135 RV130-SF-1). TEST-4 is amended to the five-line usage
that names `long`, and TEST-10 to the picker the reset re-offers; both pass marks are off.

Owed from the LibKa0s v1.133.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, M6,
item RV133-WG, `docs/revendor/2026-12-14-v1.133.0/`): the new DIAG-34, the debug console's minimize
mark (its two faces declared on the `LibKa0s icons:` line) and its fold to the title bar (LK-139).

Owed from the window fade (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, FF-1 and
FF-2, LibKa0s v1.134.0, `docs/revendor/2026-12-15-v1.134.0/`): the new FADE-1 to FADE-8, the General >
Window tab, the popup's fade-in and its close at once, and the library windows' fade; and PANEL-2
and SKIN-2, both amended to the **Window** tab in the strip, their pass marks off.

Owed from the 2026-12-16 test/sim re-look (`docs/test-sim/2026-12-16/`, TS2-1): the new TEST-19, the
one-shot preview's amber strip (preview-mode, *A preview that is not the test mode wears the test
strip*); and POPUP-1 and TEST-9, both amended to that strip, TEST-9's pass mark off.

Owed from the window-titles run (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`, WT-WG): the new
WT-1, the debug console titled with the plain name; and DIAG-1, amended to that title, its pass mark
off.

Owed from the perf, loads and windows run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`,
PL-R-WhatGroup, LibKa0s v1.137.0): the new DIAG-35, the popup's [TIMING] line per open, and the new
DIAG-36, the diagnostics report's timing section.

Owed from the Item Search redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks
`docs/2026-12-21-IS_REDESIGN_LK140/`, IR-R-WhatGroup, LibKa0s v1.138.0): the new SKIN-46, the teleport
icon cropped 0.08 through the library; the new SKIN-47, the popup title bounded by its marks (#140);
and the new PANEL-24, the settings tab bodies kept across switches (#160).

Owed from the LibKa0s v1.148.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item
RV-WG, `docs/revendor/2026-12-28-v1.148.0/`): the new FADE-9, Tool window scale (LibKa0s#167), and the
new FADE-10, a composed row's default sentence (LibKa0s#168). FADE-1 keeps its pass: its three rows are
as they were, with the fourth below them.

Owed from the LibKa0s v1.149.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`, item
R2-WG, `docs/revendor/2026-12-29-v1.149.0/`): the new FADE-11, the windows Tool window scale's tooltip
names (LibKa0s#179). No other check moves.

Owed from the 2026-12-30 test/sim re-look (`docs/test-sim/2026-12-30/`): the new TEST-20, the raid
sample `/wg test raid` (TS3-2); and TEST-4 (the six-line usage), TEST-15 (Leader reads `Unknown`),
TEST-17 (the server's playstyle text) and TEST-18 (the fourth sample), all amended, their pass marks
off.

Owed from the 2026-12-30 settings review (`docs/settings/2026-12-30/`): the new PANEL-25, the Group
line's checkbox (D-1); PANEL-2, amended to the line toggles' new pairs; and PANEL-21, amended to the
Notifications tab's new words (D-3). Both pass marks are off.

Owed from the 2026-12-30 debug coverage review (`docs/debug-coverage/2026-12-30/`): the new DIAG-37;
and LFG-1, amended to the role on the `[Invite]` line and the teleport line before `popup shown`, its
pass mark off.
