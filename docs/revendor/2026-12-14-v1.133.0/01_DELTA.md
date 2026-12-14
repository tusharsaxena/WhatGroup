Delta: LibKa0s v1.132.0 -> v1.133.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`, tag object `3607ab4c`, commit `07813e50`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-13-issue-batch` and is pushed only at that run's finalize. The run is item RV133-WG of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (M6, `M6_MINIMIZE_ROLLOUT.md`), on WhatGroup's `feat/2026-12-13-issue-batch`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-13-v1.132.0`, line 1 `Delta: LibKa0s v1.131.1 -> v1.132.0`; its re-vendor commit `ba3dcf6` names v1.132.0. Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `ba3dcf6` ("RV-WG: re-vendor LibKa0s v1.132.0 (kit revision 75)"). The two agree.
- `diff -rq --strip-trailing-cr <v1.132.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and the voice packs); `diff -rq <v1.132.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` gives four commits, all LK-139: `183b1cdf` (characterization), `cd765532` (the fold), `39231f1e` (v1.133.0), `07813e50` (the release record). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools`: 1 file changed (`LibKa0s/DebugLogWindow.lua`), 93 insertions(+), 10 deletions(-).

## 3b/3c Per-file minors
One row differs: `DebugLogWindow.lua` `WINDOW_MINOR = 5` -> `6` (`LibKa0s-DebugLog-1.0` key 24.17.2.6). No file added or removed, no major new, no `NEEDS_*` floor raised (CHANGELOG `## v1.133.0 — 2026-12-14`). 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.132.0 claim.

## 3d Diffs
Before the copy: `DebugLogWindow.lua` differs, plus the undeclared icons and voice packs. No `Only in libs/LibKa0s` line. Kit: identical. After `cp -r` of both payloads, `diff -r --strip-trailing-cr` of both against the extract was empty (before the prune).

## 3e Consumption map
Unchanged from the v1.132.0 bundle. DebugLog is consumed (`core/DebugLogSetup.lua:20`): the console this addon opens with `/wg debug` is the moved surface.

## 3f Kit revision
`Kit.VERSION = 75` in both; unchanged. Pairing rule holds by construction.

## 3g Contract delta
- **DebugLog** (DebugLogWindow 6, LK-139): the console's title bar passes `HeaderButtons` the stock `spec.minimize`, so it reads Copy | Clear | minimize | settings | close, and one `W.Fold` folds it to its title bar for the session. Nothing to adopt: every console carries it from the copy on.
- Known consumer re-pins (CHANGELOG): `titleBarOffsets` (Clear -54 -> -78, Copy -78 -> -102), the console's title-bar order or minimum width, `MODULES.DebugLogWindow` 5 -> 6. `grep -rnE 'titleBarOffsets|DebugLogWindow|WINDOW_MINOR|minWidth' tests --include='*.lua' | grep -v _kit` finds only the loader's file list (`tests/loader.lua:156`) and no pin. No re-pin needed.
- **Blocker:** the mark draws `minimise` (expanded) and `expand` (folded) through this addon's `Media.Icon`, and the prune keeps only declared icons, so without a declaration change the mark draws blank. Fixed in the re-vendor commit (3i).

## 3h Unrecorded vendored tags
None: every vendored tag since the horizon has a bundle.

## 3i Icon declaration
`LibKa0s icons:` (CLAUDE.md:53) gains `expand` and `minimise` (16 names). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s/media` is empty; both files already ship in the catalog (Open Iconic, the set already credited). The prune printed `16 icon(s) declared; kept 18 file(s), removed 5824` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`; `git status --short libs/LibKa0s/media` shows only `expand.tga` and `minimise.tga` added. `tests/test_mediasetup.lua`'s draw set follows; `tests/prose_waivers.lua` waives the catalog spelling in `CLAUDE.md` and `tests/test_mediasetup.lua`.

## 3j Tests that assume the whole icon folder
Unchanged; no blocker.

## Test and doc pins
`CLAUDE.md:52` rolls. The icon count ("fourteen") in `docs/ARCHITECTURE.md` and `docs/module-map.md` becomes sixteen; the README credits name the minimize and expand marks.
