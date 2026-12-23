Delta: LibKa0s v1.140.0 -> v1.140.1

Item LN-RV2-WhatGroup of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`: the re-vendor that carries
LN-LK-02 (the load-time notice is the end line alone, Stepper 3). A non-interactive run: no adoption
interview, no GitHub issue filed. The announcer is adopted by four named addons only (Item Search,
TradeCraft, Loot History, Drop Watcher); this addon is not one of them.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.0/01_DELTA.md` line 1 states `v1.139.1 -> v1.140.0`; the provenance
line at the parent of the v1.140.0 re-vendor commit named v1.139.1. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.0 (MIT).

The last payload commit (the LN-RV re-vendor) left the line at v1.140.0. Before the copy,
`diff -rq --strip-trailing-cr` of both payloads against `git archive v1.140.0 LibKa0s testkit` showed
nothing but `Only in <extract>` lines for pruned files (payload-matches). Base: **v1.140.0**.

    git -C ../LibKa0s log --oneline v1.140.0..v1.140.1
    -> 7f201247 LN-LK-REC2: v1.140.1's release record (...)
       b5490300 LN-LK-REL2: v1.140.1
       3283712e LN-LK-02: the load-time notice is the end line alone (Stepper 3)
    git -C ../LibKa0s diff --stat v1.140.0 v1.140.1 -- LibKa0s testkit
    -> LibKa0s/Stepper.lua | 69 ++++------- (1 file, 21 insertions, 48 deletions)

The tag is local only (`v1.140.1`, commit `7f201247`; `git ls-remote --tags origin v1.140.1` prints
nothing).

## 3b. Actual version

The vendored minors before the copy were v1.140.0's (`Stepper.lua`: `local MAJOR, MINOR =
"LibKa0s-Stepper-1.0", 2`). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `Stepper.lua` | `MINOR = 2` | `MINOR = 3` |

Every other file is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the
v1.140.1 extract: empty. The prune (`lua tools/prune-icons.lua` from the tag) then cut the payload to
the declarations (see 3i). After the prune the only differences are `Only in <extract>` lines for
pruned files.

## 3e. Consumption

WhatGroup's own code looks up no Stepper major (`grep -rn Stepper core modules settings` finds nothing). `tests/loader.lua:47` loads `Stepper.lua` for the headless harness, and `tests/test_disabled.lua:74` reads its idle frame; no minor is pinned.

## 3f. Kit revision

81 at both tags; the testkit is byte-identical and the payloads move together.

## 3g. Contract delta

`docs/api/Stepper/version-3-docs.md` (and the new "Moving to version 3" section of
`version-2-docs.md`): a host's summary prints only its end line ("Indexing done: ..."), never the start
line; `ANNOUNCE_STRINGS.ANNOUNCE_START` and the private `__announceFlush`, `armFlush` and `startLine`
are deleted. The member list (`members-3.json`) is the same as version 2's. This addon registers no
announcer host and reads no `ANNOUNCE_STRINGS`, so nothing it hands over is affected. No `__Attach*`
site touches Stepper. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept; no `LibKa0s sounds:` line. The prune removed the undeclared icons, the sound files and the seven Forever files, as at v1.140.0. `tests/test_mediasetup.lua:148-174` reads `media/icons` against the declaration, unchanged by this tag. No suite pins Stepper 2 (`tests/test_libka0s.lua:53-80` asserts every file's minor is a positive integer, not a value), and no running-majors header names Stepper, so nothing needed re-pinning.
