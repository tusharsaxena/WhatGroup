# 02 - Deviations (2026-12-30)

**Standard:** v2.153.1, sibling checkout at `2a41941`. **ID prefix:** `WG-`.
New: WG-93 to WG-96. Reopened: WG-77. Carried: WG-76.

Grades are by impact, not rule strength. A doc-only or test-only gap is Low even when the rule it fails is a
MUST, and the entry still names that MUST.

## Verdict: minor deviations

| Tally | Count | IDs |
|---|---|---|
| **Headline (roots only)** | **5** | WG-93, WG-95, WG-96, WG-76, WG-77 |
| Dependents, excluded above | 1 | WG-94 |
| **Total including dependents** | **6** | |

| Grade | Roots | With dependents | IDs |
|---|---|---|---|
| High | 0 | 0 | |
| Medium | 0 | 0 | |
| Low | 4 | 5 | WG-93 (+ WG-94), WG-95, WG-96, WG-76 |
| Info | 1 | 1 | WG-77 |

**MUST failures:** 3 roots (WG-93, WG-95, WG-96), 4 with WG-94. All are Low, so none blocks a release under
`releasing-§2.B17`; they are W6 rows. WG-76 fails a SHOULD.

## Low

### WG-93: a feature verb under the `perf` hold alone prints the disabled line *(new)*

**Section:** `slash-commands-§7`, *Which refusal, by hold* (**MUST**: the disabled refusal line is printed only while
the `disabled` hold is taken; a bare stood-down check cannot pick the line).
**Where:** `settings/Slash.lua:273`.

The descriptor passes `isEnabled = function() return not NS.IsStoodDown() end`, which is false under either hold, and
passes no `isPerfHeld`. With only `perf` held, `/wg show`, `test`, `lock` and `skin` all answer "Ka0s WhatGroup
is disabled - enable it with /wg enable" while `enabled` is already true. That was run, not inferred (03 section D).

The key binding is right: it asks `NS.StandDownRefusal` (`core/LifecycleSetup.lua:63`), which reads the holds. So the
two refusal sites give different answers to the same state.

**Why Low.** No player can reach it today. The addon declines `LibKa0s-Perf-1.0`, so nothing takes the `perf` hold
outside a test. `docs/adoption-declines.md:28` declines `isPerfHeld` for that reason. That page is not the
deviation register, and a decline of a MUST that is not in the register is not ratified (`documentation-§3`).

**Fix:** key `isEnabled` on the `disabled` hold and pass `isPerfHeld`. See 04 section 1.

### WG-94: the conformance suite never asks a feature verb under the `perf` hold *(new; derived from WG-93)*

**Section:** `slash-commands-§7`, *The conformance test*, step 7 (**MUST**).
**Where:** `tests/test_disabled.lua:478-505`.

Step 7 asks for one feature verb dispatched with the `perf` hold alone, expecting exactly
`Not available during a performance capture.`. The step-7 case stops at the disabled hold. The perf half is
asserted for the key binding only (`:570-578`), which is why WG-93 stayed green. The step also asks this suite to
assert `skin`'s one refusal line; `:493` leaves `skin` out, and `tests/test_skin_verb.lua:109` covers it elsewhere.

**Fix:** with WG-93, in the same change. See 04 section 1.

### WG-95: two test files have been carried as *Accepted* past three release runs *(new)*

**Section:** `performance-§10` and `automated-tests-§4` (**MUST**: an entry accepted across three consecutive release
runs is fixed, or becomes a tracked deviation with an ID and an owner); anti-pattern #53.
**Where:** `docs/automated-tests/RESULTS.md:152` and `:153`.

| File | Lines now | The record's own count |
|---|---|---|
| `tests/test_libka0s.lua` | 1144 | 4 of 4 release runs, "Still owed" |
| `tests/test_panel.lua` | 1140 | 3 of 3 release runs, "Still owed" |

The record says both are owed and the 2.2.0 release carried them again. The other three band files are in order:
`modules/Frame.lua` and `core/WhatGroup.lua` have a register row whose trigger (1450 lines, or CCN over 15) has not
fired, and `tests/test_testmode.lua` is at 1 of 3.

**Fix:** split both files by subject. See 04 section 2.

### WG-96: the Documentation map does not name `docs/pre-release-checklist/` *(new)*

**Section:** `documentation-§3`, *Documentation map* (**MUST**: every `.md` under `docs/` is covered; the frozen and
generated stores a repo has are named as directories, once each).
**Where:** `docs/ARCHITECTURE.md:358-359`.

The store arrived with the 2026-12-26 checklist and holds tracked `.md` files. The map names eight other stores and not
this one. `tests/test_docmap.lua` is green, so the gate does not see it.

**Fix:** add the directory to the sentence. See 04 section 3.

### WG-76: the hub is 437 lines *(carried)*

**Section:** `documentation-§3` (**SHOULD**: roughly 400 lines).
**Where:** `docs/ARCHITECTURE.md`.

