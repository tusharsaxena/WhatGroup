-- tests/test_real_name.lua — test mode never puts the player's real name on screen (LibKa0s#138,
-- kit revision 75; RV-WG of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/).
--
-- WhatGroup draws no player in test mode. The popup's rows are the sample group's title, instance,
-- type, leader (LibKa0s-Sim-1.0's retail tank, core/TestPreview.lua's sampleLeader), the role the
-- sample signed up as and its playstyle; the join notice prints the same sample. Nothing reads
-- UnitName("player") on that path, so there is nothing to swap for Sim.SampleYou. These cases pin
-- that, so a later change that names the player (a "you" row, a chat line with the player's name)
-- goes red. The addon has no simulator.
--
-- HOW. The kit's guard (Kit.guardRealName) goes in through the loader's opts.mock hook, before any
-- addon file runs, so every player-name reader answers the sentinel and every frame the addon builds
-- records the text it is told. This mock's font strings are their own objects and its chat lands in
-- mock.prints rather than M.__printed, so both are noted on the guard by hand before it is read.

local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- A fully enabled instance with the guard installed before load. Answers NS, mock and the guard.
local function guarded()
    local guard
    local NS, _, mock = T.enableAddon({ mock = function(m) guard = T.guardRealName(m) end })
    return NS, mock, guard
end

--- Note every chat line and every font string's text the instance holds, then fail naming each leak.
local function assertNoLeaks(mock, guard, what)
    for _, line in ipairs(mock.prints) do guard:note("chat", line) end
    for _, fs in ipairs(mock.fontStrings) do
        local text = fs.GetText and fs:GetText()
        if type(text) == "string" then guard:note("font string", text) end
    end
    local leaks = guard:leaks()
    guard:restore()
    local lines = {}
    for i, l in ipairs(leaks) do lines[i] = ("%s (%s): %s"):format(l.where, l.found, l.text) end
    assertEqual(#leaks, 0, what .. " drew the player's real name:\n  " .. table.concat(lines, "\n  "))
end

--- `/wg test <rest>`, through the COMMANDS row the dispatcher runs.
local function wgTest(NS, rest)
    for _, c in ipairs(NS.addon.COMMANDS) do
        if c[1] == "test" then return c[3](rest or "") end
    end
    error("no test verb")
end

test("real name: the check is live on this host, a planted line and a planted row are caught", function()
    local NS, mock, guard = guarded()
    NS.Print("you are " .. tostring((mock.UnitName("player"))))
    wgTest(NS, "")
    mock.fontStrings[#mock.fontStrings]:SetText(mock.GetRealmName())
    for _, line in ipairs(mock.prints) do guard:note("chat", line) end
    for _, fs in ipairs(mock.fontStrings) do
        local text = fs.GetText and fs:GetText()
        if type(text) == "string" then guard:note("font string", text) end
    end
    local leaks = guard:leaks()
    guard:restore()
    local found = {}
    for _, l in ipairs(leaks) do found[l.found] = true end
    assertTrue(found.name, "the planted chat line naming the player is caught")
    assertTrue(found.realm, "the planted row naming the realm is caught")
end)

test("real name: test mode's default sample never names the player", function()
    local NS, mock, guard = guarded()
    T.assertNoRealName(mock, function()
        wgTest(NS, "on")
        assertTrue(NS.State.testMode == true, "test mode is on")
        wgTest(NS, "off")
    end)
    assertNoLeaks(mock, guard, "test mode (default sample)")
end)

test("real name: test mode's sparse, long and raid samples never name the player", function()
    for _, word in ipairs({ "sparse", "long", "raid" }) do
        local NS, mock, guard = guarded()
        T.assertNoRealName(mock, function()
            wgTest(NS, word)
            assertTrue(NS.State.testMode == true, "test mode holds the " .. word .. " sample")
            wgTest(NS, "off")
        end)
        assertNoLeaks(mock, guard, "test mode (" .. word .. " sample)")
    end
end)

test("real name: /wg test notify, the join notice and the popup, never names the player", function()
    local NS, mock, guard = guarded()
    T.assertNoRealName(mock, function()
        wgTest(NS, "notify")
        wgTest(NS, "notify sparse")
        wgTest(NS, "notify long")
        wgTest(NS, "notify raid")
    end)
    assertNoLeaks(mock, guard, "/wg test notify")
end)
