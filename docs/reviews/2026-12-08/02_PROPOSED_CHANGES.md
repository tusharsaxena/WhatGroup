# WhatGroup review 2026-12-08 — proposed changes

**Standard resolved:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**, read from the sibling checkout
`../WowAddonStandards` at `969d90b` (clean; HEAD equals `origin/master`). Every change below was
checked against it as a guardrail; this is not a compliance audit.

## HLD

### Theme A — one combat rule for every geometry change on the popup (F-001, F-002)

`f` parents a `SecureActionButtonTemplate`, and this file already refuses size, scale, re-anchor and
`Raise` under lockdown for that reason. The drag is the last geometry path without the guard. The
change makes the title bar's `OnMouseDown` refuse under `InCombatLockdown()` the way `ApplyFrameSize`
does (a debug line, no move), and teaches the mock that geometry on a protected ancestor in combat is
recorded into `mock.blocked`, so the suite can see the whole class rather than only `Show`/`Hide`.

- **Alternative rejected: re-parent the secure button to a separate holder** so `f` is no longer
  protected. That is the documented trigger in `docs/ARCHITECTURE.md`'s register (the WHA-Z01
  residual), a much larger change with its own anchoring rules (`docs/midnight-quirks.md`, "Secure
  buttons can't have an explicit non-secure anchor target"), and out of scope for one missing guard.
- **Alternative rejected: queue the drag for combat end.** A drag is a live gesture; replaying it later
  has no meaning. Refusal is what size and scale already do.
- **Gate:** S-01 (in-client) first. If the client permits `StartMoving` on `f` in combat, F-001 is
  withdrawn and C-01 is not applied; C-02 still lands, modeling only what S-01 shows is protected.

### Theme B — capture lifetime keyed on transitions, not states (F-003)

`GROUP_ROSTER_UPDATE` should wipe on the **leave edge** (`wasInGroup and not inGroup`), which is what
its comments say. Outstanding applications already end through `APPLICATION_ENDED`; a solo tick
should leave them alone.

- **Trade-off weighed:** the state-keyed wipe also clears a `pendingInfo` that an accepted-but-never-
  joined invite left behind. On the edge-keyed form, that capture would live until the next real leave
  or the next accept (which replaces it and resets `notifiedFor`, `core/WhatGroup.lua:1213-1214`). To
  keep that protection, C-03 also wipes `pendingInfo` alone on a solo tick when nothing is outstanding.
- **Alternative rejected:** leaving the code and fixing the comments. The data loss is the defect.

### Theme C — one deferral mechanism for the first-run skin surfaces (F-004)

Drop the 5 s `C_Timer.After` poll. The in-combat call already queues `"skinPicker"` on the combat-end
queue, whose drain calls the wrapper `NS.MaybeShowSkinPicker`, notice first. One mechanism, wiped by
`NS.FrameStandDown` (`modules/Frame.lua:1247`), nothing armed while disabled (anti-patterns #85,
slash-commands-§7).

- **Risk:** the notice now waits for combat end rather than the first 5 s tick after it — the same
  moment in practice, since the poll could only succeed out of combat.

### Theme D — text and docs that say what the code does (F-005..F-010)

Comment and doc corrections, locale routing of the live slash usage text, a role-label precedence
fix for previews, a validated window restore, and the help row naming its sub-verb.

## Upstream change-set

None. No finding traces into `libs/` or `tests/_kit/`; the vendored payload matches `v1.124.1`.

## LLD

### C-01 — refuse the title-bar drag under lockdown (F-001)

`modules/FrameLayout.lua`, `FrameLayout.Build`, the title bar's `OnMouseDown` (`:122-126`):

```lua
titleBar:SetScript("OnMouseDown", function()
    local pr = WhatGroup.db and WhatGroup.db.profile
    if pr and pr.locked then return end
    -- f parents the secure teleport button: moving it moves a protected child, refused in combat
    -- exactly as ApplyFrameSize/ApplyFrameScale/ResetFramePosition refuse (modules/Frame.lua).
    if InCombatLockdown() then
        NS.Debug("Frame", "popup drag refused: in combat")
        return
    end
    f:StartMoving()
end)
```

`OnMouseUp` stays unconditional (its comment at `:119-121` gives the reason). `Windows.Save` after a
refused drag rewrites the unchanged point — harmless.

- **Tests:** add to `tests/test_testmode.lua` (beside "the lock is honored while it is up",
  `:297-315`) a case: `mock.combat = true`, unlocked, `OnMouseDown` → `StartMoving` not called and
  `mock.blocked` empty; `-- red under: delete the InCombatLockdown guard`. **+1 case**: the
  `docs/test-cases.md` regeneration (`lua tests/run.lua --list`) and the README badge move to
  **1150/1150** in the same commit (testing-§7).
- **Docs:** `docs/frame.md:25` (Drag handle row) gains "refused in combat"; add smoke COMBAT-15.
- **Complexity:** `FrameLayout.Build`'s inner closure +1 CCN; no watch-list effect expected.

### C-02 — the mock records geometry on a protected subtree in combat (F-002)

`tests/wow_mock.lua` (this addon's own file, not `tests/_kit/`): give `StartMoving`, `SetPoint`,
`ClearAllPoints`, `SetSize`, `SetScale` the `api.Hide` treatment (`:246-252`) — when
`mock.combat and holdsProtected(f)`, append `"<name>:<Method>()"` to `mock.blocked` and do not
perform the call. Model only the methods S-01 (and existing in-client history) shows to be blocked.

- **Risk:** existing cases that resize/scale in combat through a path the code already guards are
  unaffected; any case that now records a block is a real finding, not a test to weaken.
- **Tests:** one falsification case in `tests/test_frame.lua`: in combat, call `f:SetScale(2)`
  directly on the built popup → `mock.blocked` has one entry. **+1 case** (badge **1151/1151** if
  landed with C-01).

### C-03 — wipe on the leave edge (F-003)

`core/WhatGroup.lua`, `WhatGroup:GROUP_ROSTER_UPDATE` (`:1078-1096`):

```lua
local left = wasInGroup and not inGroup
wasInGroup = inGroup
if left then
    self:WipeCapture()
elseif not inGroup and self.pendingInfo and next(capturesByResult) == nil
       and next(pendingApplications) == nil then
    -- An accepted invite that never seated us: nothing outstanding, so the stale capture goes.
    self.pendingInfo, notifiedFor = nil, nil
end
```

(`wasInGroup = inGroup` moves above the branch; the `_TryFireJoinNotify` transition test stays
first.) Update the `:1029` and `:152` comments only if wording changes.

- **Tests:** `tests/test_lifecycle.lua` — "a solo roster tick keeps an outstanding application's
  capture" (apply → applied → solo tick → inviteaccepted with a fresh read lacking mapID → popup info
  carries the queued `mapID` and `appliedRoles`; `-- red under: restore the state-keyed wipe`), and
  "a solo tick with nothing outstanding drops a stranded pendingInfo". **+2 cases.**
- **Complexity:** `GROUP_ROSTER_UPDATE` +2–3 CCN, well under 15.

### C-04 — retire the skin-notice poll (F-004)

`core/SkinSetup.lua`, `NS.MaybeShowSkinNotice` (`:390-407`): delete the `if why == "combat" …
C_Timer.After …` block, `NOTICE_RETRY` and `noticeWaiting`; amend the `:372-376` comment to "In combat
nothing is claimed; the combat-end queue's `skinPicker` replay asks again." Confirm
`NS.MaybeShowSkinPicker` queues `"skinPicker"` on the `why == "combat"` path (it does, through
`pickerFirstRun`, `:357-366`).

- **Tests:** in `tests/test_skin_picker.lua`, a case: notice answers `"combat"` → no `C_Timer.After`
  recorded; after `NS.FrameDrainCombatEnd()` with combat off, the notice is asked once more.
  `-- red under: restore the C_Timer retry`. **+1 case.** `tests/test_lintconfig.lua` keeps `C_Timer`
  granted (still used elsewhere).
- **Standards:** removes a timer a stand-down could not cancel (slash-commands-§7, anti-patterns #85).

### C-05 — comment and doc corrections (F-005, F-006)

- `core/WhatGroup.lua:1117-1119`: "sits at the CCN 15 ceiling" → "is the file's most complex
  function (CCN 13 at the 2026-12-08 sighted run)". Comment only.
- `docs/frame.md:159`: replace "the title bar still drags and" with "the body and the teleport button
  still take clicks (the title bar, its marks and the Close button are mouse-dead, WHA-Z01)".

### C-06 — route the live slash usage text through `NS.L` (F-007)

`settings/Slash.lua:379-381, 399, 477-479, 515, 524-526`, `core/DebugLogSetup.lua:109`: each whole line
becomes an `enUS.lua` key; the ON/OFF line becomes one key with a placeholder
(`L["debug logging %s"]:format(...)`), never a concatenated fragment (localization-§1). The
LibKa0s-absent fallback dispatcher (`:184-219`) is left as is — it mirrors the library's own wording.

- **Tests:** if `tests/test_slash.lua` pins any of these strings verbatim, they keep passing (enUS
  values are identical). No count change.

### C-07 — previews render their own role (F-008)

`core/Labels.lua:66-70`: let a record opt out of the live assigned role — `GetRoleLabel(info)` uses
`AssignedRole()` only when `not info.preview`; `core/TestPreview.lua`'s `SampleInfo` sets
`preview = true`. Real captures are unchanged.

- **Tests:** `tests/test_labels.lua` — grouped as TANK, `GetRoleLabel(SampleInfo())` contains the
  DAMAGER name; a real capture still shows TANK. **+1 case.**

### C-08 — validate the restored point (F-009)

`core/Util.lua`, `NS.Windows.Restore`: accept the saved point only when `point`/`relPoint` are
members of the nine anchor names and `x`/`y` are numbers; otherwise drop `db.global.windows[name]` and
return false (the frame keeps `anchorDefault`).

- **Tests:** `tests/test_util.lua` — a saved `{ point = "MIDDLE" }` returns false, leaves the default
  anchor, and clears the store. **+1 case.**

### C-09 — the debug help row names its sub-verb (F-010)

`settings/Slash.lua:89`: "Open/close the debug window — `/wg debug on|off` toggles logging,
`/wg debug diagnostics` writes the report". The new text is an `L` key edit in `locales/enUS.lua`
too. No count change unless a case pins the help line.

### Count movement

C-01 +1, C-02 +1, C-03 +2, C-04 +1, C-07 +1, C-08 +1 = **+7 → 1156 passing** if all land.
`docs/test-cases.md` (regenerated with `--list`, never hand-edited) and the README `[tests]` badge
move in the **same commit** as each case.

## Standards conformance

| Change | Conformance note |
|---|---|
| C-01 | Same refusal shape as the existing guards; no new deviation. The WHA-Z01 register row is untouched. |
| C-02 | `tests/wow_mock.lua` is authored here; `tests/_kit/` is not touched (testing-§1). |
| C-03 | Single capture-state seam (`WipeCapture`) kept; no new SV write. |
| C-04 | Removes a timer the stand-down could not cancel (slash-commands-§7, anti-patterns #85). The combat-end queue is the existing single seam (events-frames-taint-§1: no private frame). |
| C-05 | Comment/doc only. US English kept. |
| C-06 | localization-§1 routing SHOULD; whole sentences routed with placeholders. |
| C-07 | Display-only; `SampleInfo` stays a record of its own (preview-mode). |
| C-08 | Restore stays the one reader of `db.global.windows`; reset semantics unchanged (options-ui-§15). |
| C-09 | Locale key change only. |

No change targets `libs/` or `tests/_kit/`.
