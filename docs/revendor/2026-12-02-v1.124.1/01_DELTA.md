Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 Delta

Written 2026-12-02, before the copy, by item RV1241-WG of Ka0sAddonsCommonTasks
`docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`. It covers Steps 0 to 4 and 8 of `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.13.0). The hotfix adds no surface, so Steps 5 to 7 have nothing to work on and the bundle has no
02, 03 or 04 file. The payload comes from the tag, never the sibling tree:
`git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit `2189d2e0`, pushed).

## Step 0: pre-flight

The newest single-tag bundle is `docs/revendor/2026-12-01-v1.124.0/`. Its line 1 says base v1.113.0. The provenance
line before its re-vendor commit `d5dcee4` (`git show d5dcee4^:CLAUDE.md`) also names v1.113.0, so the result is
**ok** and there is no base correction.

## 3a: claimed version, and the base

- `grep -n '[Bb]undles' CLAUDE.md` returns line 50, `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).`
- The last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `d5dcee4` (RV124-WG), and it is
  also the last commit to touch CLAUDE.md, which it set to v1.124.0. The two agree.
- `diff -rq --strip-trailing-cr` of the `v1.124.0` archive against both payloads matches the kit exactly. The library
  differs only by the icons the declaration prunes and the Callout sound packs (`media/sounds/callout`), which no
  `LibKa0s sounds:` line declares.

**Base v1.124.0.** `git -C ../LibKa0s diff --shortstat v1.124.0 v1.124.1 -- LibKa0s testkit` reports 8 files
changed, 63 insertions and 18 deletions, all under `LibKa0s/`.

## 3b: actual version

The vendored minors are those of v1.124.0 (`Feed.lua:84` reads 3, `Callout.lua:92` reads 6), so the claim and the
bytes agree.

## 3c: per-file minor delta

Only the rows that differ:

| File | Old | New |
|---|---|---|
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 1` | `PLACE_MINOR = 2` |
| `Feed.lua` | `LibKa0s-Feed-1.0`, 3 | `LibKa0s-Feed-1.0`, 4 |
| `FeedModel.lua` | `MODEL_MINOR = 5` | `MODEL_MINOR = 6` |
| `FeedRow.lua` | `ROW_MINOR = 4` | `ROW_MINOR = 5` |
| `FeedRowFit.lua` | `FIT_MINOR = 1` | `FIT_MINOR = 2` |
| `FeedInput.lua` | `INPUT_MINOR = 2` | `INPUT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 1` | `PREVIEW_MINOR = 2` |
| `Callout.lua` | `LibKa0s-Callout-1.0`, 6 | `LibKa0s-Callout-1.0`, 7 |

The version keys move to Widgets `31.4.7.18.3.8.8.7.3.2.2`, Feed `4.6.5.2.3.2` and Callout `7.1.1.6`. The Widgets
shell stays at minor 31. No file is added or removed, and no `NEEDS_*` floor rises. There is no cross-major skew.

## 3d: both diffs, before the copy

- `diff -rq --strip-trailing-cr` of the tag's `LibKa0s` against `libs/LibKa0s` shows content differences in exactly
  the eight files above, plus 214 `Only in <scratch>/LibKa0s/media...` lines (the undeclared icons and
  `media/sounds/callout`). Nothing is `Only in libs/LibKa0s`, so nothing is to be deleted.
- `diff -rq --strip-trailing-cr` of the tag's `testkit` against `tests/_kit` is empty.

## 3e: consumption map

The lookups outside `libs/` and `tests/`: `core/Compat.lua:36` (Compat), `core/CoreSetup.lua:46` (Core),
`core/DebugLogSetup.lua:20` (DebugLog), `core/EnvSetup.lua:41` (Env), `core/LauncherSetup.lua:42` (Launcher),
`core/LifecycleSetup.lua:38` (Lifecycle), `core/MediaSetup.lua:50` (Media), `core/TestPreview.lua:26` (Sim),
`core/SkinSetup.lua:82` (Skin), `modules/Frame.lua:566` (Tooltip), `modules/FrameLayout.lua:61` (Widgets),
`settings/OptionsSetup.lua:17` (Options), `settings/SchemaSetup.lua:236` (Schema) and `settings/Slash.lua:143`
(Slash).

Of the three majors that moved, only Widgets is consumed, and only for `W.HeaderButtons` (the popup's title-bar
marks). The moved Widgets file is `WidgetsDragPlace.lua`, the DragHandle place spec, which the addon does not call.
Feed and Callout are not looked up.

## 3f: kit revision, and the pairing rule

`grep -n 'Kit.VERSION'` reads 68 in both the tag's `testkit/framework.lua` and `tests/_kit/framework.lua`. The kit
does not move. Both payloads are still copied whole, which keeps the pairing rule satisfied by construction.

## 3g: contract delta

Each change is private: every `finite` number reader now asks `issecretvalue` before it compares (the Aura Master
secret-anchor error that prompted the hotfix). No member, argument or return shape moved, so `W.HeaderButtons`, the
one moved-major surface the addon uses, is untouched. `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/`
finds nothing.

**Blockers: none.**

## 3h: tags vendored and never recorded

Every tag the addon vendored has a bundle; the newest, v1.124.0, is `docs/revendor/2026-12-01-v1.124.0/`. No span
bundle is written.

## 3i: the icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` returns line 51, the next line after the provenance line:
`chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high.`
It is kept as written; the hotfix draws no new mark. The provenance line already ends its own line, so no split is
needed. There is no `LibKa0s sounds:` line, so the prune removes every Callout sound pack, as at v1.124.0.

## 3j: tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds only
`tests/test_mediasetup.lua` (lines 132 to 265), which checks the declared and drawn names against the pruned folder
and passed the same way at v1.124.0 with the same declaration. **Blockers: none.**

## Pins and doc lines

`grep -rnE 'PLACE_MINOR|DragPlace|31\.4\.7\.18|4\.6\.5\.2\.3|7\.1\.1\.[0-9]|Feed-1\.0|Callout-1\.0' tests` outside
`tests/_kit/` finds no test pinning a Widgets, Feed or Callout minor or key. `tests/loader.lua:133` records that
v1.123.0 introduced WidgetsDragPlace at minor 1, a history note, so it stays. The one doc line that states the
bundled version as current is the provenance line `CLAUDE.md:50`, which rolls to v1.124.1.
`docs/smoke-tests.md:1427` records the v1.124.0 adoptions and stays as written.