It was 615 on 2026-12-08, and the spills to `skins.md`, `tooltips.md` and `frame.md` did most of the work. No
section is over the 60-line spill threshold, so the MUST half holds. About 25 of the lines are the register, which has to stay.

**Fix:** none is needed now. See 04 section 4.

## Info

### WG-77: four line numbers in the TOC's comments are stale *(reopened on new sites)*

**Section:** `toc-file-§5`. Its MUST (a load-bearing line's comment names what resolves) is met: each comment names the
right symbol and file. Only the line number is wrong. `documentation-§6` puts line numbers in code comments out of its own scope.

| Site | Cites | What is there | Where the symbol is |
|---|---|---|---|
| `WhatGroup.toc:78` | `core/DebugLogSetup.lua:162` | a stub's `OpenTimer` | `:177` |
| `WhatGroup.toc:100` | `settings/Panel.lua:332` | a comment | `:373-375` |
| `WhatGroup.toc:120` | `core\CoreSetup.lua:41` | a comment | `:45` |
| `WhatGroup.toc:129` | `settings/OptionsSetup.lua:383` | the end of a function | `:402` |

The kit's `test_toc_paths` gate checks that the path exists, not the line. The other five cites there are right.

**Fix:** drop the numbers and keep the symbol names. See 04 section 5.

---

## Recorded deviations: accepted, not re-filed

The register (`docs/ARCHITECTURE.md:412`) has ten rows. Each trigger was read against the tree. None has fired, and
no cited rule has changed in a way that makes a row unnecessary.

| Row | Trigger today |
|---|---|
| `performance-§12`, exemption not claimed (`:420`) | The countdown is still the one repeating timer, bounded by the open popup (`modules/Frame.lua:713`). |
| `localization-§1` (`:421`) | `locales/` holds `enUS.lua` alone. |
| `events-frames-taint-§8` (`:422`) | `GetSpellCooldown` is still the only trigger-set API. |
| `standalone-windows`, no mark on the footer Close (`:423`) | The footer still holds one button. |
| `standalone-windows`, bottom Close kept (`:424`) | No other control on the bottom edge. |
| `standalone-windows`, Escape proxy (`:425`) | The popup still parents a secure button. |
| `frame-layering-§1`/`-§4`, `DIALOG` and not toplevel (`:426`) | Still previewed from Settings. |
| `frame-layering-§4`, mouse-live residual (`:427`) | The popup is still protected; no lost-click report is open. |
| `layout-§1`/`automated-tests-§4`, two band files (`:428`) | 1392 and 1267 lines, max CCN 15. Not fired; `modules/Frame.lua` has 58 lines left. |
| `options-ui-§1`, route (b) (`:429`) | Route (a) is still a SHOULD, and #22 is closed as done. |

**Issues.** Only #2 is open (`state:triaged`, medium). The eleven `state:will-not-do` issues decline MAYs, optional
library modules or library gaps, except those behind the `performance-§12` row. None needs a register row it lacks.

## Coverage and review items (not deviations)

- **`docs/settings-panel.md` has no `## Fixed by design` section.** `documentation-§3` and `options-ui-§27` ask for it
  from v2.138.0. `options-ui-§25` starts coverage at the addon's first coverage bundle, and the playbook reads the register
  only from there. WhatGroup has none, so this and any uncovered element wait for `/dev-copilot:wow-settings`.
- **The panel review (options-ui-§31 to §35)** has not run either. The one row added since v2.138.0, *Tool window
  scale*, is complete: the library's label and tooltip, default 1 in both places, `docs/schema.md`, tests, a smoke row and live apply.
- **The console report seam** (`D:Report`, `docs/adoption-declines.md:22`) still reads *Awaiting the owner's
  decision*. The diagnostics report already goes through the library, and no other verb prints a report, so nothing is graded.

## Examined and not filed

- **"Missing" console, toolkit, dispatcher, harness or test framework.** Rechecked. Each is the vendored LibKa0s module
  behind a descriptor and a stub. The one unwired module, Perf, has its register row.
- **The disabled state.** Rechecked from the code, not from the earlier bundle (03 section C). WG-93 is about which
  line is printed, not about anything surviving.
- **The skin `OnLooksChanged` subscription** (`modules/FrameSkin.lua:156`) has no unregister. Its body gates at `:127`
  and `NS.StandUp` re-anchors (`core/WhatGroup.lua:505`), which is the one-way carve-out.
- **The settings page's Test notification button while disabled** prints the chat sample and builds no frame
  (`core/TestPreview.lua:135`). It is the player's own click on the setup surface, not a game event.
- **The popup's title, `WhatGroup - Group Info`**, separates with a dash where `standalone-windows` shows a middle dot. The
  MUST (no brand word) is met, and the view suffix is a MAY. The 2026-12-18 title run left it as it is.
- **Two next-frame `C_Timer.After(0, ...)` hops** (`settings/OptionsSetup.lua:361`, `:369`) finish the player's own
  panel open, which `slash-commands-§7` lists as setup.
- **Private art.** No authored file ships a copy of a catalog icon, and no control outside the settings panel draws a word, glyph or
  atlas where the catalog has a mark. The footer Close is the register's row.
