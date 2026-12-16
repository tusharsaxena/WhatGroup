Delta: LibKa0s v1.134.0 -> v1.135.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools`, tag object `9a7e646f`, commit `ec4c6d03`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-16-owner-feedback-r8b` and is pushed only at that run's finalize. The run is item R8B-RV1 of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (round 8b), on WhatGroup's `feat/2026-12-16-owner-feedback-r8b`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) with no owner interview (the run's plan and `plan-data/grip-brief.md` decide the adoption) and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-15-v1.134.0`, line 1 `Delta: LibKa0s v1.133.0 -> v1.134.0`; its re-vendor commit `807af12` names v1.134.0 and its parent names v1.133.0. Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `55:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `807af12` ("FF-1: re-vendor LibKa0s v1.134.0, standard v2.133.0"). The two agree.
- `diff -rq --strip-trailing-cr <v1.134.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and the voice packs); `diff -rq <v1.134.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` gives `a4124ae9` (the fade/fold merge), `c6f27cd2` (R8B-LK1), `07386942` and `ec4c6d03` (R8B-LK2). `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit tools`: 4 files changed, 103 insertions(+), 41 deletions(-).

## 3b/3c Per-file minors
Command: 3c's loop over the tag's `LibKa0s/LibKa0s.xml`. Rows that differ:

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR = 21` | 22 |
| `Widgets.lua` | `MINOR = 32` | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | 4 |

No file new or removed, no new major, no `NEEDS_*` floor raised. 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.134.0 claim.

## 3d Diffs
Before the copy: the four files above differ, plus the undeclared icons and voice packs. No `Only in libs/LibKa0s` line. Kit: no difference (revision 76 at both tags).

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/\|/tests/'`: unchanged from the v1.134.0 bundle. Core, Widgets and Options are consumed; the moved minors under them are Core's resize grip lock, the Footer inset, the Fold's locked-grip rule and the Lock frame tooltip.

## 3f Kit revision
`Kit.VERSION` 76 at both tags. Both payloads move together; the pairing rule holds by construction.

## 3g Contract delta (and `docs/releasing.md` step 8 for v1.135.0)
- **Re-pinned minors:** no suite here pins `Core` 21, `Widgets` 32, `WidgetsHeader` 6 or `OptionsComposeMaster` 3 (`grep -rn` over `tests/` outside `_kit` finds `tests/test_libka0s.lua`'s generic MODULES walk only). Nothing to re-pin.
- **The Lock frame tooltip sentence:** WhatGroup supplies its own `locked` tooltip (`settings/Panel.lua:198`, "Stops the group info popup being dragged by its title bar.", pinned by `tests/test_panel.lua:1062`), so the library's new plain sentence never shows here and no test pins the old one. The popup has no resize grip, so the addon's own sentence stays accurate.
- **CoreSetup stubs:** `core/CoreSetup.lua`'s degraded branch stubs the addon namespace (`NS.Util`, `NS.ApplySkin`, ...), not the Core library table, and `tests/test_surface_parity.lua` compares it against the live namespace (`:81`, `:84`), never against `LibKa0s-Core-1.0`'s manifest. No `SyncResizeGrips` stub is owed.
- **No blocker.**

## 3h Unrecorded vendored tags
None: the listing's `grep -vxF -f recorded vendored` printed nothing.

## 3i Icon declaration
`LibKa0s icons:` (CLAUDE.md:56) unchanged: `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s/media` is empty and no surface this addon wires draws a new icon. The prune runs from the tag's `tools/prune-icons.lua` after the copy.

## 3j Tests that assume the whole icon folder
`tests/test_mediasetup.lua` reads the catalog and the shipped folder against the declaration, unchanged; no blocker.

## Standard
Refreshed to v2.134.0 (local tag `2d378813` in `../WowAddonStandards`, branch `feat/2026-12-16-owner-feedback-r8b`) as `/dev-copilot:wow-revendor-standards` would. The three-place reference (TOC `## X-Standard`, the README badge, the `CLAUDE.md` compliance line) names the standard by URL and carries no version, so it already matches. The vendored Retail quirks block (`docs/midnight-quirks.md` lines 6-324) equals `standards/standards/client-quirks.md` at v2.134.0, line endings aside (`diff` empty), so it is restamped v2.133.0 -> v2.134.0 and nothing inside the markers moves.
