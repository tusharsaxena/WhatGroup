# 05 - Execution plan (2026-12-31)

The gate after each row: `lua tests/run.lua`, `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, and
`python3 -m unittest discover -s tools/seeds -p 'test_*.py'`.

Counts, as in `02_DEVIATIONS.md`: 2 roots, 2 with dependents, both Low; 1 fails a MUST.

| Row | ID | Work | Design | Blocks a release |
|---|---|---|---|---|
| 1 | WG-97 | Name the three stores at `docs/ARCHITECTURE.md:359`, and correct the line count at `:439`. | 04 section 1 | no |
| 2 | WG-76 | Nothing now. The owner left it on 2026-12-31. | 04 section 2 | no |

No row needs an in-game check, a re-vendor or a version bump.

**For the docs sync:** `CLAUDE.md:25` names `docs/audits/2026-12-30/` as the newest snapshot. This bundle replaces it.
