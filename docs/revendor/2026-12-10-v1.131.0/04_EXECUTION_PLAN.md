# 04 Execution plan

No candidate was adopted (03_DECISIONS.md), so there is no candidate commit and no characterization test. The run is the one re-vendor commit, `RV-WG: re-vendor LibKa0s v1.131.0`:

- both payloads from the tag `v1.131.0` (`libs/LibKa0s/` gains `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `Perf.lua`, `TooltipBlock.lua`; `tests/_kit/` already the tag's, revision 74);
- the `CLAUDE.md` provenance line rolled v1.130.1 -> v1.131.0, the `LibKa0s icons:` line under it kept;
- the tag's `tools/prune-icons.lua` run after the copy;
- the TooltipBlock decline row in `docs/adoption-declines.md`;
- this bundle.

Gate before the commit, through `~/.claude/dev-copilot/bin/ka0s-bounded`: `luacheck .` 0/0, `lua tests/run.lua` green (including `tests/test_vendor_sync.lua`), the 1500-line cap, the test count against `docs/test-cases.md` and the README badge. After the commit every written file is re-checked out so the tree carries the eol `.gitattributes` names, and the suite is rerun. Retail-only addon, so no `KA0S_KIT_CLIENT=forever` run.
