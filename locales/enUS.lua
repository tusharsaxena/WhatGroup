-- locales/enUS.lua
-- Localization shell. Loaded first among the addon files (the `# Locales`
-- section precedes `# Core`, toc-file-§5 / WG-14) so every later file can
-- route its user-facing literals through NS.L[...].
--
-- English-only is a deliberate project stance (see docs/scope.md), but the
-- Ka0s Standard (localization-§3) still mandates a locale MODULE so strings are never
-- hardcoded at the call site and never sourced from Blizzard `_G` globals
-- as a substitute. NS.L carries a fall-back metatable: any missing key
-- returns the key itself, so routing a literal through L[...] is behavior-
-- preserving even before a translation exists. A future translator copies
-- this file, changes the right-hand values, and gates it with
-- `if GetLocale() ~= "<locale>" then return end`.
--
-- Playstyle enum VALUES still source Blizzard's own localized
-- GROUP_FINDER_GENERAL_PLAYSTYLE1..4 globals (WhatGroup.lua) — those are
-- Blizzard's strings, not the addon's, so they stay on the Blizzard side.
--
-- SCOPE: the player-facing surfaces route through L — the join notification,
-- the popup dialog, the command descriptions, the library-absent line that
-- `/wg enable`, `/wg disable` and `/wg test` print when LibKa0s did not load,
-- and the reset confirmation. Slash-CLI diagnostics ("unknown command",
-- "Usage: …", "debug logging ON/OFF") are deliberately NOT routed: they are
-- developer/power-user feedback for the `/wg` command line, not chrome a
-- translator would localize. Keeping them out keeps this table focused on the
-- strings a player actually reads. So are the library's own strings: the
-- "Defaults" button and the combat-refusal notice (LibKa0s-Options-1.0), the
-- launcher tooltip's frame of words (LibKa0s-Launcher-1.0's lib.STRINGS), and
-- the help header and the disabled-addon refusal (slash-commands-§2), which is
-- LibKa0s-Slash-1.0's DISABLED_LINE_FORMAT built by Sl:DisabledLine (the
-- degraded stub in settings/Slash.lua prints the same bytes). LibKa0s authors
-- those, and a copy here would be a second source of truth that drifts.
--
-- That partial routing is a RATIFIED deviation from localization-§3's routing
-- SHOULD, not an oversight — see `## Documented deviations` in
-- docs/ARCHITECTURE.md, whose re-check trigger is the first non-English locale
-- file. A key with no L[...] reader is a defect either way: it tells a
-- translator a surface is covered when it is not. This table therefore holds
-- only keys something actually looks up.

local _, NS = ...

local L = setmetatable({}, {
    __index = function(_, k) return k end,
})
NS.L = L

-- ---------------------------------------------------------------------------
-- Strings
-- ---------------------------------------------------------------------------
-- Keep the right-hand side identical to the key: the key IS the English
-- phrase, the fall-back metatable already returns it, and these explicit
-- rows exist so a translator has the full surface in one place.

-- Chat notification
L["You have joined a group!"] = "You have joined a group!"
L["Group:"]                   = "Group:"
L["Instance:"]                = "Instance:"
L["Type:"]                    = "Type:"
L["Leader:"]                  = "Leader:"
L["Role:"]                    = "Role:"
L["Playstyle:"]               = "Playstyle:"
L["Teleport:"]                = "Teleport:"
L["[Click here to view details]"] = "[Click here to view details]"
L["(not learned)"]            = "(not learned)"
L["(on cooldown)"]            = "(on cooldown)"
L["On cooldown"]              = "On cooldown"
L["Teleport spell not learned"] = "Teleport spell not learned"
L["Unknown"]                  = "Unknown"

-- Popup dialog
L["WhatGroup"]                = "WhatGroup"
L["Group Info"]               = "Group Info"
L["Close"]                    = "Close"
-- The popup's header lock mark (modules/FrameLayout.lua): what a click does, by the lock's state.
L["Lock the popup in place"]  = "Lock the popup in place"
L["Unlock the popup so it can be dragged"] = "Unlock the popup so it can be dragged"
L["No data"]                  = "No data"

