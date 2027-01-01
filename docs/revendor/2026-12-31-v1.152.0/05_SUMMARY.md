# Summary: LibKa0s v1.151.0 -> v1.152.0

- **Base:** v1.151.0, from the provenance line. Options 46, OptionsWidgets 52, WidgetsSaveBox 3, OptionsSaveBox gone. Test kit 84,
  unchanged.
- **Taken out:** what `01_DELTA.md` lists under *What this addon owed*.
- **Adopted, declined, skipped:** nothing.
- **Declarations:** no TOC line and no README credit changed.
- **Gate:** `lua tests/run.lua` on the Retail profile, sharded and serial: 1251 passed, 0 failed, 1 skipped. `luacheck` 0/0 in 86
  files. `tests/perf.lua`: 15 budget checks, 0 over. Highest complexity 15. The seed contract's tests pass.
