# 02 — Deviations (2026-12-08)

**Standard:** v2.127.0 (2026-12-07), read from the sibling checkout at `969d90b`. **ID prefix:** `WG-`
(stable since 2026-07-12).
- **New IDs:** WG-85 to WG-92.
- **Reopened:** WG-76 and WG-77.
- **Carried:** WG-48.
- **Closed since 2026-10-07:** WG-84 and WG-71.

**Grading is by impact, not rule strength** (`AUDIT.md` step 5). A doc-only or config-only failure is
**Low** or **Info** even when the rule it fails is a MUST, and each entry still names that MUST.

## Tally: both numbers, with their basis

| | Count |
|---|---|
| **Headline tally (roots only)** | **10** |
| Derived dependents (`derived from …`, excluded above) | 1 (WG-92) |
| **Total including dependents** | **11** |

| Grade | Roots | Including dependents | IDs |
|---|---|---|---|
| **High** | 0 | 0 | none |
| **Medium** | 1 | 1 | WG-85 |
| **Low** | 7 | 8 | WG-90 · WG-86 · WG-87 · WG-88 · WG-89 · WG-77 · WG-76 (+ WG-92 derived) |
| **Info** | 2 | 2 | WG-48 · WG-91 |

**MUST failures:** **7 roots** (WG-85, WG-90, WG-86, WG-87, WG-88, WG-89, WG-77). That rises to **8**
when WG-92 is included, because its rule is `slash-commands-§7`'s step 4 under `testing-§12`.
- Six of the seven roots are **Low**: none of them reaches a player, a SavedVariables table or a session
  today, and the Low grade does not make those rules optional.
- WG-76 fails a **SHOULD**.
- WG-48 and WG-91 are observations.

**Verdict: minor deviations.** Nothing is High. The one Medium is the stand-down survivor
`slash-commands-§7` v2.127.0 names by file and function, the skin notice's `C_Timer.After` retry. The
rest are doc and record gaps that arrived with the standard's moves from v2.77.0 to v2.127.0 and with the
hub's growth since the last audit.

### Owed at adoption (no severity, not counted)

