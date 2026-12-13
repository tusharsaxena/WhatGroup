Delta: LibKa0s v1.131.1 -> v1.132.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`, tag object `438b3a2b`, commit `0c70eaf4`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-13-issue-batch` and is pushed only at that run's finalize. The provenance line names v1.131.1, so this is a new re-vendor with a new bundle, not a refresh. The run is item RV-WG of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, on WhatGroup's `feat/2026-12-13-issue-batch`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner present: the run's brief has no interview (the executor decides adoption) and makes no GitHub writes, so every decline is recorded here and in `docs/adoption-declines.md`.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-10-v1.131.0`, line 1 `Delta: LibKa0s v1.130.1 -> v1.131.0`; its re-vendor commit `10dd8da`'s parent names v1.130.1. Result: ok, no base correction. Only this addon was checked; the other roster rows are other items' scope.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).`
- `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `a5485ee` ("RV-1311: re-vendor LibKa0s v1.131.1"), whose `CLAUDE.md` names v1.131.1. The two agree.
- `diff -rq --strip-trailing-cr <v1.131.1 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (the undeclared icons and the voice packs, both pruned by the declarations); `diff -rq <v1.131.1 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` gives ten commits: `173ca1e1` (LK-138), `a5e713a3` (LK-137), `b517dfd6` (LK-136), `3f6c5604` (LK-135), `8a432870` (LK-FP), `534096c5` (LK-TABS), `05ef2fc2` (LK-EUI), `af5e44a2` (LK-REV), `9371f3da` (v1.132.0), `0c70eaf4` (the release record). `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: 11 files changed, 1047 insertions(+), 29 deletions(-); nothing under `LibKa0s/media`.

## 3b/3c Per-file minors
Command: the spec's 3c loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml`. Seven rows differ; every other row prints the same constant:

| File | old | new |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | `EUI_MINOR = 5` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | `HEADER_MINOR = 5` |
| `WidgetsFramePick.lua` | (new) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | `TABS_MINOR = 19` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | `MASTER_MINOR = 3` |
| `Perf.lua` | `MINOR = 18` | `MINOR = 19` |
| `Sim.lua` | `MINOR = 8` | `MINOR = 9` |

One file is new (`WidgetsFramePick.lua`, after `WidgetsDragPlace.lua` in the XML); none was removed. 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.131.1 claim. No cross-major skew. CHANGELOG `## v1.132.0 — 2026-12-13`: "no major is new, and no `NEEDS_*` floor rises."

## 3d Diffs
Before the copy: the seven files above and `LibKa0s.xml` differ in content, `WidgetsFramePick.lua` is `Only in <extract>`, plus the undeclared icons and the voice packs under `media/sounds/callout`. No `Only in libs/LibKa0s` line. Kit: `framework.lua` and `README.md` differ, `real_name.lua` is `Only in <extract>/testkit`. Byte and content diffs agree. After `cp -r` of both payloads, `diff -r --strip-trailing-cr` and `diff -r` of both against the extract were empty (before the prune).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: Media (`core/MediaSetup.lua:50`), Launcher (`core/LauncherSetup.lua:42`), Compat (`core/Compat.lua:36`), Core (`core/CoreSetup.lua:46`), Lifecycle (`core/LifecycleSetup.lua:38`), Env (`core/EnvSetup.lua:41`), Sim (`core/TestPreview.lua:28`), Skin (`core/SkinSetup.lua:80`), DebugLog (`core/DebugLogSetup.lua:20`), Options (`settings/OptionsSetup.lua:17`), Widgets (`modules/FrameLayout.lua:63`, `:130`), Tooltip (`modules/Frame.lua:566`), Slash (`settings/Slash.lua:143`), Schema (`settings/SchemaSetup.lua:236`). Unchanged from the v1.131.0 bundle. Of the moved majors, Options, Widgets, Skin and Sim are consumed; Perf is declined (`docs/adoption-declines.md`, its first row).

## 3f Kit revision
`grep -n 'Kit.VERSION'`: 75 in the tag's `testkit/framework.lua:20`, 74 in `tests/_kit/framework.lua:20`. Both payloads move together (copied whole), so the pairing rule holds by construction. Revision 75 adds `real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`), loaded by `framework.lua` itself and published by `Kit.expose`; no new kit suite to declare.

## 3g Contract delta
- **Options** (OptionsTabs 19, OptionsComposeMaster 3). OptionsTabs adds an opt-in `muted` tab field; WhatGroup passes none, so its strips render as before. OptionsComposeMaster 3 rewords `LOCK_PREVIEW_TIP`, read only under `lockIsPreview`; `grep -rn 'lockIsPreview\|placeholder content' settings modules core tests docs/smoke-tests.md` finds no host use and no pinned sentence. Delivered, no re-pin.
- **Widgets** (WidgetsHeader 5, WidgetsFramePick 1). The popup's marks are `W.HeaderButtons` (`modules/FrameLayout.lua:64`); minor 5 adds `spec.minimize` and `W.Fold`, both opt-in, and WhatGroup passes no `minimize`, so the strip lays lock, settings and close as before. `WidgetsFramePick.lua` is additive. `tests/loader.lua` lists every library file by name in XML order (`tests/test_harness.lua` checks the list against `LibKa0s.xml`), so it gains `WidgetsFramePick.lua` after `WidgetsDragPlace.lua` in the re-vendor commit. No suite stubs the Widgets table by name.
- **Skin** (SkinEUI 5): affects only `S.Checkbox(cb, { borderInset / hover })` under the `eui` source; WhatGroup passes neither key.
- **Sim** (Sim 9): lib-level `SAMPLE_YOU`, `SampleYou`, `SampleYouAs`; `Sim.Sample("retail")`, the one member read (`core/TestPreview.lua:28`), is unchanged. No suite stubs the Sim table.
- **Perf** (Perf 19): declined; no suite counts context lines or matches a `who:` line (`grep -rnE 'who:|client:' tests --include='*.lua' | grep -v _kit` matches only a comment in `tests/test_lifecycle.lua:156`).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: empty.
- No suite pins a moved minor or `KIT_VERSION` (`tests/test_harness.lua` asserts only that `T.KIT_VERSION` is a positive number).

**Blockers:** none.

## 3h Unrecorded vendored tags
The spec's listing (horizon `2026-08-25`) prints `v1.131.1`: vendored in `a5485ee` with no bundle. Span bundle written beside this one: `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`.

## 3i Icon declaration
`grep -n 'LibKa0s icons:' CLAUDE.md` -> `53:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high.` The next non-blank line under the provenance line; kept unchanged. `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s/media` is empty, and the only new library-drawn names in the range (`minimise`, `expand`) are drawn only for a host that passes `spec.minimize`, which WhatGroup does not. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line, so the prune removes every voice pack, as before (`prune-icons: .: sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`). After the prune `git status --short libs/LibKa0s/media` is empty: the shipped subset did not change.

## 3j Tests that assume the whole icon folder
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: unchanged from the v1.131.0 bundle (`tests/test_mediasetup.lua` reads `Media.ICONS` as a name set and lists the declared folder). No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: empty. Nothing to remove.

## Test and doc pins
Doc lines that state the bundled version as current: `CLAUDE.md:52` only; it rolls. `README.md` carries no provenance line, so the credits are untouched (no icon set added or removed).
