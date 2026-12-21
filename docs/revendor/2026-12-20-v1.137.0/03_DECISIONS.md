# Decisions: LibKa0s v1.137.0

Non-interactive run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, `M4_REVENDOR_STEP.md`).
The bundle decides adoption; no owner interview was held and no GitHub issue was filed.

| Candidate | Decision | Source |
|---|---|---|
| `D:OpenTimer`, `D:WatchLongFrames`, `D.TimingSection` | adopt: PL-R-WhatGroup | 01_AUDIT.md section 5 (WhatGroup item 1), 04_EXECUTION_PLAN.md M4 |
| `perf_budget.lua` scenarios | adopt: PL-R-WhatGroup | 04_EXECUTION_PLAN.md M4 (budget scenarios) |
| `stepReports` + `CancelReport` | adopt: PL-R-WhatGroup (as the run's X-9 rollout applies) | 01_AUDIT.md section 6 X-9 |
| Kept tabs (`keep`, `ViewSwitch`) | adopt: PL-R-WhatGroup (as the run's X-1 rollout applies) | 01_AUDIT.md section 6 X-1 |
| `fontPreload` / `skinPickerWarm` idle | adopt: PL-R-WhatGroup (as the run's X-7/X-8 rollout applies) | 01_AUDIT.md section 6 X-7, X-8, S-2 |
| `W.SearchBox` clear mark and debounce | deferred, out of scope for this run (no search box) | 02_CANDIDATES.md |
| `W.VirtualList` | deferred, out of scope for this run (no list) | 02_CANDIDATES.md |
| `W.LoadingState` | deferred, out of scope for this run (nothing waits) | 02_CANDIDATES.md |
| `LibKa0s-Stepper-1.0` directly | deferred, out of scope for this run | 02_CANDIDATES.md |
| ForeverDB load scheduler | deferred, out of scope for this run (Retail-only, no reader) | 02_CANDIDATES.md |
