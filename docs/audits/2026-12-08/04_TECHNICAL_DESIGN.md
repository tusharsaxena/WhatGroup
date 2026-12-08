# 04 — Technical design (2026-12-08)

How to close each gap in `02_DEVIATIONS.md`. The work is small and local: one Lua change in a setup
file, two test cases, and a documentation pass. No re-vendor is required. Moving to LibKa0s v1.128.0 is a
scheduling question, not a fix for anything filed here.

**Owner instruction relayed for this run:** adoption declines are **not** filed as GitHub issues. They
are collated in one documentation list for the owner to review later (§6). Nothing in this plan opens an
issue.

## §1 WG-85 and WG-92: a cancelable notice retry

**Files:** `core/SkinSetup.lua` and `tests/test_disabled.lua`.

Replace the `C_Timer.After` retry with a handle the stand-down can cancel. The addon already holds
one such handle, `loginTimer`, on its own AceTimer, so the retry takes the same shape:

```lua
local noticeTimer            -- the combat retry's AceTimer handle, or nil
...
if why == "combat" and not noticeTimer and NS.addon and NS.addon.ScheduleTimer then
    noticeTimer = NS.addon:ScheduleTimer(function()
        noticeTimer = nil
        NS.MaybeShowSkinNotice()
    end, NOTICE_RETRY)
end
```

Then, in `NS.HideSkinPicker`, which `NS.StandDown` already calls:

```lua
if noticeTimer and NS.addon and NS.addon.CancelTimer then NS.addon:CancelTimer(noticeTimer) end
noticeTimer = nil
```

- `noticeWaiting` goes away. The handle itself is the guard.
- Stand-up needs nothing extra. The next login or profile event calls `NS.MaybeShowSkinPicker`, which asks
  the notice again. A notice that combat interrupted before a stand-down therefore comes back on the next
  login, the same as the picker does.
- **Risk:** `NS.addon` is nil only before `core/WhatGroup.lua` loads, and the retry is armed only from
  calls that run after `OnEnable`. Without AceTimer the retry is simply skipped, which is the same
  degradation the login start already accepts (`NS.ScheduleSkinPicker`).
