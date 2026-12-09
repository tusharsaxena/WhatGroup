Delta: LibKa0s v1.129.0 -> v1.130.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit tools` (tag object `aef8b29e`, commit `b59690cd`; `git -C ../LibKa0s ls-remote --tags origin v1.130.0` prints the tag, so it is pushed and this is not a refresh). Run under Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/` (P4 follow-up, the LibKa0s v1.130.0 re-vendor): Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The run lead's rulings decide the interview: adopt every candidate that run's `GAPS.md` names for WhatGroup in a consumer list, plus any candidate whose value clearly beats its cost, and decline the rest with a reason here. The run makes no GitHub writes: a decline is recorded in this bundle and in `docs/adoption-declines.md`, and a follow-up worth tracking is a row in the run's `plan-data/side-findings/WhatGroup.md`.

## Step 0 pre-flight

Run for this addon: newest single-tag bundle `docs/revendor/2026-12-08-v1.129.0`, line 1 `Delta: LibKa0s v1.124.1 -> v1.129.0`; the provenance line before its re-vendor commit `1af7ec6` named v1.124.1 (`git show 1af7ec6^:CLAUDE.md`): `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `1af7ec6`, whose `CLAUDE.md` names v1.129.0. They agree; `git log --format='%h %s' 1af7ec6..HEAD -- CLAUDE.md` lists no roll since.
- Payload check: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr` differs only by `Only in <extract>` lines under `media/icons` and `media/sounds` (the last prune): the payload is v1.129.0.
- Range: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0` is 26 commits (the v1.129.0 close-out, LG-01 to LG-13 and the LG-REL release commits). `git -C ../LibKa0s diff --stat v1.129.0 v1.130.0 -- LibKa0s testkit`: 18 files changed, 506 insertions, 82 deletions.

## 3b/3c Per-file minors (old = this addon, new = v1.130.0)

Claimed (v1.129.0) and actual minors agree. The 3c loop over the tag's `LibKa0s.xml` prints these moves and no new file:

```
Callout.lua               7 -> 8     Options.lua               40 -> 41
OptionsWidgets.lua        47 -> 48   OptionsFlow.lua           3 -> 4
OptionsHeader.lua         1 -> 2     OptionsCompose.lua        21 -> 22
OptionsComposeMaster.lua  1 -> 2     Sim.lua                   7 -> 8
SimPanel.lua              12 -> 13   SimPanelRender.lua        5 -> 6
WaypointArrow.lua         3 -> 4
```

Version keys per the tag's CHANGELOG v1.130.0 *Versions in this block* line: Options `41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2`, Sim `8.3.13.6`, Callout `8.1.1.7`, WaypointArrow `4.3`. `Schema.lua` and `SimTimeline.lua` change in comments only, so their minors stay. No file is behind; no cross-major skew. No `NEEDS_*` floor rises.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the thirteen changed files above plus `Schema.lua` and `SimTimeline.lua`, and the undeclared icons and callout sounds the last prune removed. `<extract>/testkit` against `tests/_kit`: `README.md`, `framework.lua`, `prose_lists.lua`, `prose_selftests.lua`, `secrets.lua`. No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: DebugLog (`core/DebugLogSetup.lua:20`), Media (`core/MediaSetup.lua:50`), Skin (`core/SkinSetup.lua:80`), Sim (`core/TestPreview.lua:28`), Lifecycle (`core/LifecycleSetup.lua:38`), Launcher (`core/LauncherSetup.lua:42`), Compat (`core/Compat.lua:36`), Env (`core/EnvSetup.lua:41`), Core (`core/CoreSetup.lua:46`), Widgets (`modules/FrameLayout.lua:63`, `:125`), Tooltip (`modules/Frame.lua:566`), Options (`settings/OptionsSetup.lua:17`), Slash (`settings/Slash.lua:143`), Schema (`settings/SchemaSetup.lua:236`). Moved and consumed: **Options** and **Sim**. Sim is read for `Sim.Sample("retail")` alone (the sample leader, `core/TestPreview.lua:27-34`); no simulator instance, no step panel. Callout and WaypointArrow moved and are not consumed (class C, settled as before).

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 72 -> 73. Both payloads are copied whole in one commit, so the pairing rule is satisfied by construction. No suite pins the kit revision (`tests/test_harness.lua:24` asserts only a positive integer) and no suite pins a `MODULES` minor (`tests/test_libka0s.lua:53` asserts positive integers).

## 3g Contract delta

Read for the consumed moved majors, in the CHANGELOG v1.130.0 block and the API documents `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md` -> `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` and `docs/api/Sim/version-7.3.12.5-docs.md` -> `version-8.3.13.6-docs.md`, plus `docs/api/testkit/version-73-docs.md`:

- **OptionsComposeMaster 2** (LG-03): the composed *Test mode* row now declares `default = false`. This addon already passes `defaults.testMode = false` (`settings/Panel.lua:182-184`), which the composer applies after the literal, so the emitted row is byte-identical; `tests/test_testmode.lua:200` asserts the default and `:476` that Reset all settings ends the mode. The bound set (`modules/Frame.lua:1079-1088`) takes a value: `set(false)` while off calls `endTestMode`, which prints only when it ended something. Class A.
- **OptionsFlow 4** (LG-09): the one sentence that tightened. A drawn row with no `subgroup` after a subsection in the same group is now reported through `geterrorhandler`. Read against `settings/Schema.lua`: every rendered *Notifications* row carries a subgroup (`:159`, `:197`-`:265`, `:278`-`:317`), the *Appearance* rows are `skipRender` (`:340`-`:405`), and the composed Master controls rows carry no subgroup at all. No row is reported; not a blocker.
- **OptionsCompose 22** (LG-04, LG-05): `needs` is opt-in and `MasterControls` shadows it; the reworded skin tooltips belong to `FontGroup` and `BarGroup`, which this addon does not compose. No row here changes.
- **Options 41** (LG-07): `O.RefuseInCombat` is a new public member. It is a candidate for the host's own reset popup (Step 5). It is also a **new member on the live surface**, so the library-absent Options stub must carry it (below).
- **OptionsHeader 2**, **OptionsWidgets 48**: opt-in descriptor/argument fields; no host call moves.
- **Sim 8 / SimPanel 13 / SimPanelRender 6** (LG-02) and the in-place Sim 7.3.12.5 correction (LG-01): `panel.close = "session"` is opt-in and the host contract is about the simulator, which this addon does not run. `Sim.Sample` does not move.
- **Kit 73** (LG-12, LG-13): `Kit.expose` now publishes `SECRET_ERROR`, `secret`, `isSecret`, `reveal`, `installSecretValue` and `installSecretType`, each only where the runner left the key nil, so `tests/run.lua:117-121`'s own three keys still win; `installSecretValue()` with no argument is unchanged. The prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`; it only skips more, and `tests/prose_waivers.lua` carries no `skipDirs`.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit`: no host-supplied member.

### Blockers

- **The Options helpers stub lacks `RefuseInCombat`.** `tests/test_surface_parity.lua` holds `settings/OptionsSetup.lua`'s library-absent stub to the live instance's public surface (`Kit.assertSurfaceParity`), and Options minor 41 adds `O.RefuseInCombat` (`LibKa0s/Options.lua:549` at the tag; Options 41 page, the public instance table). Fixed in the re-vendor commit: the stub answers `false`, the live member's answer when no combat lock is up, and a library-absent load has no lock (there is no page to cover).

No contract blocker needs a decision, so the copy goes ahead.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 53, directly under the provenance line, kept as written (14 names: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high). No `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is unchanged from v1.129.0 (`diff` of the section between the two tags is empty), and no candidate adopted here draws a new catalog name. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua:132` and `:265` read the `Media.ICONS` name list (no file open); `:145`, `:171` and `:193` open or list only the shipped, declared folder. No change owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`; then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract were empty, before the prune. Nothing was deleted inside `libs/` or `tests/_kit/` by hand.
- Provenance line rolled to v1.130.0 at `CLAUDE.md:52`; the icons line under it (`:53`) is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed the undeclared icon files and the 362 callout sound files the copy restored; a second run printed `14 icon(s) declared; kept 16 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. All 14 declared names are Open Iconic. README credits unchanged.
- `tests/loader.lua`'s `LIBKA0S` list is unchanged: the tag adds no file to `LibKa0s.xml`.

### Blocker the gate found (fixed in the re-vendor commit)

The first gate after the copy was 1175 passed, 1 failed: `tests/test_surface_parity.lua`, *the Options helpers stub carries the whole live surface*, `RefuseInCombat is missing (live: function)`, the 3g blocker above. `settings/OptionsSetup.lua`'s library-absent stub gains `H.RefuseInCombat = function() return false end` with its reason.

### Docs naming the bundled version as current

None outside the provenance line: `grep -rn 'v1\.129\.0' --include='*.md' .`, frozen bundles excluded, finds only history (the v1.129.0 adoptions in `docs/performance.md`, `docs/stand-down.md` and `docs/adoption-declines.md`, each naming the release a feature arrived in).

### Gate

`ka0s-bounded luacheck .` 0 warnings / 0 errors in 79 files; `ka0s-bounded lua tests/run.lua` 1176 passed, 0 failed, 1 skipped (1177); Retail-only, so no Forever run. The kit's new prose self-test moves `test_prose.lua` from 15 to 16 cases: `docs/test-cases.md` regenerated (1176) and the README `Tests` badge moved 1175 -> 1176. Largest own file `modules/Frame.lua`, 1320 lines.
