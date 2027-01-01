# 02 - Findings (2026-12-30)

Against Ka0s WoW Addon Standard v2.153.1. Nothing was changed. `D-n` is the decision in `03_PROPOSAL.md`.

## Coverage now

| | Covered | Slash only | Not covered | Cannot apply |
|---|---|---|---|---|
| Elements (25) | 15 | 0 | 9 | 1 |
| Knobs (9) | 2 | 1 | 6 | 0 |

Retail only, so there is one column of clients. Most of the uncovered ones are fixed for a good reason that is not
written in the place the standard asks for, because `docs/settings-panel.md` has no `## Fixed by design` section. No issue
and no comment asks for a setting, so there is no P1.

## Missing (SC)

| ID | Priority | What is missing | Evidence | Rule | Decision |
|---|---|---|---|---|---|
| SC-1 | P2 | The chat summary prints up to seven detail lines and the link. Every one has a checkbox except the first, *Group*, the listing's title. | `core/WhatGroup.lua:888`, `settings/Schema.lua` (the seven `notify.show*` rows) | options-ui-§25 | D-1 |
| SC-2 | P3 | Fifteen other elements and knobs have neither a setting nor a recorded reason: E7 to E11, E13, E19, E20 and K3 to K9 in `01_INVENTORY.md`. E9 and E10 share a row, so the draft has fourteen. | `docs/settings-panel.md` (no section) | options-ui-§27 | D-2 |

## Misplaced (SL)

None. The tabs are in their fixed order and each row sits under a heading that describes it. The delay leads
*Notifications* unheaded because it holds back both sections below it (options-ui-§7). *Width* and *Height* stay on
that tab, as ruled on 2026-12-09.

## Badly worded (SR)

### General > Notifications (D-3)

| ID | Rows | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-1 | *Delay after joining (seconds)* (`notify.delay`) | the glossary's form is *<Thing> delay (seconds)* with "How long to wait before ..." | options-ui-§33 | wording |
| SR-2 | all twelve rows, `notify.*` and `frame.*` | no *Default: <value>.* sentence. The library adds it only to the rows it composes | options-ui-§32 | wording |
| SR-3 | *Open on join* (`frame.autoShow`) | says "the chat summary still prints" with this off. It does not while *Print to chat* is off, and the chat link it offers is gone when *Details link* is off | options-ui-§32 | wording |

Checked and in order: every numeric row has its unit, range and step; the seven line rows gray while *Print to chat* is
off and end with "Needs Print to chat."; both sizes end with the Master scale tail; no label is over 40 characters; every
location string resolves; the schema and `defaults/Profile.lua` agree.

## Upstream items

| ID | What | Rule | Decision |
|---|---|---|---|
| SR-4 | The *Window* tab's two duration sliders gray while *Fade windows and displays* is off, but their tooltips do not end with "Needs Fade windows and displays." (`libs/LibKa0s/OptionsWindowTab.lua:192`). | options-ui-§21, §32 | D-4 |
| SR-5 | The same tab says the fade covers windows closing. This addon's popup holds a secure button and always closes at once, and a host may not reword the row (`libs/LibKa0s/OptionsWindowTab.lua:51`, `:56`). | options-ui-§24, §32 | D-4 |

Three more library findings show here and are already asked elsewhere in this pre-release run, so they are not asked again:
the *Minimap button* tooltip does not say it is account-wide (Panel Master), the *Skin* tab does not state its defaults
(KickCD and Absorb Tracker), and the *Skin* tab offers *Texture* to an addon that draws no bar (Pretty Chat).

## Side findings

- `docs/settings-panel.md:565` calls *Skin* the third tab. It has been the fourth since the *Window* tab arrived. The docs
  step owns it.

## Taste notes

- The line checkboxes read *Instance*, *Type* and so on, without *Show*. The heading above them is *Chat summary*, and the
  shorter form was chosen on purpose (`settings/Schema.lua`). Left alone.
- *Width (px)* and *Height (px)* do not name the popup. Kept by the owner's ruling D3 of 2026-12-09.

## For another part

None: all three parts ran.

## Carried forward

Nothing. `docs/settings-rework/2026-12-09/` is closed and every item in it is done.
