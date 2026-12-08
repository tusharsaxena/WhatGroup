# 05 — Execution plan (2026-12-08)

The ordered steps that hand off to the remediation engagement. Each step names its deviation ID and the
design section in `04_TECHNICAL_DESIGN.md`. **Gate after every step:** `lua tests/run.lua`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0) and
`python3 -m unittest discover -s tools/seeds -p 'test_*.py'`.

**Owner instruction relayed for this run:** no step files a GitHub issue for an adoption decline.
Declines are collated in `docs/adoption-declines.md` (step 2.1) for the owner to review.

**Counts this plan carries:** these are the same as in `02_DEVIATIONS.md`.
- 10 roots and 11 including dependents.
- 1 Medium, 7 Low (8 with WG-92) and 2 Info.
- 7 MUST roots, or 8 including dependents.

## Sprint 1: the stand-down survivor (runtime)

- [ ] **1.1 (WG-92)** Add the step-4 case to `tests/test_disabled.lua`. It stubs `SkinNotice` → `"combat"`,
  arms the retry, runs `switchOff`, and asserts that `#mock.__timers() == 0` and that there are zero
  SavedVariables writes after the queue runs. Carry `-- red under: arming the notice retry with
  C_Timer.After`. Confirm it is **red** against today's `core/SkinSetup.lua:402` (04 §1).
- [ ] **1.2 (WG-85)** In `core/SkinSetup.lua`, replace `_G.C_Timer.After(NOTICE_RETRY, …)` and
  `noticeWaiting` with an AceTimer handle (`noticeTimer`), and cancel it in `NS.HideSkinPicker` next to
  `loginTimer`. Step 1.1 turns green (04 §1).
- [ ] **1.3 (WG-90)** In `tests/test_disabled.lua:304-306`, assert that each `mock.__fireUnconditional(...)`
  returns `>= 1`, per event, with a `-- red under:` comment. Prove it falsifiable by temporarily renaming
  `OnCombatStateChanged` and watching it go red, then restore the name.
- [ ] **1.4 (WG-85)** Update `docs/performance.md`'s sweep row for `NS.MaybeShowSkinNotice`: it now uses
  AceTimer and the stand-down cancels it. Update `docs/stand-down.md` to name the retry among what goes
  down. Regenerate `docs/test-cases.md` and the README `[tests]` badge in the same commit
  (documentation-§1 keep-in-sync).
- [ ] **1.5** Run the full gate, then commit (`WG-85/WG-90/WG-92: …`).

## Sprint 2: documentation (one sync commit)

- [ ] **2.1 (WG-91 and the owner instruction)** Create `docs/adoption-declines.md` with the table from 04
  §6:
  - Perf: pointer to its register row.
  - Bus #21, Item #13, Pool #14, #9, #10, #11.
  - Widgets #12, marked **superseded (adopted)**.
  - Sim, data only (#24 open).
  - Report seam (LibKa0s#79), awaiting a decision.

  Register the doc in `### Addon-specific`, and add a one-line pointer to it in root `CLAUDE.md`'s docs
  list. Do not edit or reopen the closed issues.
- [ ] **2.2 (WG-89)** Add the `known-limitations.md`, `taint.md` and `forever-probes.md` *Not applicable*
  rows to `### Conditional` (04 §4).
- [ ] **2.3 (WG-87)** Add the third *Named non-setting state* entry for `db.global.skinNotice`, and correct
  `docs/ARCHITECTURE.md:109`'s list of global keys (04 §3).
- [ ] **2.4 (WG-86)** Add a reason sentence after "Retail only." in `README.md:9`. Check the fact with the
  owner first, then run the README edit through the de-AI pass. Add the `### Clients` paragraph to the hub
  (04 §2).
- [ ] **2.5 (WG-88)** Fix `README.md:36` (`<key> +1`) and `README.md:62` (`/wg profile <name>` →
  `/wg profile name`). This goes in the same de-AI pass as 2.4.
- [ ] **2.6 (WG-77)** Correct `DEPENDENCIES.md:139-141` (Python hosts the seed tests),
  `DEPENDENCIES.md:40-42` (the opening count names Python 3), `Bindings.xml:2` (`modules/FrameBinding.lua`)
  and `DEPENDENCIES.md:253` (the shebang line, not `:1`) (04 §5).
- [ ] **2.7 (WG-76)** Spill `## Skins` → `docs/skins.md` and `## Tooltip placement` → `docs/tooltips.md`,
  and move the title-bar-marks prose into `docs/frame.md`. Leave one summary and one link each, split
  `:510` into bullets, and register the new docs (04 §7). Target about 430 lines.
- [ ] **2.8** Run `/dev-copilot:sync-docs`, which updates `CLAUDE.md`'s newest-snapshot line to
  `docs/audits/2026-12-08/`. Run the full gate, then commit (`WG-76/77/86/87/88/89/91: …`).

## Sprint 3: at the next release

- [ ] **3.1 (WG-48)** Write the release's full four-suite automated-test bundle at the release commit, and
  record the two band files' carry as 3 of 3 against their register row. Shorten the *Disposition* cells
  to the decision and the trigger (04 §8).
- [ ] **3.2** Decide the report-seam adoption (LibKa0s#79). Record a decline as a row in
  `docs/adoption-declines.md`, not as an issue.

## Done when

- `tests/test_disabled.lua` goes red if the retry is armed with `C_Timer.After`, or if any unconditional
  fire reaches no handler.
- `grep -n 'C_Timer.After(NOTICE_RETRY' core/SkinSetup.lua` is empty.
- `grep -rn skinNotice docs/ARCHITECTURE.md` names the owner and the writer.
- `### Conditional` carries 11 rows.
- `grep -nE '<[a-z]+>' README.md | grep -v '<br>'` is empty.
- `wc -l docs/ARCHITECTURE.md` is about 430 or fewer.
- `docs/adoption-declines.md` exists and is registered.
