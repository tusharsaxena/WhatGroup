# Candidates: LibKa0s v1.131.1 -> v1.132.0

Sources: `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`, the CHANGELOG `## v1.132.0` block, and the `docs/api/` documents for the moved majors (Options, Widgets, Skin, Sim, Perf) at the tag.

## A. Reached the addon on the copy (delivered, not offered)
- OptionsComposeMaster 3's reworded Lock frame preview sentence: WhatGroup composes no `lockIsPreview` row, so nothing on screen moves.
- Kit revision 75's metatable-aware text recorder (LK-REV): used by the new suite below with no host change.

## B. Host change required (candidates)
1. **The kit's real-name check, `T.assertNoRealName` / `T.guardRealName` (kit revision 75, LibKa0s#138).** The run's brief requires it wherever test or sim draws. WhatGroup's test mode (`/wg test`, `sparse`, `long`, `/wg test notify`) draws a sample group; a suite proves none of it names the player. Additive: a new suite, no host code. Recommendation: adopt.
2. **Sim `SampleYou` / `SampleYouAs` (Sim minor 9, LibKa0s#138).** For a host whose test or sim data names the player. `grep -rnE 'UnitName\(|UnitFullName|GetRealmName|GetNormalizedRealmName|CharacterKey|RealmKey' core modules settings locales defaults tests --include='*.lua' | grep -v _kit` finds only `core/Compat.lua:89`, `:92` (the Compat re-exports of `CharacterKey` / `RealmKey`, called by nothing on a test path). The popup's one person is the sample leader from `Sim.Sample("retail")`. Nothing to swap. Recommendation: not needed (recorded).
3. **WidgetsHeader `spec.minimize` and `W.Fold` (minor 5, LibKa0s#137).** The popup is a fixed-size info card; folding it leaves nothing to read. Recommendation: decline.
4. **`W.FramePick` family (WidgetsFramePick minor 1).** The popup anchors to the screen by drag. Recommendation: decline.
5. **OptionsTabs `muted` (minor 19).** No tab is a section with its own switch. Recommendation: decline.
6. **SkinEUI `borderInset` / `hover` (minor 5).** No host `S.Checkbox` call with options. Recommendation: decline.

## C. Whole-module adoption
- Perf (minor 19's `client:` line): settled decline (`docs/adoption-declines.md`, first row); the premise (no hot path) did not move.

## LibKa0s#135 rows for WhatGroup (the run's brief)
- **TS-SF-1** (low): long popup values run past the right edge. Verified open at HEAD (`modules/FrameLayout.lua:224`: a value had a TOPLEFT anchor only). Fix as the issue says, then unblock TS-3.
- **RV130-SF-1** (low): Reset all settings re-offers the picker, then the session sweep ends its test mode at once. Verified open at HEAD (`settings/Schema.lua:717`: `db:ResetProfile()` fires `OnProfileReset`, whose handler shows the picker, before the sweep).
