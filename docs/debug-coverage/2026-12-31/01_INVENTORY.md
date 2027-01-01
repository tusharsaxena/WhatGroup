# WhatGroup: debug coverage, inventory, 2026-12-31

- **Standard:** v2.153.1
- **Evaluated:** d20d125e24e22590c76baacd6492fd22efb9df66
- **Clients:** Retail only (`standards/ADDONS.md`). There is no WoW Forever code in the addon to leave out.
- **LibKa0s:** v1.151.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c). Its `debug-logging` section has not changed since the bundle of 2026-12-30.

`main` marks a class debug-logging-§8 names. The rest is `minor`.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, events registered or refused, the launcher | `core/WhatGroup.lua:330`, `:423`, `:521`, `core/Database.lua:62` | main |
| F2 | Turned off and on: switch, command or profile; what is dropped on the way down | `core/WhatGroup.lua:465`, `:507`, `core/LifecycleSetup.lua:115`, `modules/Frame.lua:1338` | main |
| F3 | Applying to a group: captured, or not and why | `core/WhatGroup.lua:936`, `:678` | main |
| F4 | The application's answers: applied, invited, ended, accepted; which capture wins | `core/WhatGroup.lua:1216`, `:1174`, `:1206`, `:733` | main |
| F5 | The join: notice scheduled, skipped, fired or replaced | `core/WhatGroup.lua:1001`, `:1122` | main |
| F6 | The chat notice, with its rows | `core/WhatGroup.lua:889` | main |
| F7 | The popup opened: shown, declined by General visibility, held by combat, held by test mode | `modules/Frame.lua:1228`, `:1214`, `:1053` | main |
| F8 | The popup put away or brought back: Close, Escape, launcher, combat edges, settings | `modules/Frame.lua:482`, `:505`, `:514` | main |
| F9 | The teleport button: spell found, known, on cooldown, armed, pressed | `modules/Frame.lua:755`, `:770`, `:644`, `:635` | minor |
| F10 | The details link in chat | `core/WhatGroup.lua:117`, `:973` | minor |
| F11 | Settings changes, resets | `settings/Schema.lua:562`, `:728` | main |
| F12 | The profile switched, copied, reset, deleted | `core/WhatGroup.lua:308`, `:318`, `:326`, `:382` | main |
| F13 | Work held by combat, flushed, dropped | `modules/Frame.lua:335`, `:345`, `:1359` | main |
| F14 | Moving, resizing, scaling and resetting the popup | `modules/Frame.lua:107`, `:163`, `:555`, `modules/FrameLayout.lua:210` | minor |
| F15 | Test mode, its samples, and the one-shot preview | `modules/Frame.lua:1118`, `:1144`, `:1180`, `core/TestPreview.lua:166` | minor |
| F16 | The show-or-hide key | `modules/FrameBinding.lua:37`, `:46` | minor |
| F17 | Commands that say no, while off and under a performance capture | `settings/Slash.lua:346`, `:478` | minor |
| F18 | The first-run skin picker and the one-time skin notice | `core/SkinSetup.lua:340`, `:387`, `:430` | minor |
| F19 | Errors a `pcall` of the addon caught | `core/WhatGroup.lua:738`, `settings/OptionsSetup.lua:382`, `settings/Panel.lua:70` | minor |

There is no simulator. `[Test]` lines say when test mode and the preview are on.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:82` | from and to version | once, when it ran, held until logging is on |
| `[Profile]` | `core/WhatGroup.lua:309` | the profile switched to | an event |
| `[Set]` | `core/WhatGroup.lua:319`, `:327`, `:374`, `:376`, `settings/Schema.lua:744`, `settings/Slash.lua:486` | copied, deleted, reset, reset stopped by an error, the switch refused | an event |
| `[Apply]` | `core/WhatGroup.lua:947`, `:956` | captured, with activity and map; ignored while off | per application |
| `[Capture]` | `core/WhatGroup.lua:681`, `:696`, `:742`, `:752`, `:758`, `:1092` | nothing came back, no data for the activity, no id, the client raised, wiped | an event, or once per error |
| `[LFG]` | `core/WhatGroup.lua:1182`, `:1212`, `:1217` | each status; nothing to pair; capture dropped | per status |
| `[Invite]` | `core/WhatGroup.lua:1237`, `:1266`, `:1269` | accepted, with the role and from which capture; no capture; ignored while off | per invite |
| `[Roster]` | `core/WhatGroup.lua:1128` | joined or left | on change |
| `[Notify]` | `core/WhatGroup.lua:892`, `:898`, `:1006`, `:1014`, `:1018`, `:1029`, `:1041`, `:1044`, `:1056`, `:1058` | scheduled, fired, and each reason for not | per join |
| `[ChatLink]` | `core/WhatGroup.lua:128`, `:974` | clicked; ignored while off | per click |
| `[Frame]` | `modules/Frame.lua:110`, `:166`, `:337`, `:349`, `:471`, `:560`, `:564`, `:637`, `:760`, `:765`, `:1074`, `:1076`, `:1083`, `:1085`, `:1218`, `:1246`, `:1359`, `modules/FrameLayout.lua:214`, `modules/FrameBinding.lua:39`, `settings/Slash.lua:351` | the popup's changes, the teleport button's state, held work, refusals | per event, or on change |
| `[Test]` | `modules/Frame.lua:1035`, `:1122`, `:1136`, `:1155`, `:1185`, `core/TestPreview.lua:168`, `:171` | test mode and preview, on, off, refused | an event |
| `[Cfg]` | `settings/OptionsSetup.lua:382`, `settings/Panel.lua:70` | a page or a button that raised | once per error |

Written by the library, through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:566`),
`[Cmd]` (`settings/Slash.lua:297`), `[Cfg]` (`settings/OptionsSetup.lua:270`), `[Launcher]` (`core/LauncherSetup.lua:159`,
`:165`), `[Lifecycle]` (`core/LifecycleSetup.lua:121`), `[TIMING]` (`modules/Frame.lua:1050`), and the `[Init]` summary
(`core/DebugLogSetup.lua`, `initSummary`). All four descriptors that take the sink are given it.

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `identity` | schema, profile, enabled, stood down, the holds, test mode |
| `settings` | what differs from the defaults, and three switches always |
| `registration` | the four events, the chat link's route, refused events |
| `group` | in a group, in a raid, members |
| `capture` | the client's own applications beside what was captured |
| `pending` | the group the popup would show, with its role's three sources, type and playstyle; the notice's timer, a held first show |
| `teleport` | the spell, whether it is known, the cooldown |
| `popup` | on screen, hidden by whom, held work, saved and live position |
| `launcher` | registered, shown |
| `timing` | the library's timed opens |

## What changed since the bundle of 2026-12-30

Lua changed in these places, and each was read again: the nine rows of that bundle; the refusal by hold for the feature
verbs (`settings/Slash.lua`, WG-93); the raid sample, the missing leader and the server's playstyle text
(`core/TestPreview.lua`); the *Group* checkbox (`settings/Schema.lua`, `core/WhatGroup.lua`); the dropped unsaved text on a
profile event (`core/WhatGroup.lua:248`); and LibKa0s v1.151.0.
