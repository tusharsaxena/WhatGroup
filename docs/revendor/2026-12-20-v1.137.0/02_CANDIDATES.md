# Candidates: LibKa0s v1.135.0 -> v1.137.0

Sources: the tag's `CHANGELOG.md` blocks v1.136.0 and v1.137.0, and the `Since` markers in the tag's
`docs/api/` for the majors whose minor moved. Contract blockers (01_DELTA.md 3g) are not listed here.

## A. Delivered on the re-vendor alone
- Skin 20: a skin change paints only shown frames, hidden ones on show (`CHANGELOG.md` *A skin change paints what is shown*). The popup and the settings page get the saving as they are.
- OptionsScroll 14 / OptionsMedia 6: a panel show starts the stepped font preload instead of loading every face in its own frame (*The font preload runs in idle time*), with no host change.
- OptionsSkinPicker 15 / Queue 4: the picker's first open is cheaper (*The skin picker's first open*).
- DebugLogDiagnostics 18: the identity header names Stepper.

## B. Host change required
| Candidate | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|
| `D:OpenTimer` + `D:WatchLongFrames` + `D.TimingSection` | `docs/api/DebugLog/version-26.18.2.6.1-docs.md:25-53` | `modules/Frame.lua` (`preparePopup`), `core/DebugLogSetup.lua`, diagnostics sections | additive | adopt: PL-R-WhatGroup (01_AUDIT.md section 5, WhatGroup item 1) |
| `perf_budget.lua` kit helpers | `docs/api/testkit/version-78-docs.md`; CHANGELOG *Frame-budget helpers* | `tests/perf.lua` | additive (tests only) | adopt: PL-R-WhatGroup (first-open, transition scenarios) |
| `stepReports = true` + `D:CancelReport()` | DebugLog doc line 74 | `core/DebugLogSetup.lua`, standDown | additive | adopt: PL-R-WhatGroup where the run's X-9 rollout applies |
| `keep = true` / `O.ViewSwitch` (kept tabs) | CHANGELOG *Kept tabs* | `settings/Panel.lua` | additive | adopt: PL-R-WhatGroup where the run's X-1 rollout applies |
| `fontPreload = "idle"`, `skinPickerWarm = "idle"` | CHANGELOG *The font preload runs in idle time*, *The skin picker's first open* | `settings/OptionsSetup.lua` | additive | adopt: PL-R-WhatGroup where the run's X-7/X-8 rollout applies |
| `W.SearchBox` clear mark / debounce | `docs/api/Widgets/version-34.4.7.19.3.8.8.9.7.2.3.1.1.1.1-docs.md` | none: no search box here | n/a | deferred, out of scope for this run (nothing to adopt) |
| `W.VirtualList` | CHANGELOG *A virtual list* | none: the popup has no list | n/a | deferred, out of scope for this run |
| `W.LoadingState` | CHANGELOG *The frame stepper, the loading state* | none: no view waits on data | n/a | deferred, out of scope for this run |

## C. Whole-module adoption
| Candidate | Note | Recommendation |
|---|---|---|
| `LibKa0s-Stepper-1.0` (stepper, idle queue) | No build here runs past 5 ms in a frame by the audit (01_AUDIT.md section 5: MEASURE only). | deferred, out of scope for this run unless PL-R-WhatGroup's measurement finds a long build |
| `LibKa0s-ForeverDB-1.0` load scheduler | WhatGroup is Retail-only and reads no ForeverDB data; settled, premise unchanged. | deferred, out of scope for this run |
