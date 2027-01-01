# 02 - Deviations (2026-12-31)

**Standard:** v2.154.0. **ID prefix:** `WG-`. New: WG-97. Carried: WG-76.

**Verdict: minor deviations.** Nothing a player can reach.

Grades are by impact, not rule strength. A doc-only gap is Low even when the rule is a MUST.

| Basis | High | Medium | Low | Info | Total | MUST failures |
|---|---|---|---|---|---|---|
| Roots only (the headline) | 0 | 0 | 2 | 0 | **2** | 1 (WG-97) |
| With `derived from` dependents | 0 | 0 | 2 | 0 | **2** | 1 |

There are no dependents this time. The register's 11 rows are counted in neither number.

## Low

### WG-97: two sentences in the hub no longer match the tree *(new)*

**Section:** `documentation-§5` (**MUST**: the doc set is kept in sync with the code).

| Where | Says | The tree |
|---|---|---|
| `docs/ARCHITECTURE.md:359` | "The kit's prose gate skips the last three by name from kit revision 73." | The last three stores in that sentence are now `docs/debug-coverage/`, `docs/pre-release-checklist/` and `docs/settings-rework/`. The gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` (`tests/_kit/prose_lists.lua:88`). |
| `docs/ARCHITECTURE.md:439` | `core/WhatGroup.lua` at 1284 lines, "Measured 2026-12-31" | 1280 |

The first went wrong when newer stores were inserted into the list; WG-96's own fix was one of the insertions. It matters a little:
two of the three stores it now names are read by the gate, so an author who trusts it can turn the suite red. The second
count was not taken again after the last change to that file, `9705b81`, on the same day.

**Fix:** name the three stores, and write 1280. See 04 section 1.

### WG-76: the hub is 439 lines *(carried)*

**Section:** `documentation-§3` (**SHOULD**: roughly 400 lines).
**Where:** `docs/ARCHITECTURE.md`.

It was 437 yesterday. No section is over the spill threshold, so the MUST half holds. The owner answered *leave* on
2026-12-31, so it is recorded and not asked again.

**Fix:** none now. See 04 section 2.

---

## Recorded deviations: accepted, not re-filed

The register (`docs/ARCHITECTURE.md` -> `## Documented deviations`) has 11 rows. Each trigger was read against the tree and
none has fired.

| Row | Trigger today |
|---|---|
| `performance-§12`, exemption not claimed | The countdown is still the one repeating timer, bounded by the open popup. |
| `localization-§1` | `locales/` holds `enUS.lua` alone. |
| `events-frames-taint-§8` | `GetSpellCooldown` is still the only trigger-set API. |
| `standalone-windows`, no mark on the footer Close | The footer still holds one button. |
| `standalone-windows`, bottom Close kept | No other control on the bottom edge. |
| `standalone-windows`, Escape proxy | The popup still parents a secure button. |
| `frame-layering-§1`/`-§4`, `DIALOG` and not toplevel | Still previewed from Settings. |
| `frame-layering-§4`, mouse-live residual | The popup is still protected; no lost-click report is open. |
| `layout-§1`/`automated-tests-§4`, two band files | 1413 and 1280 lines, highest CCN 15. The trigger is 1450 lines, so `modules/Frame.lua` has 37 left. |
| `options-ui-§1`, route (b) | Route (a) is still a SHOULD. |
| `options-ui-§29`, two offline ceilings (new, 2026-12-31) | `tests/perf.lua` is green: 15 checks, 0 over. |

**Issues.** Only #2 is open (`state:triaged`, medium). The eleven `state:will-not-do` issues need no register row they lack.

## Examined and not filed

- **"Missing" LibKa0s modules.** Rechecked. Each is the vendored module behind a descriptor and a stub. Perf has its register row.
- **The disabled state.** Rechecked from the code and the suite, not from the earlier bundle (03 section C).
- **The save box** (`standalone-windows`, #151). No authored file creates a text box. Not applicable.
- **Private art.** No authored file ships a copy of a catalog icon, and no control outside the settings panel draws a word, glyph or
  atlas where the catalog has a mark. The footer Close is the register's row.
- **The skin `OnLooksChanged` subscription** (`modules/FrameSkin.lua:156`) has no unregister. Its body returns while stood down (`:127`).
- **The popup's title** (`modules/FrameSkin.lua:79`) separates with a dash where `standalone-windows` shows a middle dot. The MUST (no
  brand word) is met, and the view suffix is a MAY.
- **The automated-test record** was measured at `8234a8e`, 52 commits back. The checkpoint is the release, so it is not stale. A sighted
  run today crosses nothing.
- **`tests/test_testmode.lua`** is 1169 lines, against 1111 in `docs/automated-tests/RESULTS.md:154`. That row is at 1 of 3
  release runs and says to look again at 1300, or to split the file by verb the next time test-mode cases are added. The
  raid sample (`2765128`) added some, so the next release run should answer it. No MUST fails.
- **The re-vendor record** `docs/revendor/2026-12-31-v1.152.0/` gives the tag's commit as `91c9a84`; the tag is now at
  `dab58d1`. The two trees have the same library and test kit, so the vendored copy is right.
- **The console report seam** (`docs/adoption-declines.md:22`) still reads *Awaiting the owner's decision*. The diagnostics report
  already goes through the library, so nothing is graded.
