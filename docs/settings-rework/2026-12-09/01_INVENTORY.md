# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework`, run on `feat/2026-12-09-addon-polish` at `651dcc6`.
This is the first settings-rework bundle in this repo; no earlier `docs/settings-rework/<date>/` exists.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0 (2026-12-08)**, fetched from
  `raw.githubusercontent.com/tusharsaxena/WowAddonStandards/master` with `curl`. The sections were found by following the
  `STANDARDS.md` Sections list: `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`,
  `localization`, `testing`, `documentation` and `anti-patterns`.
- **Library:** LibKa0s **v1.129.0** (vendored, `CLAUDE.md` provenance line). The renderer rules below are read from
  `libs/LibKa0s/OptionsFlow.lua` (minor 3) and `libs/LibKa0s/OptionsTabbed.lua` (minor 3).
- **Register:** `docs/ARCHITECTURE.md` → `## Documented deviations` has no `options-ui` row that bears on layout. Its
  `options-ui-§1` row (route (b)) is about the library-absent load. Its `localization-§1` row covers the English
  literals in row labels and tooltips.
- **Latest audit and review:** `docs/audits/2026-12-08/` reports `options-ui` §5, §13 to §16, §20 and §21 clean
  (`02_DEVIATIONS.md:328`). `docs/reviews/2026-12-08/` has no settings-layout finding.

## 1.1 Row inventory

The rows come from `settings/Schema.lua` (host rows) and from the `Helpers.MasterControls` declaration in `settings/Panel.lua:151`, which composes the rows and splices them at the head of the array (`settings/Panel.lua`, `NS.SchemaRuntime.AddRows(MASTER_ROWS, 1)`).
No row carries `page`. `rowsForPage` returns the whole schema for every page key (`settings/OptionsSetup.lua:253`), so
every row belongs to **General**. No row carries `disabledIf` or `shownWhen`.

| Path | Page | Tab (`group`) | Subsection (`subgroup`) | Type | solo / skipRender / disabledIf / shownWhen | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `enabled` | General | Master controls | — | bool | composed | `MASTER_HOOKS.enabled` → `NS.Lifecycle:Set` (`settings/Panel.lua`); `modules/Diagnostics.lua:43` | the whole addon (the stand-down latch) |
| `visibility` | General | Master controls | — | string | composed | `modules/Frame.lua:217,459,1109` | the popup window (whether it can show) |
| `scale` | General | Master controls | — | number | composed | `modules/Frame.lua:134` | the popup window's look (`SetScale`) |
| `alpha` | General | Master controls | — | number | composed | `modules/Frame.lua:139` | the popup window's look (opacity) |
| `locked` | General | Master controls | — | bool | composed | `modules/FrameLayout.lua:51,128`; `core/LauncherSetup.lua:191` | the popup window (drag) and its header lock mark; the launcher menu |
| `state.debugConsole` | General | Master controls | — | bool | composed, session-only | `SESSION` table (`settings/Schema.lua:414`) → `NS.DebugLog:ConsoleCheckbox()` | the debug console window |
| `global.minimap.shown` | General | Master controls | — | bool | composed, global store | `GLOBAL` table (`settings/Schema.lua:460`) → `NS.Launcher:SetShown` | the minimap button |
| `state.testMode` | General | Master controls | — | bool | composed, session-only | `SESSION` table → `WhatGroup:TestModeCheckbox()` (`modules/Frame.lua`) | the popup window (sample content) |
| `notify.delay` | General | Notifications | Timing | number | solo | `core/WhatGroup.lua:991` | a decision: when the join flow fires, for **both** the chat summary and the popup |
| `notify.enabled` | General | Notifications | Chat summary | bool | solo | `core/WhatGroup.lua:860-865`; `modules/Diagnostics.lua:43` | chat output (the summary, master of the seven rows below it) |
| `notify.showInstance` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:829` (`NOTIFY_ROWS`, read only after the `notify.enabled` guard at `:861`) | chat output (one line) |
| `notify.showType` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:831`, as above | chat output (one line) |
| `notify.showLeader` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:835`, as above | chat output (one line) |
| `notify.showRole` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:837`, as above | chat output (one line) |
| `notify.showPlaystyle` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:843`, as above | chat output (one line) |
| `notify.showTeleport` | General | Notifications | Chat summary | bool | — | `core/WhatGroup.lua:849`, as above | chat output (one line) |
| `notify.showClickLink` | General | Notifications | Chat summary | bool | — (last, alone by position) | `core/WhatGroup.lua:887`, as above | chat output (the details link) |
| `frame.autoShow` | General | Notifications | Popup window | bool | solo | `core/WhatGroup.lua:1016` (read at fire time) | a decision: whether the popup opens on join |
| `frame.width` | General | Notifications | Popup window | number | — | `modules/Frame.lua:90-93` (clamped on read) | the popup window's look (size) |
| `frame.height` | General | Notifications | Popup window | number | — | `modules/Frame.lua:90-93` (clamped on read) | the popup window's look (size) |
| `skin.source` | General | Appearance (drawn as **Skin**) | — | string | skipRender | `core/SkinSetup.lua:82` | the skin (popup, console, settings pages) |
| `skin.skin` | General | Appearance | — | string | skipRender | `core/SkinSetup.lua:82` | the skin |
| `skin.ignorePanel` | General | Appearance | — | bool | skipRender | `core/SkinSetup.lua:83` | the skin's Scope (the settings pages) |
| `skin.ignoreFonts` | General | Appearance | — | bool | skipRender | `core/SkinSetup.lua:83` | the skin's Scope (fonts) |
| `skin.font` | General | Appearance | — | string | skipRender | `core/SkinSetup.lua:84` | the skin's font override |
| `skin.texture` | General | Appearance | — | string | skipRender | `core/SkinSetup.lua:84` | the skin's texture override |
| `skin.outline` | General | Appearance | — | string | skipRender | `core/SkinSetup.lua:85` | the skin's font outline |
| `skin.pickerSeen` | General | Appearance | — | bool | skipRender, drawn by nothing | `core/SkinSetup.lua:232` | the first-run skin picker's memory |

There are 28 schema rows: 8 composed, 12 on Notifications and 8 skin rows. `docs/settings-panel.md` → `## Current schema rows` lists the same 28 in the same order, so the doc does not lag the code.

