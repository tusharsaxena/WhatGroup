Delta: LibKa0s v1.139.0 -> v1.139.1

Item FU-RV2-WhatGroup of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`: the re-vendor that carries
FU-LK-SBLOOP (the search box's re-fire loop, from the owner's Forever debug log of 2026-12-22) into this
addon. A non-interactive run: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-22-v1.139.0/01_DELTA.md` line 1 states `v1.138.0 -> v1.139.0`; the provenance
line at the parent of the v1.139.0 re-vendor (`53ddba9`) named v1.138.0. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.139.0 (MIT).

The last payload commit is `53ddba9` (FU-RV-WhatGroup: re-vendor LibKa0s v1.139.0), and its CLAUDE.md names
v1.139.0. Before the copy `diff -rq --strip-trailing-cr` against `git archive v1.139.0 LibKa0s testkit`
was clean apart from what the declarations prune. Base: **v1.139.0**.

    git -C ../LibKa0s log --oneline v1.139.0..v1.139.1
    -> b3686ebf FU-LK-REL2: v1.139.1's release record (...)
       a8a57746 FU-LK-REL2: v1.139.1
       e6dda225 FU-LK-SBLOOP: the search box never re-fires itself (WidgetsSearchBox 2)
    diff -rq <v1.139.0 extract> <v1.139.1 extract>   # LibKa0s and testkit
    -> LibKa0s/WidgetsSearchBox.lua differ          (nothing else)

The tag is local only (`v1.139.1`, tag object `eeb299d4`, commit `b3686ebf`; not pushed).

## 3b. Actual version

The vendored minors before the copy were v1.139.0's (WidgetsSearchBox 1). Line and bytes agreed.

## 3c. Per-file minor delta

| File | old | new |
|---|---|---|
| `WidgetsSearchBox.lua` | `SEARCH_MINOR = 1` | `SEARCH_MINOR = 2` |

Every other file in `LibKa0s.xml` and `LibKa0sForever.xml` is byte-identical. No cross-major skew.

## 3d. Diffs

After the copy, `diff -rq --strip-trailing-cr` of both payloads against the extract: empty. The prune kept the 16 declared icons (18 files), removed the 5824 undeclared icon files, the 362 sound files (no sounds line) and the 7 Forever-only files (forever no), as at v1.139.0; nothing tracked moved but `WidgetsSearchBox.lua`.

## 3e. Consumption

WhatGroup builds no library search box and looks up no surface that does (`grep -rnE 'W\.SearchBox|LibStub\("LibKa0s-IconBrowser' --exclude-dir=libs --exclude-dir=_kit`: nothing). Its test loader loads `libs/LibKa0s/WidgetsSearchBox.lua` by path (`tests/loader.lua:155`), and the file name did not change; the comment above it naming minor 1 records the version that file arrived at, not a pin.

## 3f. Kit revision

81 at both tags; the payloads move together.

## 3g. Contract delta

The Widgets API document for this version, *What changed at this version*: a change that is not typed
and carries the text the box already held is inert (a host's `SetText` of the same text it last handed
`onChange` no longer re-runs it). WhatGroup calls no `SetText` on a library search box. **Blockers: none.**

## 3h. Unrecorded tags

None: every tag the addon vendored has a bundle.

## 3i / 3j. Declarations and whole-folder tests

`LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept. No suite pins `WidgetsSearchBox` minor 1 or the Widgets API key
(`grep -rnE 'SEARCH_MINOR|WidgetsSearchBox|35\.4\.9\.19' --exclude-dir=libs --exclude-dir=_kit`).
