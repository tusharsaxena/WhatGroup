-- tests/test_libka0s_degraded.lua — the install with LibKa0s missing: every seam answers rather than
-- errors, the stored profile keeps its shape, and each lost surface says so (testing-§8). Split out
-- of tests/test_libka0s.lua, which keeps the wiring of the library that is present.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local body = f:read("*a")
    f:close()
    return body
end

-- ---------------------------------------------------------------------------
-- The degraded install — the library genuinely absent
-- ---------------------------------------------------------------------------
--
-- Loaded with the file MISSING, never by hand-stubbing the namespace member under test
-- (testing-§8). Core.lua absent means every other major returns before LibStub:NewLibrary too, so
-- this is the whole-library-missing scenario as well as the Core one.

local NO_LIBKA0S = {
    "libs/LibKa0s/Core.lua", "libs/LibKa0s/Env.lua", "libs/LibKa0s/Compat.lua",
    "libs/LibKa0s/Bus.lua", "libs/LibKa0s/Schema.lua", "libs/LibKa0s/Pool.lua",
    "libs/LibKa0s/Item.lua", "libs/LibKa0s/Media.lua", "libs/LibKa0s/Widgets.lua",
    "libs/LibKa0s/DebugLog.lua", "libs/LibKa0s/Slash.lua",
    "libs/LibKa0s/Options.lua", "libs/LibKa0s/OptionsWidgets.lua",
    "libs/LibKa0s/OptionsCompose.lua",
    "libs/LibKa0s/OptionsScroll.lua", "libs/LibKa0s/Perf.lua", "libs/LibKa0s/PerfPanel.lua",
}

test("degraded: the addon loads with LibKa0s absent", function()
    local NS, env = T.newAddon{ skip = NO_LIBKA0S }
    assertNil(env.LibStub("LibKa0s-Core-1.0", true), "the library really is absent")
    assertEqual(type(NS.Print), "function", "the printer still answers")
    assertEqual(type(NS.SafeToString), "function", "the stringifier still answers")
end)

test("degraded: the cause clause is published on BOTH paths", function()
    -- Every later seam appends its own consequence to this one sentence, so it has to exist even
    -- when the library is present.
    local withLib = T.newAddon()
    local withOut = T.newAddon{ skip = NO_LIBKA0S }
    assertEqual(withLib.LIBKA0S_MISSING, withOut.LIBKA0S_MISSING)
    assertTrue(withLib.LIBKA0S_MISSING:find("LibKa0s", 1, true) ~= nil, "it names the library")
    assertTrue(withLib.LIBKA0S_MISSING:find("libs/LibKa0s", 1, true) ~= nil,
        "and where it was expected")
end)

