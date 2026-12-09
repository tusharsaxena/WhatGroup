# 04 Execution plan

Each adopted candidate: characterization test first, then the change, then `ka0s-bounded luacheck .` 0/0 and `ka0s-bounded lua tests/run.lua` green (Retail-only, so no Forever run), the 1500-line cap, `docs/test-cases.md` and the README badge when the count moves, line endings per `git check-attr eol` (CRLF), then its own commit with an `LG:` subject.

## B1: `O.RefuseInCombat` on the reset popup

- Files: `settings/Panel.lua` (Master controls `onResetAll`, the page's `defaultsOnClick`), `settings/Schema.lua` (`WHATGROUP_RESET_ALL`'s `OnAccept`), `docs/settings-panel.md`, `docs/smoke-tests.md` (a new row, Result left blank).
- Shape: both presses call one opener, `Settings.ConfirmResetAll()` beside the popup in `settings/Schema.lua`, which asks `Settings.Helpers.RefuseInCombat("reset", "all settings")` and returns before `EnsureResetPopup` / `StaticPopup_Show`; `OnAccept` asks the same first and returns having written nothing. One subject text, so the library writes one `Cfg` line per combat for the act whichever side refused it. The `/wg resetall` verb opens the same popup and so meets the accept gate; its press keeps the slash surface's own rule (options-ui-§2: a slash verb is not the options surface).
- Characterization, written before the change (`tests/test_panel.lua`), red first (no `Settings.ConfirmResetAll`), and each gate mutation-checked (removing either check turns exactly its case red): with the combat lock up, (a) each press shows no popup, (b) `OnAccept` leaves a changed profile value changed and prints no acknowledgment, (c) the library's gray notice prints once across two refused presses; with the lock down, the press shows the popup and `OnAccept` resets as before; and a source read pins both panel presses to the one opener, with no bare `StaticPopup_Show` beside it. Docs: `docs/ARCHITECTURE.md` and `docs/slash-dispatch.md` name the refusal too; COMBAT-1's in-combat **Yes** is amended, its pass mark off.
- The proving assertion: the profile value after `OnAccept` in combat (a missing accept gate resets it) and the popup-shown record (a missing press gate shows it).

## B3: `notify.delay` leads the tab unheaded

- Files: `settings/Schema.lua` (`subgroup = "Timing"` dropped from the row, the comment saying why), `docs/settings-panel.md` (the tab table, the row table, the drawn sketch), `docs/common-tasks.md` (the worked example and its sentence), `docs/smoke-tests.md` (the *Notifications* description; Result untouched).
- Characterization: a case asserting the row's path, label, tooltip naming both consumers, and that it is the first rendered row of *Notifications* with no `subgroup`, while every other rendered row of the tab carries one (so OptionsFlow 4 has nothing to report). Path unchanged, so no migration and `/wg get notify.delay` is untouched.

## B2: retire the host's `defaults.testMode`

- Files: `settings/Panel.lua` (`defaults.testMode` and its comment), `tests/test_testmode.lua`.
- Characterization first: *the reset sweep's default write while it is off leaves it off, silently*, driven through the runtime's `ApplyDefault` on the composed row (the one call the sweep makes per row). As first written it called the whole `RestoreAllDefaults` and went red for a reason outside this candidate: the profile reset re-offers the first-run skin picker, whose preview starts test mode, which the sweep then ends (side finding RV130-SF-1). The case was narrowed to the sweep's write, which is what G-11 asks about. The existing *declared default = false* (`tests/test_testmode.lua:200`) and *Reset all settings ends it* (`:476`) cases now prove the composer's default rather than the host's.

## B4: `docs/settings-rework/` named as a frozen store

- Files: `docs/ARCHITECTURE.md` (`## Documentation map` out-of-scope sentence), `tests/test_doc_structure.lua` (the frozen-tree match list and its comment).
- Proof: the doc gates stay green with the store excluded from the anchor walk; `grep` of the map names it.

## B5: the runner's hand-threaded secret keys

- Files: `tests/run.lua` (`:117-121`).
- Proof: every suite that calls `T.installSecretValue`, `T.isSecret` or `T.secret` (`tests/test_compat.lua`, `tests/test_frame.lua`, `tests/test_notify.lua`) stays green with the keys coming from `Kit.expose`; the count does not move.
