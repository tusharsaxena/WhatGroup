# Settings rework 2026-12-09: lead approval

**Decision: approve-amended.** Given by the run lead's delegate on the owner's behalf, under the owner
ruling in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`. Phase 2b may run on
`02_PROPOSAL.md` as written, with the answers and the amendments below. The proposal files stay as
they are.

The proposal's core call holds: no row moves. Item 020 (`767ec8a`) already settled the General page,
and every trade-off in proposal section 4 was checked against the code (`settings/Schema.lua:140-302`)
and against options-ui-§7, §13, §15, §21 and §22. The amendments add one dimming change the standard
names as the form, and one MUST fix the audit missed.

## Open decisions

| Q | Answer | Why |
|---|---|---|
| D1 | **Yes.** Add `Multiplied by Master scale on General > Master controls.` as the last sentence of the *Width (px)* and *Height (px)* tooltips, and re-sign PANEL-21. | options-ui-§21 (*Rows a Master row multiplies*) gives the exact wording, and `modules/Frame.lua:90-93,134` shows the drawn size is width times scale. The location form is right: WhatGroup has a General page and no General tab. One hover in the client is a small price for the only pointer that joins the two halves of the popup's size. |
| D2 | **Yes, in this rework.** The seven `notify.show*` rows also get a `disabledIf` predicate that is true while `notify.enabled` is off, and they keep the `Needs Print to chat.` tail. | options-ui-§22 says `disabledIf` "stays the form for a row that only matters while a boolean is on". These seven rows are that case: `core/WhatGroup.lua:861` returns before `NOTIFY_ROWS` is read. options-ui-§21 says the tail and `disabledIf` are separate things. It does not say to pick one, and §22 uses both together. The library already supports it: OptionsFlow minor 16 takes a predicate, and `OptionsWidgets.lua` re-applies it on every refresh. So the cost is seven fields and one test. That is no reason to put it off to a later change that nobody has planned. It is a change to how the panel looks. No path, default or stored value moves, so it stays inside Phase 2b's fence. The proposal calls it a "behavior change", but the addon does nothing differently. Only the panel changes. |
| D3 | **No.** Keep *Width (px)* and *Height (px)*. | The *Popup window* heading sits directly above them. Each tooltip opens "Width/Height of the group info popup". The new D1 tail does the job the §21 "name their object" SHOULD exists for, which is to keep the row from being confused with *Master scale*. A rename would also reach `README.md:34,61`, `tests/test_panel.lua:873-874` and four smoke rows, PANEL-2, PANEL-21, `docs/smoke-tests.md:229` and STATE-6, all for words the heading already says. The audit's check (l) should read the heading and the label together. If a later audit flags the label anyway, that finding goes to the standard. |
| C3 | **Keep *Timing*** as a one-row subsection. Record it as a standard gap, not a register row. | Merging misfiles the delay under one of its two consumers (`settings/Schema.lua:162`). The gap is already in `plan-data/gaps/WhatGroup.md`. A SHOULD that has no compliant shape is a gap in the standard, not a ratified deviation, so it gets no `## Documented deviations` row. |
| C4 | **Keep** *Width* and *Height* on Notifications. | A 3-row *Popup* tab is the split item 020 undid. The *Popup window* heading names the surface. |
| S1 | **Fix it in Phase 2b, as its own commit** (amendment 2). Also recorded in the run's side findings. | This breaks options-ui-§8's **MUST NOT** declare a host copy of a library landing constant, as well as options-ui-§5's SHOULD to omit `logoSize`. The fix deletes two lines in the settings file this rework already touches. It is a settings-panel change, so it is in scope. Leaving a MUST open for "the next audit" means it waits a whole cycle when it could be fixed now. The 2026-12-08 audit graded options-ui-§5 clean and missed this. That gap in the audit is the part worth keeping. |
| S2 | **No action.** The new tails stay English literals. | The registered `localization-§1` row already covers this. Adding locale keys for nine tails alone would leave the panel's words half on `NS.L` and half off. |

## Amendments (binding on Phase 2b)

1. **Dim the seven line toggles (D2).** Give each of `notify.showInstance`, `notify.showType`,
   `notify.showLeader`, `notify.showRole`, `notify.showPlaystyle`, `notify.showTeleport` and
   `notify.showClickLink` (`settings/Schema.lua:194-253`) a `disabledIf` predicate that returns true while
   `notify.enabled` is false. Read it through the same settings getter the schema uses, not a captured
   value. Use a predicate, not a bare path: a path would dim the rows while the master is **on**. Keep the
   `Needs Print to chat.` tail on every row. Add a test case with a `-- red under:` comment. It must
   check that all seven rows carry the predicate, that the predicate is true with `notify.enabled` off and
   false with it on, and that *Print to chat* itself and the three *Popup window* rows carry no
   `disabledIf`. Add one step to the Notifications smoke row: untick *Print to chat*, check the seven
   toggles gray out and their tooltips still show, tick it, check they come back. That step owes a
   sign-off. Update `docs/settings-panel.md` so it says the rows are dimmed.
2. **Fix S1.** Delete `MAIN_LOGO_SIZE` (`settings/Panel.lua:103`) and the `logoSize = MAIN_LOGO_SIZE` line
   (`settings/Panel.lua:120`). Change `tests/test_panel.lua:810` so it checks `seen.logoSize` is `nil`,
   and give that case a `-- red under:` comment ("a host passes its own logoSize"). Put this in a separate
   commit from the wording change.
3. **The nine tooltip tails go in as written** in proposal section 2 (*The word changes, exactly*), and
   each tooltip still ends on its tail. The new case that pins them pins the tails exactly, not with
   `find` on a fragment.
4. **Regenerate the case inventory and badge** (testing-§5), because amendments 1 to 3 add cases.

## The four questions

- **Easier to find?** Yes. The line toggles say that they depend on *Print to chat*, and the panel shows
  it as well. The popup's size points at the multiplier on another tab.
- **Every schema path kept?** Yes. Only tooltips and `disabledIf` change. Nothing migrates.
- **Standard or muscle memory broken for no gain?** No. No row moves, and no label changes.
- **Churn for its own sake?** No. Every change closes a cited gap: options-ui-§21 twice, §22 once and
  §8 once.
