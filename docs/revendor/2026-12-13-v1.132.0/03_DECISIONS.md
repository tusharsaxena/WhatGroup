# Decisions: LibKa0s v1.131.1 -> v1.132.0

Taken by the executor under the run's brief (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/00_OVERVIEW.md`, item RV-WG: no owner interview, no GitHub writes). Each decline is a row in `docs/adoption-declines.md`, never a GitHub issue (this addon's rule, `CLAUDE.md`).

| # | Candidate | Decision | Why |
|---|---|---|---|
| 1 | Kit real-name check (`T.assertNoRealName`, revision 75) | **adopt** | The brief's LibKa0s#138 step: wrap test-mode cases; new `tests/test_real_name.lua` |
| 2 | Sim `SampleYou` / `SampleYouAs` | not needed | Test mode draws no player; candidate 1's suite keeps it so |
| 3 | WidgetsHeader `spec.minimize`, `W.Fold` | decline | Fixed-size card; folding hides the only content |
| 4 | `W.FramePick` family | decline | The popup never anchors to another frame |
| 5 | OptionsTabs `muted` | decline | No tab with a switch of its own |
| 6 | SkinEUI `borderInset` / `hover` | decline | No host checkbox options |
| 135a | LibKa0s#135 TS-SF-1 | **fix** | Open at HEAD; fixed as the issue says (RIGHT anchor on the content frame, `SetWordWrap(false)`, checked at width 320) and TS-3 unblocked and built: `/wg test long` |
| 135b | LibKa0s#135 RV130-SF-1 | **fix** | Open at HEAD; the issue's second option shape: the re-offer is held while `RestoreAllDefaults` resets and shown after its session sweep |

TS-3 (`docs/test-sim/2026-12-09/03_FIX_LIST.md`) was deferred by that pass's approval only until SF-1 (now TS-SF-1) was ruled on. The issue's fix says to unblock it, so it is built here as the fix list specifies it: the held state word `long`, its suite case and a smoke row at width 320.