test("degraded: the printer announces the absence exactly ONCE, then prints normally", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.Print("first")
    NS.Print("second")
    NS.Print("third")
    local notices = 0
    for _, line in ipairs(mock.prints) do
        if line:find("running on reduced built-in fallbacks", 1, true) then notices = notices + 1 end
    end
    assertEqual(notices, 1, "one notice, not one per line and not none")
    assertTrue(mock.prints[1]:find(NS.LIBKA0S_MISSING, 1, true) ~= nil,
        "the notice carries the shared cause clause verbatim")
    assertTrue(mock.prints[#mock.prints]:find("third", 1, true) ~= nil,
        "and the line the user asked for still lands")
end)

test("degraded: the fallback printer still degrades a secret in place", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.Print("value:", {})
    assertTrue(mock.prints[#mock.prints]:find("<secret>", 1, true) ~= nil)
end)

test("degraded: every DebugLog member the addon calls still answers", function()
    -- The stub has to cover the whole surface, not the members that happened to be convenient:
    -- `/wg debug`, the panel's console checkbox and every NS.Debug trace site reach it.
    local NS = T.newAddon{ skip = NO_LIBKA0S }
    for _, member in ipairs({
        "Add", "Debug", "Clear", "Show", "Hide", "Toggle", "IsShown", "IsEnabled",
        "RefreshHeader", "ShowCopy", "UpdateScrollBar", "UpdateStatus", "BufferSize",
        "LastLine", "FindLine", "CopyText", "MakeCloseButton", "SetEnabled", "ConsoleCheckbox",
        "Text",
    }) do
        assertEqual(type(NS.DebugLog[member]), "function", "the stub does not answer " .. member)
    end
    assertEqual(type(NS.DebugLog.buffer), "table", "and the buffer every test reads is present")
    assertEqual(NS.Debug, NS.DebugLog.Debug, "the sink is still bound bare")
end)

test("degraded: a report goes to chat with no pointer, line for line (LibKa0s#79, D9)", function()
    -- DebugLog version-23.11.1.5-docs.md, "What a host owes at its re-vendor" (D9): without the
    -- library there is no console, and a report is the read-out the player asked for by name, so
    -- the stub streams each line to chat, prints no pointer, and answers the line count.
    -- red under: a stub Report that writes nothing and returns 0.
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.Print("prime")  -- spend the one library-absent notice before counting
    local before = #mock.prints
    local n = NS.DebugLog:Report("Report", "sample", function(out)
        out("first line")
        out(42)
    end)
    assertEqual(n, 2, "it answers the number of lines it wrote")
    assertEqual(#mock.prints - before, 2, "one chat line per report line, and no pointer")
    assertTrue(mock.prints[before + 1]:find("first line", 1, true) ~= nil, "the first line lands")
    assertTrue(mock.prints[before + 2]:find("42", 1, true) ~= nil,
        "a non-string line goes through the stringifier")
    for i = before + 1, #mock.prints do
        assertNil(mock.prints[i]:find("debug console", 1, true), "no console pointer is printed")
    end
end)

test("degraded: a report body that writes nothing prints nothing (LibKa0s#79)", function()
    -- A refusal or usage line inside a report verb is said by the verb itself; the seam adds nothing.
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.Print("prime")
    local before = #mock.prints
    assertEqual(NS.DebugLog:Report("Report", "empty", function() end), 0)
    assertEqual(NS.DebugLog:Report("Report", "no body"), 0, "a missing body is not an error")
    assertEqual(#mock.prints, before, "and nothing reached chat")
end)

test("degraded: Serialize answers one line (LibKa0s#79, D9)", function()
    local NS = T.newAddon{ skip = NO_LIBKA0S }
    local lines = NS.DebugLog:Serialize({ a = 1 })
    assertEqual(type(lines), "table")
    assertEqual(#lines, 1, "a table serializes to one line")
    assertEqual(lines[1], "<table>", "and that line says it was a table")
    local scalar = NS.DebugLog:Serialize("word")
    assertEqual(#scalar, 1)
    assertEqual(scalar[1], "word", "a scalar serializes to itself")
end)

test("degraded: the console stub copies NO library formatter", function()
    -- debug-logging-§3: hand-copying the exact color codes whose seven-way drift the extraction
    -- exists to end is the one duplicate the standard most specifically forbids. The stub must not
    -- carry FormatPlain/FormatColored at all.
    local NS = T.newAddon{ skip = NO_LIBKA0S }
    assertNil(NS.DebugLog.FormatPlain, "the stub must not reimplement the plain formatter")
    assertNil(NS.DebugLog.FormatColored, "nor the colored one")
    local src = readFile("core/DebugLogSetup.lua")
    assertNil(src:match("6f8faf"), "no console color code may appear in the seam file")
    assertNil(src:match("c9a66b"), "nor the tag color")
end)

test("degraded: every HAND-WRITTEN schema row survives the options library's absence (options-ui-§1)",
function()
    -- The MUST behind the load-completing stub, and it has to be MEASURED rather than reasoned
    -- about: a page file that touched a helper inside a schema-row literal at file load would raise
    -- with the member nil, its rows would never register, and a third of the schema would vanish —
    -- taking list/get/set/reset and the profile defaults with it, silently.
    --
    -- It used to compare the two ROW COUNTS outright, and that stopped being the right assertion
    -- when the Master controls block became composed (options-ui-§15): those six rows are the
    -- library's to emit, so they are legitimately absent when the library is. What is NOT allowed
    -- to change is everything else — settings/Schema.lua's own rows, in order — and the case is
    -- narrowed to exactly that rather than relaxed to a count that would wave a real half-load
    -- through.
    --
    -- The Window tab's four rows (LibKa0s v1.134.0 and v1.148.0, O.FadeRows) are the library's to emit
    -- too, so they join the composed block as legitimately absent; every other row stays, in order.
    --
    -- red under: settings/Schema.lua calling any Helpers member inside a row literal (the rows
    -- after it vanish), or settings/Panel.lua splicing the composed block anywhere but the head.
    local full    = T.newAddon()
    local without = T.newAddon{ skip = NO_LIBKA0S }
    assertTrue(#full.addon.Settings.Schema > 0, "there is a schema to compare")

    local LIBRARY_GROUPS = { ["Master controls"] = true, Window = true }
    local composed, windowRows, hand = 0, 0, {}
    for _, row in ipairs(full.addon.Settings.Schema) do
        if row.group == "Master controls" then composed = composed + 1 end
        if row.group == "Window" then windowRows = windowRows + 1 end
        if not LIBRARY_GROUPS[row.group] then hand[#hand + 1] = row.path end
    end
    assertTrue(composed > 0, "the composed block is in the full schema")
    assertEqual(windowRows, 4, "the Window tab's four library rows are in the full schema")
    assertEqual(#without.addon.Settings.Schema, #full.addon.Settings.Schema - composed - windowRows,
        "exactly the composed block and the Window rows are missing — nothing else")

    for i = 1, #without.addon.Settings.Schema do
        assertEqual(without.addon.Settings.Schema[i].path, hand[i], "row " .. i .. " differs")
    end
end)

test("degraded: the STORED profile is the same shape with the library absent", function()
    -- The half of the case above that the row counts used to carry. A composed row is a row the
    -- degraded load does not have, so a schema-only BuildDefaults would hand AceDB a profile with
    -- no `enabled` key at all — which reads as false and turns the addon off for exactly the
    -- install that is already missing a library. settings/Schema.lua seeds from defaults/Profile.lua
    -- first for this reason, and this is the assertion that says so.
    --
    -- red under: BuildDefaults dropping the NS.C seed and walking the schema alone.
    local full    = T.newAddon()
    local without = T.newAddon{ skip = NO_LIBKA0S }
    local a = full.addon.Settings.BuildDefaults().profile
    local b = without.addon.Settings.BuildDefaults().profile

    local function sameShape(x, y, where)
        for k, v in pairs(x) do
            if type(v) == "table" then
                assertEqual(type(y[k]), "table", where .. k .. " is a table on both paths")
                sameShape(v, y[k], where .. k .. ".")
            else
                assertEqual(y[k], v, where .. k)
            end
        end
    end
    sameShape(a, b, "")
    sameShape(b, a, "")
end)

-- Written before the LibKa0s-Schema-1.0 adoption (WhatGroup#22) as the characterization of a path
-- the adoption moves, and REWRITTEN by it to the owner's ruling. On a library-absent load the
-- Master controls block is not composed (the hollow composer, options-ui-§1), so `enabled` and
-- `state.testMode` have NO schema row, and the schema seam -- the library's, or
-- settings/SchemaSetup.lua's host stub -- refuses a path no row declares. WhatGroup passes no
-- `writeThrough` list: that is options-ui-§1's route (b), the SHOULD deviation recorded in
-- docs/ARCHITECTURE.md. So the verbs say they are unavailable, in one line through L, raise no Lua
-- error, write nothing and acknowledge nothing.
--
-- red under: the pre-adoption seam, whose RawSet wrote the row-less path; or a verb that acks a
-- write that did not land.
local ABSENT = " is unavailable: the LibKa0s library did not load."

test("degraded: `/wg disable` and `/wg enable` print the library-absent line and write nothing "
     .. "(options-ui-§1, WhatGroup#22)", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    assertNil(NS.addon.Settings.Helpers.FindSchema("enabled"), "the composed row is absent here")
    for _, verb in ipairs({ "disable", "enable" }) do
        local ok, err = pcall(NS.addon.OnSlashCommand, NS.addon, verb)
        assertTrue(ok, "/wg " .. verb .. " raised: " .. tostring(err))
        local last = mock.prints[#mock.prints] or ""
        local want = "/wg " .. verb .. ABSENT
        assertEqual(last:sub(-#want), want, "the library-absent line names the verb")
        assertEqual(NS.addon.db.profile.enabled, true, "the stored switch did not move")
    end
end)

test("degraded: `/wg test on|off` print the library-absent line and move nothing", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    assertNil(NS.addon.Settings.Helpers.FindSchema("state.testMode"), "the composed row is absent here")
    for _, verb in ipairs({ "test on", "test off", "test", "test sparse", "test SPARSE", "test long" }) do
        local ok, err = pcall(NS.addon.OnSlashCommand, NS.addon, verb)
        assertTrue(ok, "/wg " .. verb .. " raised: " .. tostring(err))
        local last = mock.prints[#mock.prints] or ""
        local want = "/wg test" .. ABSENT
        assertEqual(last:sub(-#want), want, "the library-absent line names /wg test")
        assertTrue(NS.State.testMode ~= true, "test mode did not start")
        assertNil(mock.frames["WhatGroupFrame"], "the popup was not built")
    end
end)

test("degraded: `/wg test` with an unknown word prints its usage, not the library-absent line", function()
    -- AT-SF-2 pins the dispatch's order: an unknown word is answered with the usage before the
    -- library-absent guard is read, as it was before `runTest` took its verb table.
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    local mark = #mock.prints
    local ok, err = pcall(NS.addon.OnSlashCommand, NS.addon, "test bogus")
    assertTrue(ok, "/wg test bogus raised: " .. tostring(err))
    assertTrue(#mock.prints > mark, "something was printed")
    local first = mock.prints[mark + 1] or ""
    assertTrue(first:find("Usage: /wg test", 1, true) ~= nil, "the usage leads: " .. first)
    for i = mark + 1, #mock.prints do
        assertTrue(mock.prints[i]:find(ABSENT, 1, true) == nil, "no library-absent line")
    end
    assertTrue(NS.State.testMode ~= true, "test mode did not start")
end)

-- Slash minor 17 put CliProfile and ProfileSwitch on the live instance, so the stub owes both
-- (slash-commands-§1). With the library absent there is no store adapter to trust: both take
-- route (b), one library-absent line naming `/wg profile`, and no profile moves.
--
-- red under: a stub member that switches, raises, or says nothing.
test("degraded: `/wg profile`, CliProfile and ProfileSwitch print the library-absent line and "
     .. "switch nothing (Slash 17)", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    NS.addon.db:SetProfile("Alt")
    NS.addon.db:SetProfile("Default")
    local Sl = NS.SlashCommands
    local calls = {
        function() return Sl:CliProfile("Alt") end,
        function() return Sl:ProfileSwitch("Alt") end,
        -- and the COMMANDS row, the route a player takes, in both forms
        function() return NS.addon:OnSlashCommand("profile Alt") end,
        function() return NS.addon:OnSlashCommand("profile") end,
    }
    for i, call in ipairs(calls) do
        local mark = #mock.prints
        local ok, answer = pcall(call)
        assertTrue(ok, "stub member " .. i .. " raised: " .. tostring(answer))
        assertEqual(#mock.prints - mark, 1, "stub member " .. i .. " answers one line")
        local want = "/wg profile" .. ABSENT
        assertEqual(mock.prints[#mock.prints]:sub(-#want), want, "the line names /wg profile")
        assertEqual(NS.addon.db:GetCurrentProfile(), "Default", "no profile moved")
    end
    assertEqual(Sl:ProfileSwitch("Alt"), false, "ProfileSwitch answers false: nothing switched")
end)

-- options-ui-§1 keeps the global reset real in the stub. On this path H IS Settings.Helpers, the
-- table settings/Schema.lua already hung the host's RestoreAllDefaults on, so a stub that assigns
-- its own no-op wipes the real reset -- and both entry points (the direct call and `/wg resetall`'s
-- popup OnAccept body) then print success over an untouched profile.
--
-- red under: the stub assigning a no-op RestoreAllDefaults
test("degraded: Reset all settings still resets the profile (options-ui-§1)", function()
    local NS, env = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    NS.addon.db.profile.notify.delay = 7
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(NS.addon.db.profile.notify.delay, NS.C.notify.delay, "the direct call resets")

    -- And `/wg resetall` through the popup body, the path a user actually takes.
    NS.addon.db.profile.notify.delay = 7
    NS.addon:OnSlashCommand("resetall")
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertEqual(NS.addon.db.profile.notify.delay, NS.C.notify.delay, "the popup body resets")
end)

test("degraded: the settings stub carries no widget maker and no layout constant", function()
    -- options-ui-§1 forbids both outright: hand-copying the code whose drift the extraction ended
    -- is anti-patterns #47, and a host copy of a library constant is the copy that goes stale.
    local NS = T.newAddon{ skip = NO_LIBKA0S }
    local H = NS.addon.Settings.Helpers
    assertNil(H.ROW_VSPACER, "the stub must not carry the library's layout constants")
    assertNil(H.SECTION_HEADING_H)
    assertNil(H.BUTTON_PAIR_REL)
    -- The chrome band's three, added when the tabbed page landed. Named individually rather than
    -- left to the parity case's ignore list: that list says "live-only on purpose", this says
    -- "and here is the assertion that catches somebody copying the number in".
    assertNil(H.CHROME_GAP, "nor the chrome band's")
    assertNil(H.TAB_H)
    assertNil(H.BANNER_H)
    local src = readFile("settings/OptionsSetup.lua")
    local stub = src:match("if not lib then(.-)\r?\nend\r?\n")
    assertTrue(stub ~= nil, "the degraded branch is findable")
    assertNil(stub:match("AceGUI"), "the stub creates no widget")
    assertNil(stub:match("SetRelativeWidth"), "nor lays one out")
end)

test("degraded: the settings panel explains itself once at load and once per config", function()
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()          -- CreateOptionsPanel: the load-time notice
    NS.addon:OnSlashCommand("config")
    NS.addon:OnSlashCommand("config")
    local notices = 0
    for _, line in ipairs(mock.prints) do
        if line:find("settings panel is unavailable", 1, true) then notices = notices + 1 end
    end
    assertEqual(notices, 2,
        "once at load, once for the verb the user actually typed — and never again")
end)

test("degraded: a bare /wg runs `config`, as the library's dispatcher does", function()
    -- The stub mirrors LibKa0s-Slash-1.0's OnSlash (slash-commands-§4): bare runs the `config`
    -- row, and only a host with no such row gets the help index.
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnInitialize()
    NS.addon:OnEnable()          -- spends the load-time notice
    NS.addon:OnSlashCommand("   ")
    local notices, help = 0, false
    for _, line in ipairs(mock.prints) do
        if line:find("settings panel is unavailable", 1, true) then notices = notices + 1 end
        if line:find("slash commands", 1, true) then help = true end
    end
    assertEqual(notices, 2, "the bare form reached runConfig, which says why nothing opened")
    assertFalse(help, "and it did not print the help index")
end)

test("degraded: `/wg debug on` still moves the flag and explains the missing window ONCE", function()
    -- The flag is ours, so it must keep working; the WINDOW is what is lost, and one announce per
    -- entry point is what keeps `/wg debug` from going silent after `/wg debug on` spent the token.
    local NS, _, mock = T.newAddon{ skip = NO_LIBKA0S }
    NS.addon:OnSlashCommand("debug on")
    assertTrue(NS.State.debug, "the session flag still flips")
    NS.addon:OnSlashCommand("debug on")
    NS.addon:OnSlashCommand("debug")
    NS.addon:OnSlashCommand("debug")
    local notices = 0
    for _, line in ipairs(mock.prints) do
        if line:find("debug console window is unavailable", 1, true) then notices = notices + 1 end
    end
    assertEqual(notices, 2, "once for the enable path, once for the window path — never more")
    for _, line in ipairs(mock.prints) do
        if line:find("debug console window is unavailable", 1, true) then
            assertTrue(line:find(NS.LIBKA0S_MISSING, 1, true) ~= nil,
                "and each explains the absence through the shared cause clause")
        end
    end
end)

test("degraded: the Slash stub's DisabledLine uses the library's DISABLED_LINE_FORMAT bytes",
function()
    -- The stub cannot ask the library (it is absent), so it carries a byte copy of
    -- libs/LibKa0s/Slash.lua's DISABLED_LINE_FORMAT and publishes it as `__disabledLineFormat` — a
    -- `__` key, so Kit.publicMembers skips it and surface parity is unaffected. The copy is pinned
    -- against the LIVE library's constant through the kit's by-name read, which reaches the
    -- lib-level member through the LibStub fallback tests/run.lua hands Kit.expose.
    -- red under: a stub that does not publish the constant, or whose bytes drift from the library's.
    local NS = T.newAddon{ skip = NO_LIBKA0S }
    local Sl = NS.SlashCommands
    T.assertLibraryConstant(Sl.__disabledLineFormat, "LibKa0s-Slash-1.0", "DISABLED_LINE_FORMAT")
    assertEqual(Sl:DisabledLine(), Sl.__disabledLineFormat:format("Ka0s WhatGroup", "/wg enable"),
        "DisabledLine is built from the constant")
    -- And it is the same sentence the library-backed dispatcher answers.
    assertEqual(Sl:DisabledLine(), T.newAddon().SlashCommands:DisabledLine())
end)
