# WhatGroup: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** 02a84f882a1524dbc265c7a79b751411da89c0d3
- **Clients:** Retail only (`standards/ADDONS.md`). There is no WoW Forever code in the addon to leave out.
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, events registered or refused, the launcher | `core/WhatGroup.lua:319`, `:411`, `:509`, `core/Database.lua:62` | main |
| F2 | Turned off and on: switch, command or profile; what is dropped on the way down | `core/WhatGroup.lua:453`, `:495`, `core/LifecycleSetup.lua:115`, `modules/Frame.lua:1317` | main |
| F3 | Applying to a group: captured, or not and why | `core/WhatGroup.lua:918`, `:666` | main |
| F4 | The application's answers: applied, invited, ended, accepted; which capture wins | `core/WhatGroup.lua:1199`, `:1156`, `:1188`, `:716` | main |
| F5 | The join: notice scheduled, skipped, fired or replaced | `core/WhatGroup.lua:983`, `:1104` | main |
| F6 | The chat notice, with its rows | `core/WhatGroup.lua:870` | main |
| F7 | The popup opened: shown, declined by General visibility, held by combat, held by test mode | `modules/Frame.lua:1208`, `:1194`, `:1049` | main |
| F8 | The popup put away or brought back: Close, Escape, launcher, combat edges, settings | `modules/Frame.lua:482`, `:505`, `:514` | main |
| F9 | The teleport button: spell found, known, on cooldown, armed, pressed | `modules/Frame.lua:755`, `:767`, `:644`, `:635` | minor |
| F10 | The details link in chat | `core/WhatGroup.lua:117`, `:955` | minor |
| F11 | Settings changes, resets | `settings/Schema.lua:548`, `:714` | main |
| F12 | The profile switched, copied, reset, deleted | `core/WhatGroup.lua:304`, `:314`, `:370` | main |
| F13 | Work held by combat, flushed, dropped | `modules/Frame.lua:335`, `:345`, `:1338` | main |
| F14 | Moving, resizing, scaling and resetting the popup | `modules/Frame.lua:107`, `:163`, `:555`, `modules/FrameLayout.lua:210` | minor |
| F15 | Test mode, its samples, and the one-shot preview | `modules/Frame.lua:1099`, `:1124`, `:1160`, `core/TestPreview.lua:131` | minor |
| F16 | The show-or-hide key | `modules/FrameBinding.lua:38` | minor |
| F17 | Commands that say no | `settings/Slash.lua:339`, `:464` | minor |
| F18 | The first-run skin picker and the one-time skin notice | `core/SkinSetup.lua:340`, `:387`, `:430` | minor |
| F19 | Errors a `pcall` of the addon caught | `core/WhatGroup.lua:721`, `settings/OptionsSetup.lua:375`, `settings/Panel.lua:70` | minor |

There is no simulator. `[Test]` lines say when test mode and the preview are on.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:82` | from and to version | once, when it ran, held until logging is on |
| `[Profile]` | `core/WhatGroup.lua:305` | the profile switched to | an event |
| `[Set]` | `core/WhatGroup.lua:315`, `:363`, `:365`, `settings/Schema.lua:730`, `settings/Slash.lua:472` | copied, reset, reset stopped by an error, the switch refused | an event |
| `[Apply]` | `core/WhatGroup.lua:929`, `:938` | captured, with activity and map; ignored while off | per application |
| `[Capture]` | `core/WhatGroup.lua:669`, `:725`, `:735`, `:741`, `:1074` | nothing came back, no id, the client raised, wiped | an event, or once per error |
| `[LFG]` | `core/WhatGroup.lua:1164`, `:1194`, `:1200` | each status; nothing to pair; capture dropped | per status |
| `[Invite]` | `core/WhatGroup.lua:1220`, `:1249`, `:1252` | accepted, and from which capture; no capture; ignored while off | per invite |
| `[Roster]` | `core/WhatGroup.lua:1110` | joined or left | on change |
| `[Notify]` | `core/WhatGroup.lua:873`, `:879`, `:988`, `:996`, `:1000`, `:1011`, `:1023`, `:1026`, `:1038`, `:1040` | scheduled, fired, and each reason for not | per join |
| `[ChatLink]` | `core/WhatGroup.lua:128`, `:956` | clicked; ignored while off | per click |
| `[Frame]` | `modules/Frame.lua:110`, `:166`, `:337`, `:349`, `:471`, `:560`, `:564`, `:637`, `:758`, `:762`, `:1061`, `:1063`, `:1198`, `:1202`, `:1226`, `:1338`, `modules/FrameLayout.lua:214`, `settings/Slash.lua:344` | the popup's changes, the teleport button's state, held work, refusals | per event, or on change |
| `[Test]` | `modules/Frame.lua:1031`, `:1103`, `:1116`, `:1135`, `:1165`, `core/TestPreview.lua:133`, `:136` | test mode and preview, on, off, refused | an event |
| `[Cfg]` | `settings/OptionsSetup.lua:375`, `settings/Panel.lua:70` | a page or a button that raised | once per error |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:552`),
`[Cmd]` (`settings/Slash.lua:290`), `[Cfg]` (`settings/OptionsSetup.lua:263`), `[Launcher]` (`core/LauncherSetup.lua:159`,
`:165`), `[Lifecycle]` (`core/LifecycleSetup.lua:121`), `[TIMING]` (`modules/Frame.lua:1046`), and the `[Init]` summary
(`core/DebugLogSetup.lua`, `initSummary`). All four descriptors that take the sink are given it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `identity` | schema, profile, enabled, stood down, the holds, test mode |
| `settings` | what differs from the defaults, and three switches always |
| `registration` | the four events, the chat link's route, refused events |
| `group` | in a group, in a raid, members |
| `capture` | the client's own applications beside what was captured |
| `pending` | the group the popup would show, the notice's timer, a held first show |
| `teleport` | the spell, whether it is known, the cooldown |
| `popup` | on screen, hidden by whom, held work, saved and live position |
| `launcher` | registered, shown |
| `timing` | the library's timed opens |
