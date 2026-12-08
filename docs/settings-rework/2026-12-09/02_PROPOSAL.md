# Settings rework 2026-12-09: proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. The proposal is checked against the Ka0s WoW Addon Standard **v2.128.0** and
LibKa0s **v1.129.0**. The evidence is in `01_INVENTORY.md`. **Not approved yet:** Phase 2b does not run until the owner
approves this proposal, and no addon code was edited to write it.

**Bottom line: no row moves.** The General page's layout (item 020, `767ec8a`) already does what a reorganization would aim
for. The proposal changes **words only**: nine tooltips get a sentence each. No `page`, `group`, `subgroup`, `solo` or declaration order changes,
no schema path moves, and no stored value or profile is touched.

## 1. What is confusing now

| # | Row(s) | Tab | What it actually changes | The confusion |
|---|---|---|---|---|
| C1 | the seven *Chat summary* line toggles (`notify.showInstance` … `notify.showClickLink`, `settings/Schema.lua:194-253`) | Notifications → Chat summary | chat output, and only while *Print to chat* is on (`core/WhatGroup.lua:860-865`) | With *Print to chat* off they stay live and do nothing, and none of their tooltips says why |
| C2 | *Width (px)*, *Height (px)* (`settings/Schema.lua:284-302`) | Notifications → Popup window | the popup's size, which *Master scale* on Master controls then multiplies (`modules/Frame.lua:90-93,134`) | The window comes out a different size from the number set, and nothing points at the multiplier |
| C3 | *Delay after joining (seconds)* under its own *Timing* heading | Notifications → Timing | when the join flow fires, for both the chat summary and the popup | A one-row subsection (options-ui-§7's merge SHOULD), but merging it would misfile it. **Kept**, and filed as a standard gap |
| C4 | *Width (px)*, *Height (px)* on a tab named for the join flow | Notifications | a look, not a step of the flow | **Kept** under item 020's ruling: the *Popup window* heading names the surface, and a 3-row *Popup* tab is what item 020 undid |

## 2. The proposed layout

General keeps its strip and every row's place. **Bold** marks a change, and every change is a tooltip sentence.

```
[ Master controls ] [ Notifications ] [ Skin ] [ Keybindings ]    unchanged (options-ui-§15, skinning-§3, options-ui-§20)

--- Master controls ---                      unchanged; composed (options-ui-§15)
[Enable WhatGroup]    | [General visibility]
[Master scale]        | [Master opacity]
[Lock frame]          | [Debug console]
[Minimap button]      | [Test mode]
  <Reset position | Reset all settings>

--- Notifications ---                        unchanged order, headings and pairing
-- Timing --                                 stays (C3; options-ui-§7 gap)
[Delay after joining (seconds)]
-- Chat summary --
[Print to chat]                              stays the master of its block, solo
[Instance]            | [Type]               ** each tooltip gains: "Needs Print to chat." **
[Leader]              | [Role]               ** same **
[Playstyle]           | [Teleport spell]     ** same **
[Details link]                               ** same **
-- Popup window --
[Open on join]
[Width (px)]          | [Height (px)]        ** each tooltip gains: "Multiplied by Master scale on General > Master controls." **
  <Test notification>

--- Skin ---                                 unchanged; the library's (skinning-§3)
--- Keybindings ---                          unchanged; the library's (options-ui-§20)
```

**Profiles** and the landing page are not touched.

### The word changes, exactly

| Path | Today's tooltip ends | Proposed ending | Rule |
|---|---|---|---|
| `notify.showInstance` | `… in the chat summary.` | `… in the chat summary. Needs Print to chat.` | options-ui-§21, *Dependent rows* |
| `notify.showType` | `… in the chat summary.` | `… in the chat summary. Needs Print to chat.` | same |
| `notify.showLeader` | `… in the chat summary.` | `… in the chat summary. Needs Print to chat.` | same |
| `notify.showRole` | `… in the chat summary.` | `… in the chat summary. Needs Print to chat.` | same |
| `notify.showPlaystyle` | `… in the chat summary.` | `… in the chat summary. Needs Print to chat.` | same |
| `notify.showTeleport` | `… Skipped silently when the dungeon has no known teleport.` | `… Skipped silently when the dungeon has no known teleport. Needs Print to chat.` | same |
| `notify.showClickLink` | `… Disable if you only want the summary lines.` | `… Disable if you only want the summary lines. Needs Print to chat.` | same |
| `frame.width` | `… Tick Test mode on General > Master controls to see the popup while you size it.` | `… while you size it. Multiplied by Master scale on General > Master controls.` | options-ui-§21, *Rows a Master row multiplies* |
| `frame.height` | as `frame.width` | as `frame.width` | same |

The parent of every dependent row is on the same tab, so no ` (<Page> > <Tab>)` tail is added. No `disabledIf` is added:
options-ui-§21 calls this a wording change and says outright that adding `disabledIf` is not one (open decision D2).
The labels stay as they are. *Width (px)* sits under a *Popup window* heading that already names the object, and *Popup width (px)*
under that heading would repeat it (open decision D3).

## 3. Why it stays inside the standard

| Check | Section | Result |
|---|---|---|
| Landing page | options-ui-§5 | Not reorganized. Side finding S1 is about its `logoSize`, not its layout. |
| General page, first tab *Master controls*, canonical set | options-ui-§15, anti-pattern #68 | Unchanged. Composed; no Sim mode row, because there is no simulator. |
| Keybindings tab: last, single intro line | options-ui-§20, anti-pattern #98 | Unchanged. Library host tab, last, no `spec.intro`. |
| Profiles page | options-ui-§3 | Unchanged. No Defaults button; vetoed from the global reset. |
| Tab strip: one tab per section, at most eight labels, at least two lines a tab, page-wide Defaults, unpersisted tab | options-ui-§13, anti-pattern #69 | 4 labels. Each schema tab has 2 lines or more. Every row has a `group`. Defaults is page-wide and its reset set does not change, so its tooltip is not rewritten. |
| Subsection headings: unheaded master, one-row merge | options-ui-§7, anti-pattern #71 | Master controls has no subgroups. *Print to chat* leads its block. *Timing* is a one-row subsection kept against the SHOULD (C3) and filed upstream; it is not a register row, because a SHOULD the standard gives no compliant shape for is a gap, not a ratified deviation. |
| Sub-page count | options-ui-§4 | 2 sub-pages, Profiles counted. The threshold is 5. |
| Labels: case, units, location strings, dependent rows, Master multipliers | options-ui-§21 | The change **closes** two SHOULD gaps (C1, C2). Location strings keep the `General > Master controls` form. |
| Hidden sections | options-ui-§22 | Not applicable: no selector-driven groups. |
| Color swatches | options-ui-§17 | Not applicable: no host color rows. |
| Reorder lists | options-ui-§18, anti-pattern #75 | Not applicable. |
| Skin tab | skinning-§3 | Unchanged. *Skin* comes immediately before *Keybindings*. |
| Test mode switch | preview-mode, options-ui-§15 | Unchanged (composed row). |
| Default keys | launcher-§6 | Unchanged (one binding). |
| Defaults | savedvariables-§2 | No default changes, and no path moves, so no migration. |
| Case inventory and badge | testing-§5 | Regenerated in Phase 2b only if the case count moves (one case is added, below). |
| Doc homes | documentation-§3 | `docs/settings-panel.md` holds the row tooltips' summary and the tree. It changes in Phase 2b. |

No change in this proposal deviates from the standard, so no new register row is needed.

## 4. Trade-offs

- **Re-split Notifications into *Notifications* and *Popup window* tabs: declined.** It would give the popup's look a tab of
  its own, but that tab would have 3 rows on 2 lines, and it re-opens item 020, which merged exactly that split because the delay and the
  Test notification button serve both halves. The *Popup window* subsection already names the surface.
- **Move *Width* / *Height* next to *Master scale*: not possible.** options-ui-§15's set is canonical, and an addon's own row
  enters Master controls only through `extra`, which must be an addon-wide player switch, not a frame size. The tooltip tail
  is the cross-reference the standard offers instead.
- **Merge *Timing* away: declined.** Any merge misfiles the delay under one of its two consumers. Leaving it as is costs one
  heading; the standard gap is filed upstream so the next standard can name the shape (a shared-input lead row).
- **Page count.** No new page; the threshold is not in play.
- **What Defaults resets.** Unchanged. General's Defaults is the global reset and no row changes page.
- **Cross-addon consistency.** No library drop-in changes name. The Skin and Keybindings labels are the library's.
- **Library-owned words.** None are touched. The composed Master controls words stay the composer's (options-ui-§15).
- **Tabs against subsections.** Unchanged: two schema tabs, three subsections on one of them.
- **Test churn.** Small. `tests/test_panel.lua:878-897` checks the line toggles' tooltips with `find` (contains `in the chat summary`), not with
  an exact match, so it stays green. Phase 2b adds one case that pins the nine new tails, with a `-- red under:` comment. No case pins the strip
  order differently, and no widget moves off a first tab.
- **Smoke records.** PANEL-21 (signed off 2026-10-24) states that *Width (px)* and *Height (px)* **end** with
  `Tick Test mode on General > Master controls to see the popup while you size it.` The C2 tail changes that ending, so
  PANEL-21's wording step is rewritten and owes a new sign-off. PANEL-2 (the layout row) is unaffected, because the layout does not move.
  No other signed-off row quotes these tooltips.

## 5. Side findings (reported, not changed)

- **S1. `settings/Panel.lua:103,120`: the landing page restates the library's logo size.** `MAIN_LOGO_SIZE = 300` is
  passed as `logoSize`. options-ui-§5 says a host SHOULD omit `logoSize` and leave it to `lib.LAYOUT.LANDING_LOGO`.
  options-ui-§8 (landing constants) says a host MUST NOT declare its own copy of a library landing constant. The value
  matches today, so nothing renders wrong. It is still a host copy that goes stale if the library constant moves. The fix is to delete the
  constant and the `logoSize` line. The 2026-12-08 audit graded options-ui-§5 clean and did not flag this. It is a code change outside the
  scope of a settings rework, so it is left for the owner or the next audit.
- **S2. Row words are English literals, not routed through `NS.L`.** Already covered by the registered `localization-§1`
  row. It is noted because Phase 2b's new tails follow the same convention, so no locale key is added and no unused-key case is affected.

## 6. Open decisions

Each comes with a recommendation; everything else above is Claude's call.

- **D1. Add the Master scale tail to *Width* / *Height* (C2), at the cost of a PANEL-21 re-sign-off?**
  *Recommendation: yes.* It is the only pointer between the two halves of the popup's size, and the re-sign-off is one hover in the client.
- **D2. Also dim the seven line toggles while *Print to chat* is off (`disabledIf`)?**
  *Recommendation: no, not in this rework.* options-ui-§22 allows it, but it is a behavior change rather than a layout or wording change,
  and the C1 tail already says it in words. If wanted, take it as a separate change with its own test.
- **D3. Rename *Width (px)* / *Height (px)* to *Popup width (px)* / *Popup height (px)* (options-ui-§21's "name their object")?**
  *Recommendation: no.* The *Popup window* heading names the object directly above them; the longer labels would repeat it, and
  PANEL-21 and `docs/settings-panel.md` quote the current labels.

**Stop.** Phase 2b (execute) waits for the owner's approval of this proposal and answers to D1 to D3.
