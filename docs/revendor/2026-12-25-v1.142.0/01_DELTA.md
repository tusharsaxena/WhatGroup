Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks run `feat/2026-12-25-pre-release-remediation-2`: a
non-interactive, payload-only re-vendor. The owner pre-approved the pre-release check's remediations.
No new surface is adopted in this run, and no GitHub issue is filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`; the provenance
line before the v1.141.0 re-vendor named v1.140.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 56: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against `git archive v1.141.0 LibKa0s
testkit` showed only `Only in <extract>` lines for the pruned icons, sounds and the eight Forever
files (payload-matches). Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, PIL-COV-LK (settings coverage report) and PIL-BLD-LK (the build, review fixes,
       release records); tip 5c3c73b7 "PIL-BLD-LK: v1.142.0 release gate line"
    git -C ../LibKa0s diff --stat v1.141.0 v1.142.0 -- LibKa0s testkit
    -> LibKa0s/Callout.lua 53, CalloutSettings.lua 22, Feed.lua 8, FeedInput.lua 12, FeedModel.lua 7,
       Toast.lua 59, WaypointArrow.lua 25, WaypointArrowSettings.lua 17
       (8 files, 177 insertions, 26 deletions); testkit unchanged

The tag is pushed (`git ls-remote --tags origin v1.142.0` -> `fbbd6953`; commit `5c3c73b7`).

## 3b. Actual version

The vendored minors before the copy were v1.141.0's for every shipped file. Line and bytes agreed.

## 3c. Per-file minor delta

Over the tag's `LibKa0s.xml` file list, the files whose minor moved:

| File | old | new |
|---|---|---|
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |

No cross-major skew: the payload was copied whole.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads
against the v1.142.0 extract: empty. The prune then cut the payload to the declarations (3i, 3k).
After the prune `git status` shows only the eight files above changed under `libs/`, and nothing
under `tests/_kit/`.

## 3e. Consumption

Unchanged: Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Sim, Widgets (plus the
Options/Schema seams under `settings/`). No addon file outside `libs/` and `tests/` looks up
`LibKa0s-Callout-1.0`, `LibKa0s-Toast-1.0`, `LibKa0s-Feed-1.0` or `LibKa0s-WaypointArrow-1.0`
(`grep -rnE 'LibKa0s-(Callout|Toast|Feed|WaypointArrow)' --include='*.lua' --include='*.toc' .`
outside `libs/` and `tests/_kit/`: nothing).

## 3f. Kit revision

81 at both tags; the testkit is byte-identical and the payloads move together.

## 3g. Contract delta

Every moved major (Callout, Toast, Feed, WaypointArrow) is one this addon does not consume, and
`grep -rn '__Attach' --exclude-dir=libs --exclude-dir=_kit` finds no host-supplied member.
**Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Icon declaration and whole-folder tests

`LibKa0s icons:` (16 names) kept unchanged; no `LibKa0s sounds:` line. The prune (the tag's
`tools/prune-icons.lua`) removed the undeclared icons and all 362 sound files, as at v1.141.0; a
second run reports `kept 18 file(s), removed 0`. `tests/test_mediasetup.lua` reads `media/icons`
against the declaration, unchanged by this tag. README credits unchanged (Open Iconic only).

## 3k. Forever declaration

`LibKa0s forever: no.` kept. The prune removed the eight files of the tag's list (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`,
`LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`). `WhatGroup.toc` names
`libs\LibKa0s\LibKa0s.xml` only, unchanged.
