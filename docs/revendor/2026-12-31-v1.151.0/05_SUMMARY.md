# Summary: LibKa0s v1.150.0 -> v1.151.0

- **Base:** v1.150.0, from the provenance line. `Options.lua` 43 to 44, `OptionsWidgets.lua` 49 to 50, and two new files,
  `WidgetsSaveBox.lua` 1 and `OptionsSaveBox.lua` 1. The test kit stays at revision 84.
- **For free:** nothing a player sees. This addon has no text box for the save box to change.
- **Owed and done:** `reloadProfile` calls `O.DropSaveDrafts()` on a profile switch, copy and reset; the library-absent stub
  carries the three new members; the test loader lists the two files.
- **Declarations:** the icons line and the forever line (`no.`) are kept. The TOC and the README credits did not change.
  No library stub mirrors a removed member.
- **Forever files pruned:** `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`,
  `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`, `RecipesForever.lua`, `LibKa0sForever.xml`.
- **Adopted, declined, unreached:** nothing. There was no candidate.
- **Owed in game:** nothing from this re-vendor.
- **Gate:** `lua tests/run.lua` with `--jobs 1` and with `--jobs 4`: 1231 passed, 0 failed, 1 skipped. `luacheck` 0/0 in 82
  files. The seed contract's tests pass.
