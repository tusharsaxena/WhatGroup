# 03 - Proposal (2026-12-30)

One new checkbox, clearer words on one tab, and a list of what stays fixed. No row changes tab or section, and no stored
path moves.

## The target panel

`+` new, `~` reworded.

| General > tab | Section | Rows, in order |
|---|---|---|
| Master controls | | unchanged; the library's |
| Notifications | (no heading) | ~ Notification delay (seconds) |
| Notifications | Chat summary | ~ Print to chat; + Group, ~ Instance; ~ Type, ~ Leader; ~ Role, ~ Playstyle; ~ Teleport spell, ~ Details link |
| Notifications | Popup window | ~ Open on join; ~ Width (px), ~ Height (px); the Test notification button |
| Window, Skin, Keybindings | | unchanged; the library's |

The landing page and *Profiles* are unchanged. *Chat summary* goes from 8 rows to 9 of 12.

### Mockup: General > Notifications

```
[ ~ Notification delay (seconds)   0.0s ]

Chat summary
[ ~ x Print to chat                     ]
[ + x Group            ] [ ~ x Instance     ]
[ ~ x Type             ] [ ~ x Leader       ]
[ ~ x Role             ] [ ~ x Playstyle    ]
[ ~ x Teleport spell   ] [ ~ x Details link ]

Popup window
[ ~ x Open on join                      ]
[ ~ Width (px)   420 px ] [ ~ Height (px)   280 px ]
[ Test notification ]
```

## Decisions

### D-1 A checkbox for the Group line

`SETTINGS:gap:core/WhatGroup.lua:group-line`. Settles SC-1. **Recommended: build.**

| Field | |
|---|---|
| Element | the *Group* line of the chat summary, `core/WhatGroup.lua:888` |
| Kind | row |
| Control | checkbox |
| Label and tooltip | *Group*: "Include the Group line, the listing's title, in the chat summary. Default: on. Needs Print to chat." |
| Default | on, today's behavior |
| Range and units | none |
| Scope | profile |
| Placement | General > Notifications > Chat summary, first after *Print to chat*, as it prints first |
| Hot path | no; read once per join |
| Apply | live |
| Stored key | new and additive: `notify.showGroup` |
| Test | the default prints the summary exactly as today; off drops that line only; it grays with the other seven |
| Smoke | untick *Group*, run *Test notification*: the headline is followed by *Instance* |
| Clients | Retail |
| Follow-ups | none for sample data: all three samples have a title |

Consequences: the seven checkboxes after it shift one cell, so the pairs change and *Details link* no longer stands alone.
The tab draws one more widget, so its offline ceiling goes from 37 to 38 in `tests/perf.lua`. If this is not built, the line
joins the fixed list with the reason that it names the group the other lines describe.

### D-2 Write down what stays fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Settles SC-2. **Recommended: fixed**, all fourteen rows of the draft
below, as a new `## Fixed by design` section at the end of `docs/settings-panel.md`. Documents only. Any row can be taken
out and built as a setting instead.

### D-3 Words on General > Notifications

`SETTINGS:words:General/Notifications`. Settles SR-1 to SR-3. **Recommended: fix.** One label changes, and each of the
twelve tooltips says its default.

| Row | New words |
|---|---|
| Delay after joining (seconds) | *Notification delay (seconds)*: "How long to wait after you join before printing the chat summary and showing the popup. Applies to both the chat summary and the popup, and lets the zone-in settle. Default: 0 seconds." |
| Print to chat | today's text, then "Default: on." |
| Instance, Type, Leader, Role, Playstyle, Teleport spell, Details link | today's text, with "Default: on." before "Needs Print to chat." |
| Open on join | "Open the group info popup automatically when joining. With this off, you can still open it with /wg show, or with the link in the chat summary when that is printed. Default: on." |
| Width (px) | today's text, with "Default: 420 px." before the Master scale sentence |
| Height (px) | today's text, with "Default: 280 px." before the Master scale sentence |

Consequences: the README names the old label three times and the smoke sheet in several steps; both follow in the same
change. `/wg` keeps `notify.delay`.

### D-4 Report two gaps in the shared Window tab

`SETTINGS:words:LibKa0s/Window tab`. Settles SR-4 and SR-5. Library findings, so nothing changes here. **Recommended:**
report both on LibKa0s, for a later re-vendor. Proposed words: "Needs Fade windows and displays." on both sliders, and a field
that lets an addon say its popup closes at once, for example "The group info popup always closes at once."

## Standards check

