# WhatGroup: debug coverage, plan, 2026-12-30

Status: closed

## The rulings

The owner took every recommendation on 2026-12-31 (`docs/pre-release-checklist/attempt.json`). The nine rows are in one
commit, because they share `core/WhatGroup.lua`, `modules/Frame.lua` and `docs/debug.md`; its subject starts
`DC-1 to DC-9:`. The cases are in `tests/test_debug_coverage.lua`.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:core/WhatGroup.lua:dropApplication` | yes | yes, 2026-12-31 | four lines built, no text while off; the same text while on; a secret id |  | `DC-1 to DC-9: ...` |
| DC-2 | `DEBUG:missing:core/WhatGroup.lua:OnInitialize:OnProfileDeleted` | yes | yes, 2026-12-31 | one line per deletion | DIAG-37 | `DC-1 to DC-9: ...` |
| DC-3 | `DEBUG:missing:core/WhatGroup.lua:CaptureGroupInfo` | no | yes, 2026-12-31 | unknown and known activity |  | `DC-1 to DC-9: ...` |
| DC-4 | `DEBUG:missing:modules/Frame.lua:logTeleportState` | no | yes, 2026-12-31 | named, nameless and unknown spell |  | `DC-1 to DC-9: ...` |
| DC-5 | `DEBUG:missing:core/WhatGroup.lua:LFG_LIST_APPLICATION_STATUS_UPDATED:role` | no | yes, 2026-12-31 | with a role and without | LFG-1 (amended) | `DC-1 to DC-9: ...` |
| DC-6 | `DEBUG:missing:diagnostics:pending` | no | yes, 2026-12-31 | full, sparse, secret and stood down | DIAG-37 | `DC-1 to DC-9: ...` |
| DC-7 | `DEBUG:missing:modules/FrameBinding.lua:OnClick` | no | yes, 2026-12-31 | off, on, both holds | DIAG-37 | `DC-1 to DC-9: ...` |
| DC-8 | `DEBUG:noise:modules/Frame.lua:preparePopup` | no | yes, 2026-12-31 | declined, preview, normal, test mode | DIAG-37 | `DC-1 to DC-9: ...` |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | yes, 2026-12-31 | none, documentation only |  | `DC-1 to DC-9: ...` |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no | yes, 2026-12-31 | none here |  | 5e51fe7, reported on LibKa0s |

DC-8 also moved the teleport line in front of `popup shown`, because the outcome is known only after the popup is
filled. DC-6 took two lines from a stood-down report, not the three its row expected.

## The counts

The same script on the tree before the rows (3669780) and after them. The report was 48 and 43 lines when this bundle was
written; the LibKa0s v1.151.0 re-vendor (cd0ae94) added one line to each, its longer list of library files.

| | Before | After |
|---|---|---|
| Lines in a normal session | 103 | 104 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report, sample data | 49 | 50 |
| Lines in the diagnostics report, stood down | 44 | 42 |
| Debug lines building text with logging off (calls in one session) | 8 | 0 |

In the session, the unknown activity (DC-3) and the refused key (DC-7) add a line each, and a declined popup (DC-8) loses
one. The kit's fake database does not announce a deleted profile, so DC-2's line is not in the 104.
