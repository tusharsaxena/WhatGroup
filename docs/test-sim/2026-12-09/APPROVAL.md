# Test and sim mode re-look 2026-12-09: lead approval

**Decision: approve, with the open decisions answered below.** Given by the run lead on the owner's
behalf, under the owner ruling in `Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`.
Phase 2b may run on `03_FIX_LIST.md` as written. Files 01 to 03 are frozen from here on.

## Open decisions

| Q | Answer | Why |
|---|---|---|
| 1 | **Take TS-2 now, spelled `sparse`, with the notify form `/wg test notify sparse`.** | The sparse sample is the only way a player sees the rows a live capture can leave empty (Role, Playstyle, Instance, the Teleport button) before meeting them. One more word on an existing verb is cheaper than a second checkbox, and the notify form shows the chat half's dropped rows through the same sample. |
| 2 | **Defer TS-3** until SF-1 is ruled on; the word stays reserved as `long`. | Today a long sample would only show the value run past the popup's edge (`modules/FrameLayout.lua:166-169`). A sample tuned to exhibit a render bug is not worth a state word. SF-1 goes to the run's side findings so it is tracked. |
| 3 | **Take TS-4 and TS-5 now.** | TS-4 is the only currency check this run can make (a smoke row reading the ids in game). TS-5 is one case that goes red if the printer's secret branch goes, which the plain-table case cannot do. |
| 4 | **The strip marks test mode only.** | preview-mode, *Where the strip sits*, binds the explicit test mode; the one-shot preview's sample title already names the test and it ends with the popup. |

## Claude's calls, confirmed

- The strip is built in `modules/FrameLayout.lua`, not `modules/Frame.lua` (the 1450-line re-check in
  the `layout-§1` register row).
- A load with no Widgets library marks test mode with the title word (preview-mode, *One marker per
  mode on screen*, names that state).
- No simulator: the trade-off in `03_FIX_LIST.md` stands.
- SF-3: the decline reason in `docs/adoption-declines.md` takes one clause in the TS-1 change.
- No smoke Result is filled.
