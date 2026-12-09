Delta: LibKa0s v1.130.0 -> v1.130.1

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit tools` (tag object `871239e8`, commit `0fb3ee3e`; `git -C ../LibKa0s ls-remote --tags origin v1.130.1` prints the tag, so it is pushed and this is not a refresh). Run on `feat/2026-12-10-side-findings`: Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive, with the run's agent deciding the interview on the owner's behalf. The run makes no GitHub writes: anything a step would file is recorded in this bundle.

## Step 0 pre-flight

Run for this addon: newest single-tag bundle `docs/revendor/2026-12-09-v1.130.0`, line 1 `Delta: LibKa0s v1.129.0 -> v1.130.0`; the provenance line before its re-vendor commit `8f743f3` named v1.129.0 (`git show 8f743f3^:CLAUDE.md`): `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.0 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `8f743f3`, whose `CLAUDE.md` names v1.130.0. They agree. `git log --format='%h %s' 8f743f3..HEAD -- CLAUDE.md` lists `6f93294` (a docs sync), which does not move the line.
- Payload check: `git -C ../LibKa0s archive v1.130.0 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr` differs only by `Only in <extract>` lines under `media/icons` and `media/sounds` (the last prune), and the kit matches: the payload is v1.130.0.
- Range: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` is 3 commits (`67f4cb8f` kit revision 74, `8fbfb952` v1.130.1, `0fb3ee3e` release record). `git -C ../LibKa0s diff --stat v1.130.0 v1.130.1` touches no file under `LibKa0s/`; under `testkit/` it changes `README.md`, `framework.lua` and `run-automated-tests.sh`.

## 3b/3c Per-file minors (old = this addon, new = v1.130.1)

Claimed (v1.130.0) and actual minors agree. The 3c loop over the tag's `LibKa0s.xml` (113 Lua files), printing only rows whose old and new constant differ, prints nothing. No file moved, no file is new, no file is behind, no cross-major skew, no `NEEDS_*` floor rises. The tag's CHANGELOG v1.130.1 block agrees: "every file at its v1.130.0 minor, and the test kit at revision **74**".

## 3d Diffs

- `diff -r --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and `diff -r <extract>/LibKa0s libs/LibKa0s`: only the `Only in <extract>/LibKa0s/media/icons` and `media/sounds` lines for what the declaration leaves out. Content and bytes are clean; the library payload is already the tag's.
- `diff -r --strip-trailing-cr <extract>/testkit tests/_kit` and the byte diff: `README.md`, `framework.lua`, `run-automated-tests.sh` differ. No `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: unchanged from the v1.130.0 bundle. Sim (`core/TestPreview.lua:28`), Lifecycle (`core/LifecycleSetup.lua:38`), Launcher (`core/LauncherSetup.lua:42`), Media (`core/MediaSetup.lua:50`), Skin (`core/SkinSetup.lua:80`), Compat (`core/Compat.lua:36`), Core (`core/CoreSetup.lua:46`), DebugLog (`core/DebugLogSetup.lua:20`), Env (`core/EnvSetup.lua:41`), Widgets (`modules/FrameLayout.lua:63`, `:130`), Tooltip (`modules/Frame.lua:566`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/SchemaSetup.lua:236`), Slash (`settings/Slash.lua:143`). No major moved, so none is both moved and consumed.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 73 -> 74. Both payloads are copied whole in one commit, so the pairing rule is satisfied by construction. No suite pins the kit revision: `tests/test_harness.lua:23-24` asserts only that `T.KIT_VERSION` is a positive number.

## 3g Contract delta

No LibStub minor moved, so there is no library contract to read. The kit is the one thing that moved: `docs/api/testkit/version-73-docs.md` -> `version-74-docs.md` at the tag. Revision 74 changes `run-automated-tests.sh` alone: the perf suite counts and tables a scenario row with five fields and an integer second field, as before, or with more than five fields when every field from the third on is a number; "A five-column table renders byte for byte as it did through revision 73" (version-74 page, *What changed*). This addon's `tests/perf.lua` prints five columns (`docs/automated-tests/RESULTS.md:88`, `scenario | iters | ms/iter | api/iter | bytes/iter`), so its manifest count and Perf table are unchanged. No public kit member moves, no kit suite is added or renamed.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit`: no host-supplied member.

### Blockers

None.

## 3h Unrecorded vendored tags

The audit's listing (horizon `2026-08-25`, payload walk plus provenance rolls; 79 vendored tags) against the store's recorded tags prints nothing. No span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> `53:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high.`, the next non-blank line after the provenance line, which ends its own line. Kept as written: v1.130.1 adds no library-drawn icon and the host draws nothing new. As before, hand lists have drifted (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), and the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds `tests/test_mediasetup.lua:132`, `:145`, `:171-180`, `:193`, `:265`: the declared-subset checks the v1.75.0-era re-vendor narrowed, unchanged and green against the same pruned folder at v1.130.0. Not a blocker.

## README provenance line, dead stub mirrors

`README.md` carries no provenance line (`grep -n 'Bundles' README.md` is empty). `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty.
