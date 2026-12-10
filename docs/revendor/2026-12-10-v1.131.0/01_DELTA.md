Delta: LibKa0s v1.130.1 -> v1.131.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools` (tag object `503b26c7`, commit `1eb4f011`; `git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints the tag, so it is pushed and this is not a refresh). Run as item RV-WG of Ka0sAddonsCommonTasks `docs/2026-12-10-V1131_REVENDOR/` on `feat/2026-12-10-v1131-revendor`: Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The run's lead fixed the adoption rule (adopt what the changelog names this addon for, or what a consumer owes; decline the rest with a reason) and makes no GitHub writes, so every decline is recorded here and in `docs/adoption-declines.md`.

## Step 0 pre-flight

Run for this addon: newest single-tag bundle `docs/revendor/2026-12-10-v1.130.1`, line 1 `Delta: LibKa0s v1.130.0 -> v1.130.1`; the provenance line before its re-vendor commit `3c76378` named v1.130.0 (`git show 3c76378^:CLAUDE.md`): `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.130.1 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `3c76378`, whose `CLAUDE.md` names v1.130.1. They agree; no `CLAUDE.md` commit since.
- Payload check: `git -C ../LibKa0s archive v1.130.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr` differs only by `Only in <extract>` lines under `media/icons` and `media/sounds` (the last prune), and the kit matches: the payload is v1.130.1.
- Range: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` is 7 commits (`247cee3e` PF-LK-01, `075790de` and `7b1687f1` PF-LK-02, `75db4188` and `889da520` PF-LK-04, `034cfdcb` v1.131.0, `1eb4f011` release record). `git -C ../LibKa0s diff --stat v1.130.1 v1.131.0` touches four files under `LibKa0s/` (`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`) and none under `testkit/`.

## 3b/3c Per-file minors (old = this addon, new = v1.131.0)

Claimed (v1.130.1) and actual minors agree. The 3c loop over the tag's `LibKa0s.xml` (113 Lua files), printing only rows whose old and new constant differ:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | `MINOR` 2 | 3 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR` 12 | 13 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR` 2 | 3 |
| `Perf.lua` | `MINOR` 17 | 18 |

No file is new, none is behind, no cross-major skew, no `NEEDS_*` floor rises. The tag's CHANGELOG v1.131.0 block agrees ("No payload file is added, no major is new, and no `NEEDS_*` floor rises").

## 3d Diffs

- `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` and the byte diff: the four files above differ, plus the `Only in <extract>/LibKa0s/media/icons` and `media/sounds` lines for what the declaration leaves out. No `Only in libs/LibKa0s` line, so nothing is deleted.
- `diff -rq --strip-trailing-cr <extract>/testkit tests/_kit` and the byte diff: empty. The kit is already the tag's.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: unchanged from the v1.130.1 bundle. Sim (`core/TestPreview.lua:28`), Lifecycle (`core/LifecycleSetup.lua:38`), Launcher (`core/LauncherSetup.lua:42`), Media (`core/MediaSetup.lua:50`), Skin (`core/SkinSetup.lua:80`), Compat (`core/Compat.lua:36`), Core (`core/CoreSetup.lua:46`), DebugLog (`core/DebugLogSetup.lua:20`), Env (`core/EnvSetup.lua:41`), Widgets (`modules/FrameLayout.lua:63`, `:130`), Tooltip (`modules/Frame.lua:566`), Options (`settings/OptionsSetup.lua:17`), Schema (`settings/SchemaSetup.lua:236`), Slash (`settings/Slash.lua:143`). Of the three moved majors only Options is consumed: the first-run skin picker (`core/SkinSetup.lua:300-359`, `O.SkinPicker`, `O.HideSkinPicker`, `O.SkinNoticeArm`, `O.SkinVerb`). Perf is declined (`docs/adoption-declines.md`, its first row) and TooltipBlock has no lookup.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 74 -> 74. Both payloads are copied whole in one commit, so the pairing rule is satisfied by construction. No suite pins the kit revision or any moved minor (`grep -rnE "OptionsSkinPicker *= *1[0-9]|OptionsSkinPickerQueue *= *[0-9]|Perf *= *1[0-9]|TooltipBlock *= *[0-9]|KIT_VERSION *[=~]=? *[0-9]" tests/*.lua` is empty).

## 3g Contract delta

Moved and consumed: Options. `diff` of `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` (v1.130.1) against `version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md` (v1.131.0): the header table, the new section *What changed at this version: a picker closed with no choice leaves the client's default skin (`PF-LK-04`)* (lines 20-35 of the new document) and the P13 paragraph under the picker's closes (new lines 3450-3459). No member moves. The behaviour that changed under an unchanged surface: every close the player makes reads `spec.get`, and when it answers no skin (nil, `""`, not a string) the library applies `Skin:DefaultSkin()` and stores it through `spec.set`. "A host whose `get` already answers `DefaultSkin()` for an empty store sees no change."

Bound to what this addon hands over: `NS.SkinPickerSpec()` (`core/SkinSetup.lua:300-308`) passes `get = NS.SkinChoice`, which answers `H.Get(SOURCE_PATH) or SOURCE_DEFAULT, H.Get(SKIN_PATH) or DEFAULT` (`core/SkinSetup.lua:153-157`, `DEFAULT = NS.DEFAULT_SKIN` at `:91`), so it never answers no skin and the settle never fires. `set = NS.WriteSkinChoice` (`:166`) is the one seam the settle would call and its signature `(source, skin, ignore, media)` matches `spec.set(source, default)`. The host's own close, `NS.HideSkinPicker` -> `O.HideSkinPicker`, is documented as settling nothing. No contract change reaches this addon.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=Libs --exclude-dir=_kit`: no host-supplied member.

### Blockers

None.

## 3h Unrecorded vendored tags

The audit's listing (horizon `2026-08-25`, payload walk plus provenance rolls; 80 vendored tags) against the store's recorded tags prints nothing. No span bundle.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> `53:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high.`, the next non-blank line after the provenance line, which ends its own line. Kept as written: the tag's `docs/releasing.md` section *Library-drawn icons are the host's to declare* is unchanged in this range (`git -C ../LibKa0s diff v1.130.1 v1.131.0 -- docs/releasing.md` touches only the semver row, the release-notes list and the sample provenance line), and nothing adopted here draws a new catalog name. No `LibKa0s sounds:` line, which reads as none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds `tests/test_mediasetup.lua:132`, `:145`, `:171-172`, `:180`, `:193`, `:265`: the declared-subset checks, unchanged and green against the same pruned folder at v1.130.1. Not a blocker.

## README provenance line, dead stub mirrors

`README.md` carries no provenance line (`grep -n 'Bundles' README.md` is empty). `grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` is empty.
