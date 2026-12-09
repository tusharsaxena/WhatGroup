# 04 Execution plan

No candidate was adopted (03_DECISIONS.md), so there is no candidate commit, no characterization test and no host edit to plan. The run is the one re-vendor commit:

- both payloads from the tag `v1.130.1` (`libs/LibKa0s/` byte-identical already; `tests/_kit/` gains `README.md`, `framework.lua` and `run-automated-tests.sh` at revision 74);
- the `CLAUDE.md` provenance line rolled v1.130.0 -> v1.130.1, the `LibKa0s icons:` line under it kept;
- the tag's `tools/prune-icons.lua` run after the copy;
- this bundle.

Gate before the commit, foreground through `~/.claude/dev-copilot/bin/ka0s-bounded`: `luacheck .` 0/0, `lua tests/run.lua` green (including `tests/test_vendor_sync.lua`), the 1500-line cap, `docs/test-cases.md` and the README badge if the count moves, eol per `git check-attr`. Retail-only addon (no Forever client in `CLAUDE.md`), so no `KA0S_KIT_CLIENT=forever` run.
