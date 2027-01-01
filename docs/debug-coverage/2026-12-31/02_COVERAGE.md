# WhatGroup: debug coverage, coverage and counts, 2026-12-31

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Launcher]` | `identity`, `registration`, `launcher` | |
| F2 off and on | `[Set]`, `[Lifecycle]`, `[Capture] wiped`, `[Frame]` | `identity` | |
| F3 apply | `[Apply]`, `[Capture]` | `capture` | |
| F4 answers | `[LFG]`, `[Capture]`, `[Invite]` | `capture` | |
| F5 join | `[Roster]`, `[Notify]` | `pending`, `group` | |
| F6 notice | `[Notify]` | `settings`, `pending` | |
| F7 popup opened | `[Frame]`, `[TIMING]` | `popup`, `timing` | |
| F8 put away, brought back | `[Frame]`, on change | `popup` | |
| F9 teleport | `[Frame]` | `teleport` | |
| F10 chat link | `[ChatLink]` | `registration` | |
| F11 settings | `[Set]` | `settings` | |
| F12 profile | `[Profile]`, `[Set]` | `identity` | |
| F13 held work | `[Frame]` | `popup` | |
| F14 position and size | `[Frame]` refusals | `popup` | a locked popup writes nothing; the report shows `locked` |
| F15 test mode | `[Test]`, `[Set]` | `identity`, `popup` | |
| F16 key | `[Frame]`, through the popup or its refusal | none | |
| F17 commands | the library's `[Cmd]`, `[Frame]`, `[Set]` | none | a mistyped word after `/wg test` or `/wg debug`, answered in chat; not proposed |
| F18 skin picker | held and flushed, then test mode's lines | `skin.pickerSeen` in `settings` | the notice waiting in combat, queued behind another addon: ruled untraced on 2026-12-31 (`docs/debug.md`, *Not traced on purpose*) |
| F19 errors | once per error | none | |

Safety: values go to the console as arguments and through its secret-safe path, and the suite plays secret-like values in
the trace and in the report. No line holds a BattleTag or message text. Leader and character names are allowed. The
addon builds no debug text while logging is off.

## Bug reports tried

The repository has one bug on its list, closed: where the popup's position is saved (#20). The CurseForge journal holds no
comments for this addon. The other reports are the ones its flows make likely.

| Report | From the log and the report today |
|---|---|
| "The popup forgets where I put it" (#20) | Yes. The report prints the saved and the live position. |
| "I joined a group and nothing appeared" | Yes. Each way out has a line: not captured, no id, not in a group, notice off, popup off, held by test mode, declined, held by combat. |
| "The teleport button does nothing" | Yes. Not learned, on cooldown, no spell, and a spell the client gave no name for each read differently. |
| "The popup shows the wrong role" or "no role" | Yes. The accepted line gives the captured role, and the report gives the application's, the offered and the assigned one. |
| "It says Unknown for the dungeon" | Yes. A line says when the client has no data for the activity; without that line, the activity has no map. |
| "The popup vanished in the fight" | Yes. One line per change, with the setting that caused it. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. The first two columns are
the session of 2026-12-30, on the tree before the nine rows were built and after them.

| | Before | After | With today's additions |
|---|---|---|---|
| Lines in a normal session (steps 1 to 3) | 103 | 104 | 115 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 | 0 |
| Lines in the report, sample data, of 1200 allowed | 49 | 50 | 50 |
| Lines in the report, stood down | 44 | 42 | 42 |
| Lines written with logging off | 0 | 0 | 0 |
| `tostring` calls the addon makes for a debug call with logging off | 8 | 0 | 0 |

Today's session also deletes a profile through the handler (1 line), opens a popup whose teleport has no name (4) and
plays two verbs and the key under a performance capture (6): 11 lines more. The whole path from applying to the popup is
still 12 lines. Test mode, the preview and the skin picker were played apart: 28 and 7 lines. The steady state is 100
roster updates, 100 fights with the popup open, 100 seconds of a teleport's cooldown, and 100 clicks on other links with
the panel redrawn.

The report was 48 lines on 2026-12-30. LibKa0s v1.151.0 added one, its longer list of library files.

With logging off, every place that still makes text was looked up. The addon's are chat, the popup's own text, the
settings check and the names built at load. The library's timer, command and lifecycle lines are the ones reported to
LibKa0s from the last bundle (L-1), and its at-enable queue makes text early by design.

**Not measured:** a drag, the teleport button's press, copying and resetting a profile, and a refused event. The suite
covers the press, the profile lines and the refused event. The drag's refusal was read in the code. The kit's fake
database does not announce a deletion, so the script calls the handler with the arguments AceDB passes. In game,
Blizzard's own order of roster and invite events can differ.

The gate before the bundle: 1252 passed, 0 failed, 1 skipped, at one job and at four; luacheck 0 warnings, 0 errors; the
offline budgets 0 over; the seed tool's 26 tests pass.

## The measuring script

Save it outside the repository and run it from the addon's root:
`~/.claude/dev-copilot/bin/ka0s-bounded lua <file>`. `DUMP=1` prints every line. It is the script of 2026-12-30 with steps
3g and 3h, the deletion's handler and the raid sample added.

```lua
-- Run from the addon's root: ka0s-bounded lua measure.lua. Counts come from the kit's fakes.
local realFormat, realConcat, realTostring = string.format, table.concat, tostring
local sites, counting = {}, false
local function note(what)
    if not counting then return end
    counting = false
    local where
    for lvl = 3, 9 do
        local i = debug.getinfo(lvl, "Sl")
        if not i then break end
        local s = i.short_src
        if s:find("^%.?/?core/") or s:find("^%.?/?modules/") or s:find("^%.?/?settings/")
            or s:find("DebugLog", 1, true) or s:find("LibKa0s/Slash.lua", 1, true)
            or s:find("LibKa0s/Lifecycle.lua", 1, true) or s:find("LibKa0s/Launcher.lua", 1, true) then
            where = s:gsub("^%./", "") .. ":" .. i.currentline
            break
        end
    end
    if where then
        local k = what .. "  " .. where
        sites[k] = (sites[k] or 0) + 1
    end
    counting = true