-- Group-type labels (GetGroupTypeLabel)
L["Mythic+"]                  = "Mythic+"
L["Raid (Current)"]           = "Raid (Current)"
L["Heroic Raid"]              = "Heroic Raid"
L["PvP"]                      = "PvP"
L["Dungeon"]                  = "Dungeon"
L["Raid"]                     = "Raid"
L["Group"]                    = "Group"

-- Settings panel: the landing page's own heading and the Profiles page's label
-- (settings/Profiles.lua). Three former rows were dropped as unroutable rather
-- than left as keys nothing reads:
-- "Ka0s WhatGroup" is the brand (the TOC Title and the Blizzard category label,
-- not prose); "General" is simultaneously the page id, the schema `group` key
-- and the subcategory label, so translating the display copy alone would
-- silently unmatch the schema; "Defaults" is the library's DEFAULTS_LABEL, not
-- a string this addon authors.
L["Slash Commands"]           = "Slash Commands"
L["Profiles"]                 = "Profiles"

-- StaticPopup / reset
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."] =
    "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."
L["all settings reset to defaults"] = "all settings reset to defaults"

-- Slash command descriptions (settings/Slash.lua's COMMANDS table). The help
-- HEADER is no longer routed through here: LibKa0s-Slash-1.0 composes it from
-- the addon's version and its slash alias, and translating it would mean
-- overriding the library's HELP_HEADER through a descriptor `L` — which is a
-- decision for a translator to take, not a string this file can hold.
L["List available commands"]  = "List available commands"
L["Show the group info popup again"] = "Show the group info popup again"
L["Toggle test mode (sample group info on the popup) — `/wg test on|off`; `/wg test sparse` holds the sample with empty rows; `/wg test long` holds the sample with the longest values; `/wg test raid` holds a raid sample; `/wg test notify [sparse|long|raid]` runs the join notice + popup once"] =
    "Toggle test mode (sample group info on the popup) — `/wg test on|off`; `/wg test sparse` holds the sample with empty rows; `/wg test long` holds the sample with the longest values; `/wg test raid` holds a raid sample; `/wg test notify [sparse|long|raid]` runs the join notice + popup once"
L["Lock the group info popup in place"] = "Lock the group info popup in place"
L["Unlock the group info popup so it can be dragged"] = "Unlock the group info popup so it can be dragged"
L["Open the Ka0s WhatGroup settings"] = "Open the Ka0s WhatGroup settings"
-- The reserved `skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every host.
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"
L["Enable the addon"]         = "Enable the addon"
L["Disable the addon"]        = "Disable the addon"
L["Print the addon version"]  = "Print the addon version"
L["List every setting and its current value"] = "List every setting and its current value"
L["Print a setting's current value — `/wg get <path>`"] =
    "Print a setting's current value — `/wg get <path>`"
L["Set a setting — `/wg set <path> <value>` (try /wg list)"] =
    "Set a setting — `/wg set <path> <value>` (try /wg list)"
L["Reset one setting to its default — `/wg reset <path>`"] =
    "Reset one setting to its default — `/wg reset <path>`"
L["Reset this profile to defaults"] = "Reset this profile to defaults"
L["List profiles, or switch to one: profile <name>"] =
    "List profiles, or switch to one: profile <name>"
L["Open/close the debug window — `/wg debug on|off` toggles logging, `/wg debug diagnostics` writes the report"] =
    "Open/close the debug window — `/wg debug on|off` toggles logging, `/wg debug diagnostics` writes the report"
L["Write the diagnostics report to the debug console"] =
    "Write the diagnostics report to the debug console"

-- The diagnostics report's one chat line (debug-logging-§14). core/DebugLogSetup.lua hands it to the
-- console through a PLAIN descriptor `L`, never this table, so it is the only console string routed here.
L["Diagnostic report written to the debug console: %d lines. Use Copy to share it."] =
    "Diagnostic report written to the debug console: %d lines. Use Copy to share it."

-- Slash / hint messages
L["No group info available. Use |cffFFFF00/wg test|r to preview."] =
    "No group info available. Use |cffFFFF00/wg test|r to preview."
L["Group info no longer available — captures clear on group-leave or |cffFFFF00/reload|r. Use |cffFFFF00/wg test|r to preview."] =
    "Group info no longer available — captures clear on group-leave or |cffFFFF00/reload|r. Use |cffFFFF00/wg test|r to preview."
L["Popup deferred until combat ends."] = "Popup deferred until combat ends."

-- The skin seam's one reload line (core/SkinSetup.lua): a profile event leaving an EllesmereUI that
-- painted this session.
L["Reload your interface (/reload) to finish changing the skin."] =
    "Reload your interface (/reload) to finish changing the skin."

-- The Show window key binding (modules/Frame.lua, launcher-§6): the action's label on Options ->
-- Keybindings, in this addon's own section, and on the General page's Keybindings tab
-- (options-ui-§20), plus that tab row's tooltip (NS.BINDINGS). The section title is the brand,
-- which is not translated.
L["Toggle group popup"] = "Toggle group popup"
L["Shows or hides the group popup."] = "Shows or hides the group popup."

-- The perf-hold refusal (slash-commands-§7, *Which refusal, by hold*). The collection's wording,
-- verbatim, trailing period and all; it names no command because the capture ends by itself.
-- Printed by NS.StandDownRefusal (core/LifecycleSetup.lua).
L["Not available during a performance capture."] = "Not available during a performance capture."

-- The library-absent line (options-ui-§1 route (b), the owner's ruling on WhatGroup#22). On a load
-- without LibKa0s the Master controls rows are not composed, so `/wg enable`, `/wg disable` and
-- `/wg test` have no row to write; each says so, naming itself. `/wg profile` says it too: with
-- no library there is no store adapter to trust. One sentence, one placeholder.
L["%s is unavailable: the LibKa0s library did not load."] =
    "%s is unavailable: the LibKa0s library did not load."

-- Test mode (modules/Frame.lua)
L["Test mode on — the popup shows sample group info. Drag its title bar to place it."] =
    "Test mode on — the popup shows sample group info. Drag its title bar to place it."
L["Test mode off"] = "Test mode off"
L["Test mode off — combat started"] = "Test mode off — combat started"
L["cannot start test mode during combat"] = "cannot start test mode during combat"

-- Test mode's marker (modules/FrameLayout.lua, preview-mode): the amber strip's line, the strip's
-- right-click row, and the title word a load with no Widgets library shows instead.
L["TEST MODE: sample group info, not a real group."] = "TEST MODE: sample group info, not a real group."
L["End test mode"] = "End test mode"
L["Test mode"] = "Test mode"
-- The one-shot preview's marker (modules/FrameLayout.lua, TS2-1 of docs/test-sim/2026-12-16/):
-- `/wg test notify` and the Test notification button's strip line, its right-click row, and the
-- title word a load with no Widgets library shows instead.
L["PREVIEW: sample group info from a test notification, not a real group."] =
    "PREVIEW: sample group info from a test notification, not a real group."
L["End preview"] = "End preview"
L["Preview"] = "Preview"
-- `/wg test sparse` (settings/Slash.lua, TS-2): the held state word's one line.
L["Test mode holds the sparse sample: the rows a capture can leave empty."] =
    "Test mode holds the sparse sample: the rows a capture can leave empty."
L["Test mode holds the long sample: the longest title and instance path, to check where they cut off."] =
    "Test mode holds the long sample: the longest title and instance path, to check where they cut off."
L["Test mode holds the raid sample: a current raid with no teleport."] =
    "Test mode holds the raid sample: a current raid with no teleport."