- **The `performance-§12` row is unaffected.** The retry stays a one-shot that re-arms one at a time
  (trigger (2)'s owner ruling of 2026-11-06). In `docs/performance.md`'s sweep row, replace "C_Timer.After"
  with the AceTimer call and say that the stand-down cancels it.
- **WG-92:** add a case to `tests/test_disabled.lua` step 4. Stub the Options instance's `SkinNotice` to
  answer `nil, "combat"`, call `NS.MaybeShowSkinNotice()`, assert that `#mock.__timers() > 0`, run
  `switchOff(NS)`, then assert `#mock.__timers() == 0`. Carry
  `-- red under: arming the notice retry with C_Timer.After (no handle to cancel)`. Then run the queue
  (`mock.__runTimers` or the kit's equivalent) and assert zero SavedVariables writes, which pins the
  `skinNotice` half too.

## §2 WG-86: record why WhatGroup is Retail-only

**Files:** `README.md` and `docs/ARCHITECTURE.md`.

- **README:** add one short reason sentence after "Retail only." at `:9`, in the player's voice. For
  example: "WoW Forever has no Premade Group Finder of this kind, so there is nothing for it to read
  there." Before writing it, confirm the fact with the owner or from the Forever client. The reason given
  in `docs/scope.md:22` is that the LFG API surface is retail-specific. Run the edit through the de-AI
  pass (documentation-§1).
- **Hub:** add a short `### Clients` paragraph under `## Module Map`, where clients-§4's per-client table
  would sit. It should say that Clients is `Retail` in `standards/ADDONS.md`, give the same reason, and
  link `scope.md`. Two lines.

## §3 WG-87: name `db.global.skinNotice`

**Files:** `docs/ARCHITECTURE.md` (`## Settings Schema`).

Add a third entry beside the two existing ones. It is short enough to keep the section under its
60-line threshold. If it is not, spill the three entries to `docs/schema.md` together, because the names
have one home:

> **Named non-setting state, third entry.** `db.global.skinNotice`, a number: the skin-notice version this
> account has seen (LibKa0s OptionsSkinPicker minor 9). **Owner:** `core/SkinSetup.lua` (`noticeStore`).
> **Writer:** `noticeStore.set`, called only by `LibKa0s-Options-1.0`'s `SkinNotice` when it claims or
> records the notice.

Correct `:109` to read "`schemaVersion`, `windows`, `minimap` and `skinNotice`".

## §4 WG-89: three *Not applicable* rows

**Files:** `docs/ARCHITECTURE.md` (`### Conditional`).

```markdown
| `known-limitations.md` | Not applicable | Known Limitations is about 11 lines, under the ~60-line spill threshold |
| `taint.md` | Not applicable | Taint Notes is about 40 lines, under the ~60-line spill threshold |
| `forever-probes.md` | Not applicable | Clients is `Retail`; the probe sheet is owed only where Clients includes Forever |
```

State the trigger as a rule, not as a bare line count that drifts. "Under the ~60-line spill threshold"
carries the rule. `tests/test_docmap.lua` should accept the three rows without change. If it enumerates
Tier 2 names, add the three names there as well.

## §5 WG-77: the sync pass

- `DEPENDENCIES.md:139-141`: say that Python also hosts the seed validator and its commit-gate tests
  (section 3), not only the logo recipe.
- `DEPENDENCIES.md:40-42`: name the gate's Python 3 dependency in the opening count. Either "Six things"
  with Python listed, or keep five and say "five, plus Python 3 for the seed tests (section 3)". Keep the
  count paired with its named list (documentation-§6).
- `Bindings.xml:2`: replace `modules/Frame.lua` with `modules/FrameBinding.lua`.
- `DEPENDENCIES.md:253`: change `` `tools/seeds/teleports.py:1` `` to "the script's shebang line" (the
  SHOULD form, documentation-§6).
- Run `/dev-copilot:sync-docs` afterwards so `CLAUDE.md`'s "newest frozen compliance snapshot" line names
  `docs/audits/2026-12-08/`.

## §6 WG-91 and the owner's instruction: collate adoption declines in one list

**Files:** a new Tier 3 doc, `docs/adoption-declines.md`, registered in `## Documentation map` →
`### Addon-specific`. It is not a hub section, because the hub is already past ~400 lines (WG-76).

**Why this shape.** Declining an optional LibKa0s major is not a deviation, because `library-stack-§7`
requires none of them. So it does not belong in `## Documented deviations`, which documentation-§3 forbids
from becoming a graveyard of compliance records. Today each decline sits in a closed issue. The owner's
instruction is to stop filing issues for these and to keep them in one reviewable document instead.

**Contents.** One table, `| Module or surface | Status | Reason | Decided | Source | Revisit when |`. One
row per adoption decision:

- Perf: declined, under the `performance-§12` register row. Cite that row; it stays the ratified home of
  the perf part.
- Bus (#21), Item (#13), Pool (#14), the host-owned `RestoreAllDefaults` (#10) and `InlineButton` (#9).
- The DebugLog console position (#11, a library gap).
- **Widgets (#12): superseded.** Adopted for `W.HeaderButtons`, so this closes WG-91.
- Sim: data only, with no session. Open #24 is the enhancement request.
- The report seam `D:Report` (LibKa0s#79): owed at adoption, awaiting the owner's decision.

**Rules for the doc.**
- The doc's top line states the rule: a new adoption decline is a row here, never a new issue. It is
  reviewed by the owner.
- A decline that departs from a MUST or a SHOULD still also needs its `## Documented deviations` row.
- The closed issues stay as history and are not edited.
- Add a pointer line to root `CLAUDE.md`'s docs list so the next agent writes declines here.

## §7 WG-76: bring the hub back toward ~400 lines

**Files:** `docs/ARCHITECTURE.md`, plus new Tier 3 docs.

- Move `## Skins` (105 lines) to `docs/skins.md` and `## Tooltip placement` (38) to `docs/tooltips.md`.
  Leave a three-line summary and one link for each.
- Move the title-bar-marks prose under `## Frame layering` into `docs/frame.md`, which is already the
  popup's Tier 3 doc. Keep the layers summary in the hub.
- Split the 2,700-character `## External dependencies` line (`:510`) into a short bullet list.
- That takes the hub to about 430 lines, and §6's doc keeps the new material out of it. Register each new
  doc in `### Addon-specific`. None of them duplicates Tier 1 or Tier 2 content.

## §8 WG-48: the record

No code change is involved. At the next release, `/dev-copilot:bump-version` and
`/dev-copilot:wow-automated-tests` write a full four-suite bundle at the release commit. In the watch
list, record each band entry's carry count. `core/WhatGroup.lua` and `modules/Frame.lua` are each at
2 of 3 release runs, and the register row is the tracked id #53 asks for. Shorten their *Disposition*
cells to the decision and the trigger, so the list can be read in one pass.

## Ordering and risk

- §1 is the only runtime change. It touches the stand-down path, so it lands with WG-92's case in the
  same commit and the full gate green.
- §2 through §7 are documentation only and can land in one sync commit. §6 should come before §7 so the
  map is edited once.
- No migration is needed: `skinNotice` keeps its key and meaning, and only its documentation changes.