end
string.format = function(...) note("format"); return realFormat(...) end
table.concat = function(...) note("concat"); return realConcat(...) end
_G.tostring = function(...) note("tostring"); return realTostring(...) end

local Kit = dofile("tests/_kit/framework.lua")
local mockf = dofile("tests/wow_mock.lua")
local load = dofile("tests/loader.lua")(".", mockf)

local function session(logging, dump)
    local NS, _, m = load({})
    local A = NS.addon
    local D = NS.DebugLog
    local function H() return A.Settings.Helpers end
    local last, total, rows = 0, 0, {}
    local function mark(name)
        local n = #D.buffer
        rows[#rows + 1] = { name, n - last }
        if dump then
            print("--- " .. name .. " (" .. (n - last) .. ")")
            for i = last + 1, n do print(D.buffer[i]) end
        end
        last = n
    end
    local function ev(e, ...) m.__fireEvent(e, ...) end
    local function group(on) m.inGroup = on; ev("GROUP_ROSTER_UPDATE") end
    local function status(id, s) ev("LFG_LIST_APPLICATION_STATUS_UPDATED", id, s) end
    local function listing(id, act)
        m.searchResults[id] = { name = "Stonevault +10", leaderName = "Leader-Realm", numMembers = 3,
            activityIDs = act and { act } or {}, playstyle = 3 }
    end
    local function apply(id) for _, f in ipairs(m.hooks.ApplyToGroup or {}) do f(id, true, false, true) end end
    local function timers() for _ = 1, 3 do m.__fireTimers() end
        local q = m.timers; m.timers = {}; for _, f in ipairs(q) do f() end end

    local picker = NS.MaybeShowSkinPicker
    NS.MaybeShowSkinPicker = function() end   -- the first-run picker is played apart, in step 5
    A:OnInitialize(); A:OnEnable()
    timers()
    if logging then D:SetEnabled(true) end
    mark("1 login, then debug on")

    m.activities[2516] = { fullName = "Dungeons > The Stonevault", activityName = "The Stonevault",
        maxNumPlayers = 5, isMythicPlusActivity = true, categoryID = 1, mapID = 2652, shortName = "Mythic+" }
    m.knownSpells[445269] = true
    listing(100, 2516); m.applications[7] = 100; m.applicationRoles[7] = "HEALER"
    apply(100); status(7, "applied"); status(7, "invited"); status(7, "inviteaccepted")
    group(true); timers()
    mark("2a apply, invited, accepted, joined, notice and popup")
    A:ToggleFrame()
    mark("2b popup closed")
    for _, f in ipairs(m.hooks.SetItemRef or {}) do f("WhatGroup:show") end
    A:OnSetItemRef()
    mark("2c details link clicked, popup opens")
    A:ToggleFrame(); group(false)
    mark("2d popup closed, group left")
    A:OnSetItemRef()
    A:OnSlashCommand("show")
    mark("2e link and /wg show with nothing captured")
    apply(999)
    mark("2f apply: the search result is gone")
    listing(101, nil); m.applications[8] = 101; apply(101); status(8, "applied"); status(8, "declined_full")
    mark("2g apply to a listing with no activity, declined")
    listing(102, 4242); m.applications[9] = 102; apply(102); status(9, "applied"); status(9, "timedout")
    mark("2h apply, the client has no data for the activity, timed out")
    status(10, "applied"); status(10, "inviteaccepted")
    mark("2i accepted with nothing captured, not grouped")
    group(true); group(false)
    mark("2j joined without the group finder, and left")
    local G = m.C_LFGList.GetApplicationInfo
    m.C_LFGList.GetApplicationInfo = function() error("bridge broke", 0) end
    status(11, "applied"); m.C_LFGList.GetApplicationInfo = G
    mark("2k the client raises on an application")
    H().Set("notify.enabled", false); H().Set("frame.autoShow", false)
    listing(103, 2516); m.applications[12] = 103; apply(103); status(12, "applied"); status(12, "inviteaccepted")
    group(true); timers(); group(false)
    H().Set("notify.enabled", true); H().Set("frame.autoShow", true)
    mark("2l joined with the notice and the popup turned off")
    -- the teleport ends: not learned, on cooldown, no name
    A.pendingInfo = { title = "T", leaderName = "L", activityID = 2516, mapID = 2652, fullName = "", shortName = "" }
    m.knownSpells[445269] = nil; A:ShowFrame(); A:ToggleFrame()
    m.knownSpells[445269] = true
    m.spellCooldowns[445269] = { startTime = m.now - 60, duration = 3600, isEnabled = true, modRate = 1 }
    A:ShowFrame(); A:ToggleFrame(); m.spellCooldowns[445269] = nil
    mark("2m teleport not learned, then on cooldown")
    H().Set("visibility", "inCombat"); A:ShowFrame()
    mark("2n the visibility gate declines the popup")
    H().Set("visibility", "always"); A:ShowFrame(); A:ToggleFrame()
    m.combat = true; ev("PLAYER_REGEN_DISABLED"); A:ShowFrame(); m.combat = false; ev("PLAYER_REGEN_ENABLED")
    A:ToggleFrame()
    mark("2o the popup asked for in combat")

    A:OnSlashCommand("config")
    A:OnSlashCommand("debug"); A:OnSlashCommand("debug")
    mark("3a settings and console opened")
    H().Set("notify.delay", 2)
    mark("3b one setting changed")
    A:ShowFrame(); m.combat = true; ev("PLAYER_REGEN_DISABLED"); m.combat = false; ev("PLAYER_REGEN_ENABLED"); A:ToggleFrame()
    mark("3c combat in and out, popup open")
    A:OnSlashCommand("disable")
    m.frames[NS.TOGGLE_BUTTON].__scripts.OnClick(m.frames[NS.TOGGLE_BUTTON])
    apply(100); A:OnSlashCommand("enable")
    mark("3d turned off, key pressed, an apply, turned on")
    A.db:SetProfile("Alt"); A.db:SetProfile("Default")
    mark("3e profile switched and back")
    A.db:DeleteProfile("Alt")
    A:OnProfileDeleted("OnProfileDeleted", A.db, "Alt")   -- the fake database never announces it
    mark("3f profile deleted")
    -- new on 2026-12-31: what the changes since the last bundle added
    local gsn = NS.Compat.GetSpellName
    NS.Compat.GetSpellName = function() return nil end
    A.pendingInfo = { title = "T", leaderName = "L", activityID = 2516, mapID = 2652, fullName = "", shortName = "" }
    A:ShowFrame(); A:ToggleFrame(); NS.Compat.GetSpellName = gsn
    mark("3g a known teleport the client gives no name for")
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    A:OnSlashCommand("show"); A:OnSlashCommand("lock")
    m.frames[NS.TOGGLE_BUTTON].__scripts.OnClick(m.frames[NS.TOGGLE_BUTTON])
    NS.Lifecycle:Release(NS.HOLD_PERF)
    mark("3h feature verbs and the key under a performance capture")
    total = #D.buffer

    -- steady state
    group(true)
    A.pendingInfo = { title = "T", leaderName = "L", activityID = 2516, mapID = 2652, fullName = "", shortName = "" }
    m.spellCooldowns[445269] = { startTime = m.now - 60, duration = 7200, isEnabled = true, modRate = 1 }
    A:ShowFrame()
    mark("(set up for the steady state)")
    for _ = 1, 100 do ev("GROUP_ROSTER_UPDATE") end
    mark("4a 100 roster updates")
    for _ = 1, 100 do m.combat = true; ev("PLAYER_REGEN_DISABLED"); m.combat = false; ev("PLAYER_REGEN_ENABLED") end
    mark("4b 100 fights")
    for _ = 1, 100 do m.now = m.now + 1; m.__fireTimers() end
    mark("4c 100 cooldown ticks")
    for _ = 1, 100 do for _, f in ipairs(m.hooks.SetItemRef or {}) do f("item:1") end; H().RefreshAll() end
    mark("4d 100 other links and panel refreshes")
    A:ToggleFrame()
    mark("(closed)")
    A:OnSlashCommand("test"); A:OnSlashCommand("test"); A:OnSlashCommand("test sparse"); A:OnSlashCommand("test raid"); A:OnSlashCommand("test off"); A:RunTest()
    A:ToggleFrame()
    mark("5a test mode, apart")
    NS.MaybeShowSkinPicker = picker
    m.combat = true; NS.MaybeShowSkinPicker(); m.combat = false; ev("PLAYER_REGEN_ENABLED")
    mark("5b the first-run skin picker, asked for in combat, apart")
    return NS, rows, total, m
end

counting = false
local NS, rows, total, m = session(true, os.getenv("DUMP"))
print("== logging on")
for _, r in ipairs(rows) do print(realFormat("%4d  %s", r[2], r[1])) end
print("steps 1 to 3", total)

local function report(what)
    local r = NS.DebugLog:BuildDiagnostics()
    local by, order, cur = {}, {}, nil
    print("== report, " .. what .. ": " .. #r.lines .. " lines, capped=" .. realTostring(r.capped))
    if os.getenv("DUMP") then for _, l in ipairs(r.lines) do
        print(type(l) == "table" and (realTostring(l.tag or l[1]) .. " | " .. realTostring(l.msg or l.text or l[2])) or l) end end
    if NS.Diagnostics and what:find("sample") then
        for _, s in ipairs(NS.Diagnostics.Sections()) do
            local n = 0
            local o = setmetatable({}, { __index = function(_, k)
                if k == "readable" then return function() return true end end
                return function() n = n + 1 end end })
            pcall(s[2], o); print("   writer calls", s[1], n)
        end
    end
end
NS.addon.pendingInfo = NS.addon:SampleInfo()
report("sample data")
NS.addon:OnSlashCommand("disable"); report("stood down")

counting = true
local NS2 = session(false)
counting = false
print("== logging off: buffer " .. #NS2.DebugLog.buffer)
local keys = {}
for k in pairs(sites) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do print(sites[k], k) end
```