- **The report seam, `D:Report` / `Serialize` (LibKa0s#79).** The addon makes no `:Report(` call and has
  no `DevTools_Dump`, so nothing is graded under debug-logging-§15. `AUDIT.md` says to list it here. Per
  the owner's instruction relayed for this run, if the owner declines it, the decline belongs in the
  collated adoption-declines list (04 §6), **not** in an issue.

---

## Recorded deviations: accepted, not re-filed

The register is `docs/ARCHITECTURE.md` → `## Documented deviations` (`:590`), with **ten** rows at
`:598-607`. Every trigger was evaluated against today's tree and every evidence id was resolved. None of
these rows counts toward the tally or the MUST count. The evidence is in 03 §B.

| Rule (row) | Decided | Trigger evaluated today | Evidence ids | Status |
|---|---|---|---|---|
| `performance-§12`, the exemption not claimed (`:598`) | 2026-08-06 | (1) No amendment has landed: `performance-§12` (a) still names "no repeating ticker". (2) The ticker is still window-bounded (`modules/Frame.lua:676`). The skin-notice retry stays the one-shot the owner ruled on 2026-11-06. WG-85's fix moves it onto a cancelable one-shot, which still does not fire this trigger. | #7, #18 (`state:will-not-do`) resolve | **Confirmed, not fired.** |
| `localization-§1` (`:599`) | 2026-08-05 | `ls locales/` → `enUS.lua` only | `F-006 (docs/reviews/2026-08-05/)` resolves | **Confirmed, not fired.** |
| `events-frames-taint-§8` (`:600`) | 2026-08-05 | (1) The only trigger-set API is `C_Spell.GetSpellCooldown`, read through `LibKa0s-Compat-1.0` and guarded by `Compat.IsSecret`. (2) `WhatGroup._print` is set at `core/WhatGroup.lua:191`, before every `settings\` file in TOC order. | `WG-37 (docs/audits/2026-08-05/)`, `F-001`/`F-008 (docs/reviews/2026-10-07/)` resolve | **Confirmed, not fired.** |
| `standalone-windows`, footer Close with no mark (`:601`) | 2026-08-25 | The footer still holds one wide button | `WG-52` resolves | **Confirmed, not fired.** |
| `standalone-windows`, bottom Close kept (v2.115.0) (`:602`) | 2026-11-19 | There is no other bottom-edge control | the owner's waiver in Ka0sAddonsCommonTasks; `standalone-windows` names it | **Confirmed, not fired.** |
| `standalone-windows`, ESC proxy (`:603`) | 2026-09-12 | The popup still parents a `SecureActionButtonTemplate`. The section still reads "Secure/action-button content is the exception" (`standalone-windows.md:7`). | none cited | **Confirmed, not fired.** |
| `frame-layering-§1`, `-§4`, DIALOG and not toplevel (`:604`) | 2026-10-24 | The exception is still in `frame-layering.md:49` | WHA-Z02/Z03 | **Confirmed, not fired.** |
| `frame-layering-§4`, mouse-live residual (`:605`) | 2026-10-24 | POPUP-10 has not been run. `frame-layering.md:92` still allows the residual as a register row. | WHA-Z01 | **Confirmed, not fired.** |
| `layout-§1`, `automated-tests-§4`, band files (`:606`) | 2026-10-31 | `modules/Frame.lua` is 1299 and `core/WhatGroup.lua` is 1235, both under 1450. No function in either is above CCN 13 in the newest bundle. | `WHATGROUP-R-14 (docs/reviews/2026-09-07/)` resolves | **Confirmed, not fired.** |
| `options-ui-§1`, route (b) (`:607`) | 2026-09-24 | `options-ui.md:62` still makes route (a) a SHOULD and still names WhatGroup#22. #22 is closed `state:done` and has not been reopened. | #22 resolves | **Confirmed, not fired.** |

**Rows whose cited rule the standard has since changed:** none.

**`state:will-not-do` issues with no register row:** #5 (a MAY field), #7 and #18 (behind the
`performance-§12` row), #9 and #10 (host helpers), #11 (a library gap), and #12, #13, #14 and #21
(optional majors `library-stack-§7` does not require). None of them is a ratified deviation that is missing
its row. #12 is now contradicted by the code (WG-91).

## Examined and deliberately not filed

- **`lock` / `unlock` verbs** exist and write the *Lock frame* row through `SlashToggleLock`. That is a
  MAY, and the shape is correct.
- **`ARCHITECTURE.md`'s own map row** is absent. That is a MAY, and an audit MUST NOT file either state.
- **The Skin `OnLooksChanged` subscription** (`modules/FrameSkin.lua:133`) survives the stand-down. It
  has no unregister: `LibKa0s-Skin-1.0`'s `lib:OnLooksChanged` (`libs/LibKa0s/Skin.lua:711`) offers none.
  It is therefore v2.127.0's one-way carve-out. Its body gates on `NS.IsStoodDown()`
  (`modules/FrameSkin.lua:104`), and `NS.StandUp` re-anchors. Compliant.
- **AceDB profile callbacks** (`core/WhatGroup.lua:362-364`) are setup under `slash-commands-§7` *What MUST
  survive*.
- **`macrotext`** (`modules/Frame.lua:615`) is a `/cast` secure macro, not chat. `events-frames-taint-§11`
  has no sender to bind.
- **`→` in debug strings** (`core/WhatGroup.lua:1217`, `modules/Frame.lua:434`) draws in the console's
  monospace face, which `localization-§7` allows. The em-dashes elsewhere are in the safe set.
- **The degraded window-skin colors** (`core/CoreSetup.lua:109-110`) are the library-absent fallback
  inside the Core setup file. They are not #107.
- **The `performance.md` sweep reads 31 lines on 2026-11-06, and 29 today.** The count is dated
  (`documentation-§6`) and the row behind it claims no exemption.
- **`tests/_kit` fixture `SKIP` lines** in the run output, such as "no .toc at the repository root (a
  library repo)", are the kit's self-tests running fixture repos. They do not count against the run's
  1 declared skip.
- **The watch list's three band entries all read *Accepted*.** `AUDIT.md`'s mechanical "every entry
  Accepted" clause fires here. Two of the three, however, carry the tracked deviation id #53 asks for,
  the `layout-§1`, `automated-tests-§4` register row. The third, `tests/test_libka0s.lua`, is at 1 of 3
  release runs. Recorded as an observation under WG-48 rather than as a separate root.

---

## Medium

### WG-85: the skin notice's combat retry is a `C_Timer.After` the stand-down cannot cancel *(new)*

**Section:** `slash-commands-§7` (**MUST**: *a callback that can fire after a stand-down MUST be armed on
a cancelable timer … and that timer MUST be canceled at stand-down*, v2.127.0), and also its *no
SavedVariables write originates from a game event*. Anti-pattern #85.
**Where:** `core/SkinSetup.lua:400-405` (the arm), `:393-397` (the stood-down branch) and `:387` (the
write).

`NS.MaybeShowSkinNotice` arms `_G.C_Timer.After(NOTICE_RETRY, …)` when the library answers `"combat"`.
`C_Timer.After` returns no handle, so `NS.StandDown` → `NS.HideSkinPicker`
(`core/SkinSetup.lua:336-345`) cannot cancel it.
- A player who disables the addon mid-fight, while the notice is owed, gets a callback up to 5 s later.
- That callback reaches the stood-down branch, which calls `O.SkinNotice(nil, noticeStore, true)`.
- When another Ka0s addon has claimed the notice this session, the library's `recordOnly` path runs
  `store.set(v)` (`libs/LibKa0s/OptionsSkinPicker.lua:1341-1342`, inside `O.SkinNotice` at `:1331`). That writes `db.global.skinNotice`
  while disabled, from a timer the combat state armed.

`slash-commands-§7` names exactly this shape: "the skin notice's combat retry in the per-addon
`core/SkinSetup.lua` … whose stood-down branch can still write `db.global.skinNotice` … Those copies are
audit debt, filed against this bullet."

**Why Medium, not High.** The `slash-commands-§7` graduation guidance makes a game-event SavedVariables
write High. This one is different in three ways:
- It is a seen-record, a number no player can observe.
- The same addon would write the same value on its next stood-up login.
- It needs a narrow sequence: the notice is still owed, the player is in combat, the addon is disabled
  inside the 5 s window, and another addon has claimed the notice.

What remains is a timer the player asked to stop paying for, which is the Medium the guidance assigns to an
armed timer.

**Fix:** arm the retry on an AceTimer handle (`NS.addon:ScheduleTimer`) or `C_Timer.NewTimer`, keep it
beside `loginTimer`, and cancel it in `NS.HideSkinPicker`. Pin it in `tests/test_disabled.lua` step 4
(WG-92). See 04 §1.

## Low

### WG-92: `tests/test_disabled.lua` step 4 never arms the notice retry, so it cannot go red against WG-85 · *derived from WG-85*

**Section:** `slash-commands-§7` (*The conformance test*, step 4: **MUST** assert that no timer is armed),
under `testing-§12`.
**Where:** `tests/test_disabled.lua:209-233`.

Step 4 arms the notify timer and asserts `#mock.__timers() == 0` after the stand-down. It never drives
`NS.MaybeShowSkinNotice` into its `"combat"` answer. The kit's queue would show the `C_Timer.After` entry
(`tests/_kit/mock_record.lua:102-104`), but nothing puts one there. The step is therefore green against
WG-85's survivor.
- This dependent stays under WG-85 because one fix closes both.
- It does not graduate: it is not reachable by a user, and it is not graded higher than its root.

**Fix:** a step-4 case that stubs `O.SkinNotice` to answer `"combat"`, calls `NS.MaybeShowSkinNotice`,
stands down, and asserts `#mock.__timers() == 0`, with `-- red under: arming the retry with C_Timer.After`.

### WG-90: step 6 discards `__fireUnconditional`'s count, so it passes against a harness that dispatched nothing *(new)*

**Section:** `slash-commands-§7` (*The conformance test*, step 6: **MUST**, *each fire MUST be shown to
have reached at least one handler*), and `testing-§12`.
**Where:** `tests/test_disabled.lua:304-306`.

`mock.__fireUnconditional(NS.addon, "GROUP_ROSTER_UPDATE", …)`, and the same call for
`PLAYER_REGEN_DISABLED` and `PLAYER_REGEN_ENABLED`, are bare statements. The count each returns
(`tests/_kit/mock_record.lua:622-634`, `0` when nothing was reached) is thrown away.
- The three zero assertions that follow, at `:314-316`, would pass if the kit dispatched nothing.
- The combat-entry event is among the three.
- The `LFG_LIST_APPLICATION_STATUS_UPDATED` and `OnApplyToGroup` calls at `:307-309` call the handler
  directly, which the rule accepts.

**Fix:** `assertTrue(mock.__fireUnconditional(...) >= 1, event .. " reached a handler")` per event, with a
`-- red under:` naming the mutation.

### WG-86: the reason WhatGroup is Retail-only is recorded in neither required place *(new)*

**Section:** `clients-§2` (**MUST**: *a single-client addon MUST record that reason in two places: its
README, in the supported-clients sentence … and its `docs/ARCHITECTURE.md`, in the per-client feature
table's place*). Also `documentation-§1` item 2: a single-client sentence "is followed by the reason in a
second short sentence".
**Where:** `README.md:9` and `docs/ARCHITECTURE.md` (no clients passage).

The README opens "Retail only." and goes straight into the description. The hub's only mention of
clients is the Tier 2 row for `forever-quirks.md` (`:563`). The reason does exist in `docs/scope.md:22`,
where the Premade Group Finder API surface is retail-specific, but neither rule accepts `scope.md` as the
home.

**Fix:** one README sentence after "Retail only." and one hub paragraph. See 04 §2.

### WG-87: `db.global.skinNotice` is named non-setting state that no doc names *(new)*

**Section:** `architecture-§5` (named non-setting state; a doc-only **MUST** failure, Low, when unnamed),
and `documentation-§5` for the hub sentence it falsifies.
**Where:** `core/SkinSetup.lua:385-388` (the store and its writer) and `docs/ARCHITECTURE.md:109`.

The account-wide notice record, "`db.global.skinNotice`, a number", is recorded data the addon builds
itself. No control sets it and no row addresses it, so it is class (e) state.
- `grep -rn skinNotice docs/*.md` is empty.
- The hub says "The account-wide `global` table carries `schemaVersion`, `windows` and `minimap`", which
  is no longer the whole set.

**Fix:** a third *Named non-setting state* entry naming the storage key, the owner (`core/SkinSetup.lua`,
`noticeStore`) and the writer (`noticeStore.set`, called only by the library's `SkinNotice`). Correct the
`:109` sentence too. See 04 §3.

### WG-88: two angle-bracket placeholders in the README *(new)*

**Section:** `documentation-§1` (**MUST NOT**: *angle-bracket placeholders MUST NOT appear in shipped
README content … including inside backticks*).
**Where:** `README.md:36` (`` `<key> +1` ``) and `README.md:62` (`` `/wg profile <name>` ``).

CurseForge strips both as unknown HTML tags. Players there read "the button reads `+1`" and "`/wg
profile` switches to one". The second of those reads as if no argument is needed. It is graded Low because
it is a doc on the project page; the in-game `/wg help` text is correct.

**Fix:** `` `/wg profile name` `` and "the button reads the key followed by `+1`". The edit goes through
the README's de-AI pass.

### WG-89: three Tier 2 docs have neither a file nor a *Not applicable* row *(new)*

**Section:** `documentation-§3` (**MUST**: *Not applicable is a valid state, and it MUST be stated … a
Tier 2 doc whose trigger has not fired is recorded as a row in `## Documentation map` carrying the
trigger*).
**Where:** `docs/ARCHITECTURE.md:557-568` (`### Conditional`).

The table carries eight Tier 2 rows. Three are missing:
- **`known-limitations.md`**: the trigger is Known Limitations past ~60 lines. Today it is 11 lines
  (`:530-540`). Not fired.
- **`taint.md`**: the trigger is Taint Notes past ~60 lines. Today it is 40 lines (`:228-267`). Not
  fired.
- **`forever-probes.md`**: new in v2.127.0. The trigger needs Clients to include Forever, and WhatGroup
  is `Retail`. Not fired.

None of these triggers has fired, so the rows are owed and the files are not.

**Fix:** three *Not applicable* rows. See 04 §4.

### WG-77: docs and comments have drifted from the tree · *reopened*

**Section:** `documentation-§5` (**MUST**: keep the doc set in sync with code), and `documentation-§7`
(**MUST NOT** drift) for `DEPENDENCIES.md`.
*Reopened:* the 2026-10-07 sites are all fixed, and these are new ones.

| Site | Says | Tree says |
|---|---|---|
| `DEPENDENCIES.md:139-141` | "The only other reason Python appears in this file is the logo recipe in section 3; no script, test or build step in this repo is written in Python." | `tools/seeds/teleports.py` and `tools/seeds/test_teleports.py` are Python, and their tests are in the commit gate (`CLAUDE.md` gate line; `DEPENDENCIES.md:257-258` itself says so). |
| `DEPENDENCIES.md:40-42` | "Five things. Lua 5.1, luacheck and ka0s-bounded are required … git … lizard …" | The gate also needs Python 3, which the same paragraph's last sentence adds. The count names five sections (2.1–2.5) and leaves the sixth gate dependency to section 3. |
| `Bindings.xml:2` | "the plain, hidden WhatGroupTogglePopup button that modules/Frame.lua creates at load … Its labels and NS.BINDINGS are set there" | The button, its labels and `NS.BINDINGS` are in `modules/FrameBinding.lua` (`:32`, `:37`, `:52-53`). It left `modules/Frame.lua` in FX-WG-SIZE on 2026-10-31. |
| `DEPENDENCIES.md:253` (SHOULD, `documentation-§6`) | `` `tools/seeds/teleports.py:1` is `#!/usr/bin/env python3` `` | It resolves today. A present-tense in-repo `path:line` is the drift-prone form, and this is the only one in the 24 live docs (03 §H). |

It is graded Low because these are docs and comments, and none of them faces a player.
**Fix:** one sync pass. See 04 §5.

### WG-76: the hub has grown to 615 lines · *reopened*

**Section:** `documentation-§3` (**SHOULD**: *the whole file SHOULD stay under roughly 400 lines*).
**Where:** `docs/ARCHITECTURE.md` (615 lines). It was 387 at `45a2eac`, the commit that closed WG-76.

Every mandated section is within or at its ~60-line spill threshold, so the MUST half holds. The growth
is in four sections the standard does not mandate:
- `## Frame layering`: 54 lines (`:268-321`)
- `## Tooltip placement`: 38 lines (`:322-359`)
- `## Skins`: 105 lines (`:360-464`)
- `## Invariants worth not breaking`: 30 lines (`:465-494`)

`## External dependencies` carries a single 2,700-character line (`:510`).

**Fix:** move Skins, Tooltip placement and the title-bar-marks prose into Tier 3 docs, leaving a summary
and one link each. See 04 §7.

## Info

### WG-48: the automated-test record is 73 commits behind HEAD · *carried, re-measured*

**Section:** `automated-tests-§4`, anti-pattern #51.
**Where:** `docs/automated-tests/RESULTS.md` (newest row `20261104-042405`, `a76ac32`, clean).

| | Recorded `20261104-042405` | HEAD `de7aac0`, `--no-bundle` |
|---|---|---|
| NLOC / functions | 16733 / 2275 | **17588 / 2388** |
| Max CCN / warnings | 15 / 0 | 15 / 0 |
| Band files | 3 | 3 (same three; `modules/Frame.lua` 1256→1299, `core/WhatGroup.lua` 1233→1235, `tests/test_libka0s.lua` 1070→1117) |
| `blindFiles` / `crashedFiles` | 0 / 0 | suite `pass` |

- Distance, as reported by the runner: 73 commits.
- Nothing crossed a threshold and no file entered the band.
- No release has been cut since 1.6.0 (`20261009-191829`), and the checkpoint is the release. That keeps
  this at Info.
- The watch list's *Accepted* observation is recorded above.

**Fix:** the next release run is a full four-suite bundle. See 04 §8.

### WG-91: issue #12 declines `LibKa0s-Widgets-1.0`, which the addon has since adopted *(new)*

**Section:** `audit-review-history` (the decision record is kept current). This is an observation, not a
register failure, because an optional-major decline is not a deviation.
**Where:** issue #12 ("LibKa0s-Widgets-1.0: declined — no control in this addon wants it",
`state:will-not-do`), against `modules/FrameLayout.lua:64` (`W.HeaderButtons`) and
`docs/ARCHITECTURE.md:510` ("**Widgets** (`W.HeaderButtons` for the popup's title-bar marks…").

**Fix:** per the owner's relayed instruction, no new issue is filed. Record #12 as **superseded
(adopted)** in the collated adoption-declines list (04 §6), which also gathers #7, #9, #10, #11, #13,
#14 and #21 for owner review.

---

## Closed since 2026-10-07

| ID | Closed by | Evidence today |
|---|---|---|
| WG-84 | the owed `Hide` registration moved onto the helper | `core/WhatGroup.lua:461` `NS.SafeRegisterEvent(self, "PLAYER_REGEN_ENABLED", "OnDisabledCombatEnded", NS.RejectedEvents)`, pinned at `tests/test_disabled.lua:726` |
| WG-71 | consolidated span bundles (`docs/revendor/2026-10-07-v1.69.0-v1.70.0/` and later) | the re-vendor check reads 77 vendored tags and 77 recorded, with an empty difference (03 §D) |
| WG-77 (2026-10-07 sites) | sync-docs passes `6ea4917`, `9d50426`, `e3071cf` | the compat count reads 9 by documentation-§3's grep, and the hub states counts as rules. Reopened on new sites above. |

## Recorded as compliant, not as omissions

- **layout:** §1 census present, current and gated, with no generator misplaced and `Bindings.xml`
  correct. §4 TGA is type 2, 128², 32 bpp.
- **toc-file:** §1–§5. Load-bearing lines are annotated, the nine comment citations resolve, and
  `test_toc_paths` is wired.
- **library-stack:**
  - §7: whole payload; both `diff -r` clean against `v1.124.1`; icon subset equals the declaration; the
    declaration covers the library-drawn `close`, `copy`, `clear` and `info`; no sounds.
  - §8: seam fed `addonName`, one `RegisterLSM` (`core/MediaSetup.lua:93`), no private media.
- **architecture:** §1–§7, apart from WG-87.
- **savedvariables:** all sections.
- **options-ui:** §1 (stubs, route (b) under its row), §2, §5, §13–§16, §20 and §21. The vocabulary greps
  are empty, and the `StaticPopup_Show` buttons are *Reset all settings*, which is exempt.
- **skinning:** adopted. (a)–(k) clean, the preview mode matches the roster, and the skin verb comes
  after `config`.
- **frame-layering:** clean, with its two rows.
- **standalone-windows:** one close wrapper, with its three rows.
- **launcher:** §1–§6.
- **slash-commands:** §1–§6 and §8. §7 apart from WG-85, WG-90 and WG-92: one latch, every event and the
  `EventRegistry` callback unregistered, live verbs built on `LIVE_VERBS`, and steps 1–3, 5 and 7–10
  asserted.
- **debug-logging:** §1–§14. The diagnostics check (items 1–7) and the library's-own-lines check are
  clean.
- **events-frames-taint:** §1 (the helper everywhere), §2–§7, §8 via its row, §9 (both hooks pinned),
  and §10–§11 not engaged.
- **clients:** apart from WG-86. Retail TOC shape, no `WOW_PROJECT_*`, and the `clients-§10` seed
  contract wired.
- **localization:** §1 via its row, §2–§5, §7.
- **compat, packaging, line-endings** (e = 0, gate wired), **lint** (0/0 over 79 files, no top-level
  ignore).
- **testing:** §1–§15, apart from WG-90 and WG-92. The inventory is in sync, the badge equals Total, and
  the vendor gate is green.
- **performance:** via its row.
- **automated-tests:** §2 and §3 (sighted, kit 68). The record is WG-48.
- **documentation:**
  - §1: everything except WG-86 and WG-88.
  - §2, §4 and §6.
  - §3: tiers, map, quirks block and superpowers, except WG-89 and WG-76.
  - §5 and §7: WG-77.
- **audit-review-history:** register MUSTs met, every re-vendor recorded, no `LEDGER.md`, labels only.
- **naming-cheatsheet, versioning-git, public-api** (not engaged).

Anti-patterns clear except **#85** (WG-85). #53 is an observation under WG-48.
