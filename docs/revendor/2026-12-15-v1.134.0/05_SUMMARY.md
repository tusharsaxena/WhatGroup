# Summary: LibKa0s v1.133.0 -> v1.134.0

- **Tag:** v1.133.0 -> v1.134.0 (local tag `e977ef52`, commit `a7d4b3a8`, not yet on origin). Base from `CLAUDE.md:52`, agreeing with the last payload commit `cf72b52`. Step 0: ok.
- **Minors moved:** WidgetsFade 1 (new), WidgetsHeader 6, WidgetsCopyWindow 9, DebugLog 25, ExportWindow 2, OptionsAppearance 9, OptionsSkinPicker 14, IconBrowser 5, PerfPanel 15, SimPanelRender 8, WaypointArrow 5; kit revision 75 -> 76. No file removed, no floor raised.
- **Free on the copy:** the library windows (debug console, copy window, skin picker) fade.
- **Blockers fixed in the commit:** `tests/loader.lua` lists `WidgetsFade.lua` in XML order; the Options stub carries `FadeRows`.
- **Icons:** declaration unchanged; the prune kept the declared set and removed the 362 callout sounds again.
- **Standard:** v2.133.0; the three-place reference is unversioned and already matches; the Retail quirks block restamped (content equal).
- **Adopted:** the fade and the Window tab, in FF-2. The fold's marker does not apply (FF-3 skip).
- **Gates** (before the commit): `lua tests/run.lua` 1191 passed, 0 failed, 1 skipped (1192, Retail); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 80 files; seed tests OK.
