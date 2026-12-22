Delta: LibKa0s v1.138.0 -> v1.139.0

The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools`, commit `d4f23162`. The tag is **local only**: it was cut on LibKa0s's `feat/2026-12-22-ir-followups` and is pushed only at that run's finalize. This is item FU-RV-WhatGroup of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, on WhatGroup's `feat/2026-12-22-ir-followups`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no owner interview, no GitHub writes. The run's spec (`03_SPEC.md` section 2) names no WhatGroup item beyond the re-vendor. The standard reference stays at v2.137.0.

## Step 0 Pre-flight (this addon)
- Newest single-tag bundle: `2026-12-22-v1.138.0`, line 1 `Delta: LibKa0s v1.137.0 -> v1.138.0`. Its re-vendor commit `a52bb43` names v1.138.0 and its parent names v1.137.0 (Step 0's loop, run for WhatGroup only). Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `56:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.138.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `a52bb43`, whose CLAUDE.md names v1.138.0. The two agree.
- `diff -rq --strip-trailing-cr <v1.138.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/...` lines: the seven Forever files (`LibKa0sForever.xml`, `ForeverDB*.lua`, `GatherNodes.lua`, `Recipes*.lua`), the undeclared icons and `media/sounds/callout`. The testkit diff is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0` lists 10 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, three FU-LK-REL commits and the v1.138.0 merge).

## 3b/3c Per-file minors
Command: 3c's loop over the tag's `LibKa0s/LibKa0s.xml`. Rows that differ (an empty Old is a file new in this range):

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | 4 | 5 |
| `TooltipBlockRoles.lua` | 1 | 2 |
| `WidgetsReorder.lua` | 8 | 9 |
| `WidgetsReorderPool.lua` | 1 | 2 |
| `WidgetsVirtualBand.lua` | 1 | 2 |
| `ExportWindow.lua` | 3 | 4 |
| `ExportChat.lua` | | `CHAT_MINOR = 1` |
| `OptionsTabbed.lua` | 5 | 6 |

The claimed line and the vendored minors agree (3b). No cross-major skew. No file removed upstream.

## 3d Diffs
- Before the copy: content and byte diffs show only the eight files above (seven changed, `ExportChat.lua` new) plus the pruned paths.
- After the whole copy, before the prune: `diff -r --strip-trailing-cr` and `diff -rq` empty for both payloads.
- After the prune: only `Only in <extract>/LibKa0s/media/icons...`, `media/sounds/...` and the seven Forever files, which is the declarations working.

## 3e Consumption
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`: Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Sim, Widgets (core/WhatGroup.lua, modules/Frame.lua, modules/FrameLayout.lua x2), Tooltip, Options, Schema, Slash. Of the majors that moved, WhatGroup looks up Widgets and Options; it does not look up Export or TooltipBlock. It calls no ReorderList, ReorderPool, VirtualBand, KeepOwn/KeepDefer or export window.

## 3f Kit
`grep -n 'Kit.VERSION'` -> 81 in both the tag and the addon. The kit is unchanged in this range; both payloads still move together.

## 3g Contract delta
The library's own "What a consumer owes" lines for v1.139.0 (CHANGELOG.md, v1.139.0 block) say "nothing in code" for every change. Two harness obligations reach this addon:

### Blockers (fixed in the re-vendor commit)
1. **Hand-typed file list.** `tests/loader.lua` lists the payload files by hand; `ExportChat.lua` is added after `ExportWindow.lua`, as the tag's `LibKa0s.xml` orders it (CHANGELOG v1.139.0, FU-LK-163 "What a consumer owes").
2. **Options degraded stub.** `tests/test_surface_parity.lua` "the Options helpers stub carries the whole live surface" went red: `KeepDefer is missing (live: function); KeepOwn is missing (live: function)` (OptionsTabbed 6, CHANGELOG v1.139.0 FU-LK-KEEP "What a consumer owes"). `settings/OptionsSetup.lua`'s stub gains `KeepOwn` (answers false) and `KeepDefer` (part runs its fill and answers true, done is a no-op, recorded false), matching the library's answers outside a recorded draw (`LibKa0s/OptionsTabbed.lua` at v1.139.0, `O.KeepOwn` :793, `O.KeepDefer` :842-845).

No minor pin in this addon's suites (`tests/test_libka0s.lua` checks MODULES shape only). No `__Attach*` host member is affected: WhatGroup supplies none of the moved surfaces.

## 3h Unrecorded tags
3h's walk (horizon 2026-08-25) prints nothing: every vendored tag has a bundle. No span bundle.

## 3i Icon declaration
Kept as is, directly under the provenance line: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, lock, minimise, move, reset, settings, unlock, volume-high.` (16 names, Open Iconic). `LibKa0s forever: no.` kept; the TOC lists no `LibKa0sForever.xml`. No sounds line, so no voice pack ships. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a name the host forgot to declare.

## 3j Whole-catalog tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: nothing new; the suite stayed green after the prune.
