# WhatGroup: debug coverage, plan, 2026-12-30

Status: awaiting rulings

## The rulings

None yet. The nine questions and the library report are in `docs/pre-release-checklist/attempt.json`, under the `debug`
step, with these ids. No addon code has changed.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:core/WhatGroup.lua:dropApplication` | yes | | | | |
| DC-2 | `DEBUG:missing:core/WhatGroup.lua:OnInitialize:OnProfileDeleted` | yes | | | | |
| DC-3 | `DEBUG:missing:core/WhatGroup.lua:CaptureGroupInfo` | no | | | | |
| DC-4 | `DEBUG:missing:modules/Frame.lua:logTeleportState` | no | | | | |
| DC-5 | `DEBUG:missing:core/WhatGroup.lua:LFG_LIST_APPLICATION_STATUS_UPDATED:role` | no | | | | |
| DC-6 | `DEBUG:missing:diagnostics:pending` | no | | | | |
| DC-7 | `DEBUG:missing:modules/FrameBinding.lua:OnClick` | no | | | | |
| DC-8 | `DEBUG:noise:modules/Frame.lua:preparePopup` | no | | | | |
| DC-9 | `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` | no | | | | |
| L-1 | `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` | no | | | | |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 103 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report, sample data | 48 | |
