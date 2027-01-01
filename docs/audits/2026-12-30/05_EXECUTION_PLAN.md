# 05 - Execution plan (2026-12-30)

One commit per row, with the row's id opening the subject. The gate after each: `lua tests/run.lua`,
`~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`, and `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`.

Counts, as in `02_DEVIATIONS.md`: 5 roots, 6 with dependents; 4 Low roots (5 with WG-94) and 1 Info; 3 MUST roots, 4 with WG-94.

| Row | ID | Work | Design | Blocks a release |
|---|---|---|---|---|
| 1 | WG-93, WG-94 | Add the perf-hold half of step 7 and see it red. Key `isEnabled` on the `disabled` hold and pass `isPerfHeld`. Update the decline row. | 04 section 1 | no |
| 2 | WG-95 | Split `tests/test_libka0s.lua` and `tests/test_panel.lua`; declare the new suites; regenerate `docs/test-cases.md`. | 04 section 2 | no |
| 3 | WG-96 | Name `docs/pre-release-checklist/` in the Documentation map. | 04 section 3 | no |
| 4 | WG-77 | Replace line numbers with symbol names in the TOC's comments. | 04 section 5 | no |
| 5 | WG-76 | Nothing now. Look again at 500 lines or a section over 60. | 04 section 4 | no |

Rows 1 to 4 do not depend on each other. No row needs an in-game check, a re-vendor or a version bump.

**For another command:** the first `/dev-copilot:wow-settings` run starts settings coverage and the panel review, and writes the
`## Fixed by design` register.