**Library drop-ins.**

- **Master controls** comes from `Helpers.MasterControls` (`settings/Panel.lua:151`). It takes `page = "general"`; its
  `group` is the library's `O.MASTER_GROUP` and its words are the composer's. The host adds `notes` for
  `visibility`, `scale`, `alpha`, `locked` and `testMode`. The closing pair *Reset position* | *Reset all settings* is the
  composer's `MASTER_TAIL`, drawn by `AFTER_GROUP[Helpers.MASTER_GROUP]` (`settings/Panel.lua:316`). There is no Sim mode row:
  WhatGroup has no simulator (it passes no `isSimMode` or `toggleSim`; smoke row PANEL-23 records this).
- **Skin** comes from `Helpers.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice })`
  (`settings/Panel.lua:332`). It is keyed `Appearance`, the `group` of the eight skip-render skin rows, so it takes that group's place.
  The label *Skin* and every word on it belong to the library.
- **Keybindings** comes from `Helpers.KeybindingsTab({ bindings = NS.BINDINGS })` (`settings/Panel.lua:332`). It has one row,
  from `modules/FrameBinding.lua:59` (`Bindings.xml` ships one binding), and its words belong to the library.

**Host tabs and hooks (General).**

- `opts.tabs` holds the Skin (`Appearance`) and Keybindings tabs, with no `before`. No `afterSubgroup`, no `beforeGroup` and no `pairWith`.
- `afterGroup`: `Master controls` → the composer's reset pair; `Notifications` → the **Test notification** button
  (`Helpers.InlineButton`, a 160 px left-aligned host button, `settings/Panel.lua:282`).
- The Defaults button is page-wide and is the global reset: `defaultsTooltip = Helpers.ResetAllTooltip(Helpers.KEYBINDS_UNCHANGED)`
  (`settings/Panel.lua:344`), and the click parks `WHATGROUP_RESET_ALL`. `beforeClear` is not used.
- The General page registers unconditionally (`settings/Panel.lua:376`). **Profiles** (`settings/Profiles.lua:95`) returns nil
  when AceDBOptions, AceConfig or AceConfigDialog is missing. It holds no schema rows, so no row is lost when it opts out.

**Duplicates.** None. Each control is drawn once. The Keybindings tab appears only on General, and the Test notification
button (one-shot) is distinct from *Test mode* (session switch) by label and tooltip (options-ui-§21, *Test and Preview*).

**Location strings.** No ` > ` path lives in `locales/` (the row words are English literals, under the registered
`localization-§1` row). Three host strings carry one, each `General > Master controls`, correct for an addon with a General page and no General tab (options-ui-§21):

- `settings/Schema.lua:288` (*Width (px)* tooltip), `settings/Schema.lua:298` (*Height (px)* tooltip);
- `settings/Panel.lua:289` (*Test notification* tooltip).

No dependent row names its parent: the seven `notify.show*` rows do nothing while `notify.enabled` is off
(`core/WhatGroup.lua:861` returns before `NOTIFY_ROWS` is read), and none of their tooltips says so.

