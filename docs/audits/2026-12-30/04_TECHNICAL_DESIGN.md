# 04 - Technical design (2026-12-30)

How to close each gap in `02_DEVIATIONS.md`. Nothing here changes what a player sees or stores, and no re-vendor is needed.

## 1. WG-93 and WG-94: choose the refusal by hold

**Files:** `settings/Slash.lua`, `tests/test_disabled.lua`, `docs/adoption-declines.md`, `docs/slash-dispatch.md`.

Before (`settings/Slash.lua:273`):
```lua
isEnabled = function() return not NS.IsStoodDown() end,
```
After:
```lua
isEnabled  = function() return not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) end,
isPerfHeld = function() return NS.Lifecycle:IsHeld(NS.HOLD_PERF) end,
```
- `isPerfHeld` has been in the vendored library since Slash minor 24. The dispatcher already lets the disabled line win when both are held.
- Keep the fail-open behavior `NS.IsStoodDown` has when `NS.Lifecycle` is nil, and correct the comment above the field,
  which says the perf and disabled holds give one answer.
- The perf line comes from the library's `PERF_HELD` string. The key binding keeps `NS.StandDownRefusal`; both then
  answer the same words.

**Tests.** In step 7, add `skin` to the disabled loop. Then enable, take the `perf` hold alone, dispatch each feature verb and assert
exactly one line, `NS.PREFIX .. " " .. lib.PERF_HELD_LINE`, with no match on the refusal line. Pin the string with
`Kit.assertLibraryConstant`. Carry `-- red under: isEnabled keyed on IsStoodDown`. Write the case first and see it fail.

**Docs.** `docs/adoption-declines.md:28` changes from *Declined* to *Adopted*, with the date.

**Risk:** very small. The disabled path is unchanged.

**The alternative** is a `## Documented deviations` row for `slash-commands-§7`, with "Perf is adopted" as its trigger.
It costs as much as the fix and leaves the wrong line in place.

## 2. WG-95: split the two test files

| File | Move | Result |
|---|---|---|
| `tests/test_libka0s.lua` (1144) | the 21 `degraded:` cases, lines 570 to about 980, into `tests/test_libka0s_degraded.lua` | about 740 and 420 lines |
| `tests/test_panel.lua` (1140) | the later cases by page: the tab, row and wording cases into `tests/test_panel_rows.lua` | two files under 1000 lines |

Both are pure moves. Copy the helpers each half uses, or lift them into a fixture as `tests/frame_fixture.lua` does. Declare
each new suite in `tests/run.lua`, regenerate `docs/test-cases.md`, and check the total is unchanged at 1226. The next release
run then drops both rows.

**The alternative** is to extend the existing band row in the register to name both files with a line trigger and an owner. It meets the
rule in one edit, but those files grow with almost every re-vendor, so the question returns.

## 3. WG-96: name the store

`docs/ARCHITECTURE.md:359`. Before: "... and `docs/settings-rework/` (the frozen settings-panel reworks, ...)". After: add
"`docs/pre-release-checklist/` (the release checklist's record per run and its living `attempt.json`)" to the same sentence.
Optionally make `tests/test_docmap.lua` fail when a folder under `docs/` holding tracked `.md` is not named.

## 4. WG-76: leave the hub as it is

437 against "roughly 400", with no section over its threshold. A further spill would move text for its own sake. Look
again when a section passes 60 lines or the file passes 500.

## 5. WG-77: symbols, not line numbers

In `WhatGroup.toc`, remove the `(file:line)` numbers from the comments and keep the file and symbol, for example
"`core/DebugLogSetup.lua`'s `lib:New`". Do all nine, not only the four stale ones: the other five will drift the same way.
