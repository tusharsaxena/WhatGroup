# WhatGroup: debug coverage, fix list, 2026-12-30

Nine findings: 2 block a release (1 unsafe, 1 missing) and 7 do not (6 missing, 1 noise). One more is for LibKa0s. All are
for Retail, the only client. The newest audit (`docs/audits/2026-12-30/`) lists none of them, and there is no earlier bundle.

## Blocks a release

### DC-1: Stop four places building debug text while logging is off

- **Id:** `DEBUG:unsafe:core/WhatGroup.lua:dropApplication`
- **Flow:** F4, F12, F15. **Where:** `core/WhatGroup.lua:1195`, `:736`, `:305`, and `modules/Frame.lua:1165`.
  **Rule:** debug-logging-§4
- **Before:** A dropped application, an application with no id, a profile switch and a sample change turn their values into
  text before anything checks whether logging is on.
- **After:** They pass the plain values and the console makes the text. The lines read as they do now, such as
  `[LFG] dropped the capture for appID=8 (declined_full)`.
- **How often:** once per such event. No change to the line counts.
- **Test:** logging off, each path played: no text is made. Logging on: the same lines, a secret value included.

The cost is far too small to notice. It blocks because the standard blocks every row of this kind.

### DC-2: Say when a profile is deleted

- **Id:** `DEBUG:missing:core/WhatGroup.lua:OnInitialize:OnProfileDeleted`
- **Flow:** F12. **Where:** `core/WhatGroup.lua:370`. **Rule:** debug-logging-§8, data mutations
- **Before:** Nothing. Switching, copying and resetting a profile each have a line; deleting one does not.
- **After:** `[Set] deleted profile 'Alt'`
- **How often:** once per deletion. One line added.
- **Test:** a deletion through the database writes one line. The kit's fake database does not announce a deletion, so the
  case calls the handler with the arguments AceDB passes.

## Does not block

### DC-3: Say when the client has no data for the activity

- **Id:** `DEBUG:missing:core/WhatGroup.lua:CaptureGroupInfo`
- **Flow:** F3. **Where:** `core/WhatGroup.lua:678`. **Rule:** debug-logging-§8
- **Before:** `[Apply] id=102 captured "Stonevault +10" (activity=4242 map=nil m+=false)`, the same as for an activity that
  has no map.
- **After:** also `[Capture] no activity data for activity=4242 (id=102)`
- **How often:** only when it happens, at most once per application and once per accepted invite.
- **Test:** an activity the client does not know writes the line; a known one does not.

The group is still captured and shown, so the flow does not end in nothing.

### DC-4: Say when a teleport has no spell name

- **Id:** `DEBUG:missing:modules/Frame.lua:logTeleportState`
- **Flow:** F9. **Where:** `modules/Frame.lua:758`, `:647`. **Rule:** debug-logging-§8
- **Before:** `[Frame] teleport spellID=445269 known=true (activity=2516 map=2652)`. If the client gave no name, the button
  looks ready and a click does nothing, and the line is the same.
- **After:** the line ends in ` no spell name: button not armed` in that case only.
- **How often:** no line added.
- **Test:** a known spell with no name gives the ending; a named one does not.

### DC-5: Say which role was captured

- **Id:** `DEBUG:missing:core/WhatGroup.lua:LFG_LIST_APPLICATION_STATUS_UPDATED:role`
- **Flow:** F4. **Where:** `core/WhatGroup.lua:1249`. **Rule:** debug-logging-§8
- **Before:** `[Invite] accepted appID=7 -> "Stonevault +10" map=2652 (source=fresh)`
- **After:** `[Invite] accepted appID=7 -> "Stonevault +10" map=2652 role=HEALER (source=fresh)`
- **How often:** no line added.
- **Test:** an application with a role gives it; one without reads `role=nil`.

### DC-6: Put the rest of the captured group in the report

- **Id:** `DEBUG:missing:diagnostics:pending`
- **Flow:** F2, F4, F6. **Where:** `modules/Diagnostics.lua:150`, `:176`. **Rule:** debug-logging-§14
- **Before:** The report gives title, leader, activity, map and instance. It leaves out the role, the roles offered, the
  type and the playstyle. While the addon is off it reads `pending: none` and `teleport: no pending group`.
- **After:** one more line, `pending role: application=HEALER offered=tank, damage assigned=DAMAGER type=Mythic+
  playstyle=3`. While off, both sections say `stood down, runtime state released`.
- **How often:** one line more in a report with a captured group; three fewer while off.
- **Test:** a full and a sparse capture, a secret value, and a stood-down addon.

### DC-7: Say when the key is refused

- **Id:** `DEBUG:missing:modules/FrameBinding.lua:OnClick`
- **Flow:** F16. **Where:** `modules/FrameBinding.lua:40`. **Rule:** debug-logging-§8, refusals
- **Before:** The key pressed while the addon is off prints the reason in chat only.
- **After:** also `[Frame] popup key refused: addon stood down (holds: disabled)`
- **How often:** once per press while off.
- **Test:** the button pressed while off writes the line and opens nothing.

### DC-8: Do not say "popup shown" for a popup that was not

- **Id:** `DEBUG:noise:modules/Frame.lua:preparePopup`
- **Flow:** F7. **Where:** `modules/Frame.lua:1061`, `:1063`, `:1198`, `:1202`. **Rule:** debug-logging-§9
- **Before:** `[Frame] popup shown "T" map=2652` followed by `[Frame] popup built but not shown: visibility = inCombat`
- **After:** one of the two, written when the outcome is known: `[Frame] popup shown "T" map=2652`, or
  `[Frame] popup not shown "T" map=2652: visibility = inCombat`
- **How often:** one line fewer per declined popup.
- **Test:** a declined open writes one of these lines and it says not shown; a normal open writes the other.

### DC-9: Leave the skin picker's waiting untraced

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker`
- **Flow:** F18. **Where:** `core/SkinSetup.lua:340`, `:387`. **Rule:** debug-logging-§8, *Not traced on purpose*
- **Before:** The picker has lines when combat holds it. The one-time notice waiting in combat, and a picker waiting behind
  another addon's, have none.
- **After:** a row in `docs/debug.md` under `## Not traced on purpose`, no new line. Logging is off at login, when this
  runs, so a line could rarely land, and the report already shows whether the picker was closed.
- **How often:** nothing added.
- **Test:** none; documentation only.

## For LibKa0s

- **L-1** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (`libs/LibKa0s/DebugLogTiming.lua:121`, `:130`, `:145`):
  every timed popup open formats its parts, heap and total before the console checks whether logging is on. Low severity.
  Other addons raised the same id today; it needs one issue.
- `libs/LibKa0s/Slash.lua:516` and `libs/LibKa0s/Lifecycle.lua:149` build their line the same way, once per refused command
  and once per edge. Named for the same report, not a row.

## Side findings

No bug was found while playing the flows. Three notes for the documentation step:

- `docs/debug.md` does not list three lines the addon writes: `popup drag refused: in combat`
  (`modules/FrameLayout.lua:214`), `preview not shown` (`modules/Frame.lua:1198`) and the held sample
  (`modules/Frame.lua:1165`). It also leaves out the library's `[Cfg] opened`.
- `docs/debug.md:19` names an old document of the library's console (minor 24). The vendored copy is minor 28.
- `docs/debug.md` has a list of what stays quiet, and no `## Not traced on purpose` heading. DC-9 would add it.