## 1.2 Renderer rules (read from `libs/LibKa0s/`)

- **Tab order.** `partition` (`OptionsTabbed.lua:45`) buckets the page's rows by `group` in declaration order across every row.
  `collectTabs` (`:93`) makes one tab per group, then places host tabs. A host tab keyed by an existing group takes that
  group's place (Skin ← `Appearance`). Any other host tab goes before the tab its `before` names, or last (`placeTab`, `:83`), which is where Keybindings lands.
  Because the composed rows are spliced at index 1, **Master controls** is first however the TOC orders the settings files.
  The strip is *Master controls*, *Notifications*, *Skin*, *Keybindings*.
- **Subsection headings.** `startSubgroup` (`OptionsFlow.lua:107`) draws a heading whenever `row.subgroup` differs from the
  previous row's, so a subgroup that returns after another draws its heading twice. `startGroup` resets the tracker at each group boundary.
  On a tabbed page only the active tab's bucket is rendered, under `noHeadings` (no group heading). Subsection headings are still drawn.
- **Rows with no `subgroup`.** No heading (`startSubgroup` returns early). This is how a leading master switch sits unheaded.
- **Hooks.** `endGroup` (`:165`) fires `afterGroup[group]` after the group's last row, **whether or not that row is skipRender**
  (the check runs outside the `skipRender` branch), with the pending line flushed first. `endSubgroup` (`:181`) fires
  `afterSubgroup[name]` on a subgroup's last row, keyed by group and name, before `afterGroup`.
- **Host tabs.** These are placed after the schema tabs unless `before` names one. A keyed host tab relabels its group's tab.

## 1.3 Diagnosis

General is a short page: four tabs, of which two are the library's, and two schema tabs holding 8 and 12 rows. Item
020 (`767ec8a`, "WG-LY: Merge Chat and Popup into Notifications") already settled its layout. What remains is
small, and none of it needs a row to move.

1. **Seven dependent rows do not name their parent.** When *Print to chat* is off, the seven line toggles under
   *Chat summary* (`settings/Schema.lua:194-253`) stay live, and nothing on any of them says they do nothing. The
   consumer returns before reading them (`core/WhatGroup.lua:860-865`). Only the master's tooltip says "The rows below
   choose what that summary contains." options-ui-§21 (*Dependent rows*, SHOULD) asks each dependent row to say
   `Needs <exact row label>.` itself. *Pattern: a dependent row whose parent is not named.* The parent is on the same tab, so no location tail is needed.
2. **The popup's size is split across two tabs, and nothing joins the halves.** *Master scale* (Master controls)
   scales the popup (`modules/Frame.lua:134`), and *Width (px)* / *Height (px)* (Notifications → Popup window) size it
   (`modules/Frame.lua:90-93`). The drawn size is width × scale. A player who sets 420 px and sees a wider window has no
   pointer to the multiplier. options-ui-§15 fixes where *Master scale* goes, so the split itself stays. options-ui-§21 (*Rows a Master row multiplies*, SHOULD) asks the multiplied rows to end with
   `Multiplied by Master scale on General > Master controls.` *Pattern: one surface's inputs split across tabs.*
3. **A one-row subsection whose heading adds little.** *Timing* heads one row, *Delay after joining (seconds)*.
   options-ui-§7 says a one-row subsection SHOULD merge into a neighbor unless its heading says something the label does not.
   It cannot merge, because the row delays **both** neighbors (*Chat summary* and *Popup window*; tooltip at
   `settings/Schema.lua:162`). Merging it into either one would misfile it under one of the two things it governs.
   It cannot lead the tab unheaded either: options-ui-§7 allows that only for a master switch. The standard has no
   shape for a single shared input that governs the subsections below it, so it is recorded as a standard gap, not
   changed (gap row in the run's `plan-data/gaps/WhatGroup.md`). Item 020 (WHA-L04) merged the two one-row headings it
   could merge and kept this one, for the same reason.
4. **The tab named for the flow holds the popup's size, which is a look, not a step of the flow.** Width and height
   change the popup window's look, not "what happens when I join". This is checked and **not** proposed for change:
   item 020 merged *Chat* and *Popup* into *Notifications* on purpose, because *Popup* was three rows on two lines and the
   split cut the join flow in the wrong place (`settings/Schema.lua:144-148`). Splitting it again would re-open a ruling
   for a 3-row tab. The *Popup window* subsection heading already names the surface.

Checked and clean: no page is named for a code module (*General*, *Profiles*); no name collides with a label; no
control is drawn twice; neither tab is overloaded (the longest scroll is Notifications, at 8 lines under 3 headings plus a button); no tab mixes
subjects without headings.
