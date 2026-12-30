# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. One file minor moved, `ForeverDBCreatures.lua` 5 to 6, and it is not shipped here.
- **For free:** test kit revision 84. No library file this addon ships changed.
- **Blockers:** none.
- **Declarations:** the icons line is kept (16 icons declared, 18 files kept with the license texts, 5824 removed). The forever
  line is kept at `no.` (10 files pruned). The TOC, the README credits and the provenance line's position did not change.
  No library stub mirrors a removed member.
- **Forever files pruned:** `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSources.lua`,
  `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`, `Recipes.lua`, `RecipesForever.lua`, `LibKa0sForever.xml`.
- **Adopted, declined, unreached:** nothing. There was no candidate.
- **Owed in game:** nothing from this re-vendor.
- **Gate:** `lua tests/run.lua`, and again with `--jobs auto`: 1226 passed, 0 failed, 1 skipped. `luacheck` 0/0 in 82 files.
  The seed contract's tests pass.