| Rule | Result |
|---|---|
| Landing page and *Profiles* page (options-ui-§5, §3) | untouched |
| *Master controls* first with its canonical set (§15, #68) | holds |
| *Window*, *Skin*, then *Keybindings* last with one intro line (§24, §20, #98) | holds |
| Tab strip: five tabs, page-wide Defaults, tab not stored (§13, #69) | holds |
| Headings: the delay leads unheaded and names both sections (§7, #71) | holds |
| Load-on-demand options (§4) | not needed; two pages |
| Dependent rows (§21, §22) | the new row takes the same tail and the same graying |
| Swatches and reorder lists (§17, §18, #75) | none |
| Reset (§12) | *Reset all settings* covers the new row; no tooltip changes |
| New stored key is additive (savedvariables-§1) | no migration step |
| Density (§34) | highest section after the change: 9 of 12 |
| Perf ceilings (§29) | D-1 needs one more widget on the *Notifications* tab, as stated there |

No other change touches a limit or departs from the standard.

## Trade-offs

- **The Group line against the fixed list.** Someone who wants a short summary can drop every line but this one today. One
  checkbox costs little and evens out the grid.
- **The popup's rows stay all on.** Seven more checkboxes would repeat the chat list for a window that takes one glance, and a
  missing row could not be told from a failed capture. `docs/scope.md` already settles this.
- **Renaming the delay.** Players learn one new label. In return it reads like the delay in every other Ka0s addon.
- **Test churn.** `tests/test_panel.lua` finds the slider by its old label in fourteen places. WG-95 (audit) proposes splitting
  that file; do the split first if both are approved.

## Fixed by design, draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Which rows the popup shows | `modules/Frame.lua` (PopulateFields) | all seven | The popup is the full record of what was captured. With rows hidden, a missing one could not be told from a failed capture (`docs/scope.md`) | a player asks for a shorter popup, or the popup gains a row | pending |
| Spacing inside the popup, the teleport button's size and the *Close* button's | `modules/FrameLayout.lua` | 72 px labels, 18 px between rows, 24 px button, 90 by 24 px *Close* | Geometry inside the window. *Master scale* resizes all of it together | a translation needs a wider label column, or the popup gains a second column | pending |
| How the teleport shows it is not ready: the grayed button, and the countdown text once a second | `modules/Frame.lua` (ConfigureTeleportButton, applyTeleportNote) | gray at 50% opacity, 1 second | It says whether a click will cast. A setting could make a dead button look live, and the text shows no finer unit than a second | the game draws its own state on spell buttons, or the text shows tenths | pending |
| Popup layer | `core/Constants.lua` (`LAYERS`) | Dialog | The popup has to show over the settings page while it is being sized (`docs/ARCHITECTURE.md`, the frame-layering rows) | the popup is no longer previewed from Settings, or a player reports it covering a window they need | pending |
| Popup closes at once, with no fade | `modules/Frame.lua` (the fader's `secure`) | no fade out | Client limit: it holds the secure teleport button, which would stay clickable while fading | the teleport button leaves the popup, or the client lifts the limit | pending |
| Chat headline | `core/WhatGroup.lua` (ShowNotification) | *You have joined a group!* | It says what the lines under it are. *Print to chat* turns off the whole summary | the summary becomes a single line | pending |
| Chat summary colors | `core/WhatGroup.lua` (`GOLD`, the link) | gold labels, green link | Chat is not a skinned surface, and the green marks the one part that can be clicked | chat lines become a skinned surface | pending |
| How long the popup stays up | `modules/Frame.lua` (dismissPopup) | until you close it | It carries the teleport, and a timer that ran out in combat could not really hide it: the game refuses that | a player asks for the popup to close by itself | pending |
| Which joins are reported | `core/WhatGroup.lua` (_TryFireJoinNotify) | every group joined through the Premade Group Finder | Only a listing has details to show, and each one was chosen by the player | a player asks to leave out a kind of group | pending |
| How long the details are kept | `core/WhatGroup.lua` (WipeCapture) | until you leave the group or reload | They describe the group you are in; kept longer they would describe the wrong one (`docs/scope.md`) | the addon gains a history of groups | pending |
| Chat window the summary prints to | `core/CoreSetup.lua` (the shared printer) | the default chat window | Every Ka0s addon prints through one shared printer, so its lines are in one place | the shared printer can target another window | pending |
| A popup asked for in combat | `modules/Frame.lua` (ShowFrame) | opens when combat ends | Client limit: a window with a secure button cannot be shown in combat | the client lifts the limit | pending |
| Skin picker at login | `core/SkinSetup.lua` (ScheduleSkinPicker) | 2 seconds in | It appears at most once per profile, so by the time a player could set the delay it has gone | the picker is shown again on later logins | pending |
| Which sample test mode shows | `modules/Frame.lua` (HoldTestSample) | the full sample; `/wg test sparse` and `/wg test long` for the others | The other two are for checking the layout and mean nothing to a player's setup | a player asks to place the popup with another sample | pending |
