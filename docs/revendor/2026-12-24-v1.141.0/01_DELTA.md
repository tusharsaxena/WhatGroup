Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks run `feat/2026-12-24-pre-release-remediation`: a non-interactive
re-vendor. The owner pre-approved the command's own recommendations; no GitHub issue filed (a decline
is a row in `docs/adoption-declines.md`, per this addon's CLAUDE.md).

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`; the provenance
line at the parent of the v1.140.1 re-vendor commit (`b6c7624^`) named v1.140.0. Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 56: Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).
    git log -1 --format=%H -- libs/LibKa0s tests/_kit   -> b6c7624 (line at that commit: v1.140.1)

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against `git archive v1.140.1 LibKa0s
testkit` showed nothing but `Only in <extract>` lines for the pruned icons, sounds and Forever files
(payload-matches). Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC: v1.141.0's release record
       e26471e9 LK-TOY-REL: v1.141.0
       efb3c099 LK-TOY-1: ForeverDB.IsToy (ForeverDB 11), with the world-to-map peel (ForeverDBSpots 1)
       df4c0da9 Merge branch 'feat/2026-12-23-load-notices' (v1.140.0, v1.140.1)
    git -C ../LibKa0s diff --stat v1.140.1 v1.141.0 -- LibKa0s testkit
    -> LibKa0s/ForeverDB.lua | 313 +-, LibKa0s/ForeverDBSpots.lua | 324 + (new),
       LibKa0s/LibKa0sForever.xml | 1 +   (3 files, 356 insertions, 282 deletions)

The tag is pushed (`git ls-remote --tags origin v1.141.0` -> `10822a12`; commit `93ce128f`).

## 3b. Actual version

The vendored minors before the copy were v1.140.1's for every file this addon ships. Line and bytes
agreed.

## 3c. Per-file minor delta

Over the tag's `LibKa0s.xml` file list: no file changed its minor. The only moved files load through
`LibKa0sForever.xml`, which this addon prunes:

| File | old | new |
|---|---|---|
| `ForeverDB.lua` (Forever-only, pruned) | `MINOR = 10` | `MINOR = 11` |
| `ForeverDBSpots.lua` (Forever-only, new, pruned) | absent | `SPOTS_MINOR = 1` |

No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` and `diff -rq` of both payloads
against the v1.141.0 extract: empty. The prune (`lua tools/prune-icons.lua .` from the tag) then cut
the payload to the declarations (3i, 3k). After the prune `git status` shows no change under `libs/`
or `tests/_kit/`: the shipped payload is byte-identical to v1.140.1's.

## 3e. Consumption

Unchanged. No addon file outside `libs/` and `tests/` looks up `LibKa0s-ForeverDB-1.0`.

## 3f. Kit revision

81 at both tags; the testkit is byte-identical and the payloads move together.

## 3g. Contract delta

The only moved major is ForeverDB (10 -> 11, `IsToy` added, the world-to-map spot code peeled into
`ForeverDBSpots.lua`). This addon consumes no ForeverDB and prunes it. No `__Attach*` site is touched.
**Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Icon declaration and whole-folder tests

`LibKa0s icons:` (16 names) kept unchanged; no `LibKa0s sounds:` line. The prune removed the undeclared
icons and the sound files (sounds: 362 removed) as at v1.140.1. `tests/test_mediasetup.lua` reads
`media/icons` against the declaration, unchanged by this tag.

## 3k. Forever declaration

`LibKa0s forever: no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside `libs/` and `_kit/`
finds only comments and the disabled-latch test's absent-library probe (`tests/test_disabled.lua:72`).
The prune removed the eight files of the tag's list (`ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`,
`RecipesForever.lua`). `WhatGroup.toc` names `libs\LibKa0s\LibKa0s.xml` only, unchanged.
