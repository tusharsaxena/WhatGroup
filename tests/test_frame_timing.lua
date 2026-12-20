-- tests/test_frame_timing.lua — the popup's open timer (performance-§13, LibKa0s-DebugLog-1.0's
-- DebugLogTiming 1, PL-R-WhatGroup). Every popup open, from ShowFrame or from the test-mode start,
-- is bracketed by the console's D:OpenTimer("popup", "open"), so `/wg debug` prints one [TIMING]
-- line per open with its parts (build, apply, fill, show), `(first)` on the session's first, and
-- the diagnostics report carries the library's timing section. The counts are kept with logging
-- off too; only the line is gated.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function timingLines(NS)
    local out = {}
    for _, l in ipairs(NS.DebugLog.buffer) do
        if l:find("[TIMING]", 1, true) and l:find("popup", 1, true) then out[#out + 1] = l end
    end
    return out
end

local function popupCount(NS)
    for _, row in ipairs(NS.DebugLog:Timings()) do
        if row.label == "popup" then return row.count end
    end
    return 0
end

test("timing: the first popup open writes one [TIMING] line marked (first), with its parts", function()
    -- red under: preparePopup without D:OpenTimer (no line, no count).
    local NS = T.enableAddon()
    NS.State.debug = true
    NS.addon:ShowFrame()
    local lines = timingLines(NS)
    assertEqual(#lines, 1, "one TIMING line for the open")
    assertTrue(lines[1]:find("popup (first):", 1, true) ~= nil, "the first open says (first): " .. lines[1])
    for _, part in ipairs({ "build", "apply", "fill", "show" }) do
        assertTrue(lines[1]:find(part .. " ", 1, true) ~= nil, "the line names the " .. part .. " part")
    end
    assertTrue(lines[1]:find("heap", 1, true) ~= nil, "the line carries the heap move")
end)

test("timing: a re-show writes its own line without (first), and the count grows", function()
    local NS = T.enableAddon()
    NS.State.debug = true
    NS.addon:ShowFrame()
    NS.addon:ShowFrame()
    local lines = timingLines(NS)
    assertEqual(#lines, 2, "one line per open")
    assertFalse(lines[2]:find("(first)", 1, true) ~= nil, "only the first open is marked")
    assertEqual(popupCount(NS), 2)
end)

test("timing: the counts are kept with logging off, and no line is written", function()
    local NS = T.enableAddon()
    NS.State.debug = false
    NS.addon:ShowFrame()
    assertEqual(#timingLines(NS), 0, "logging off writes no TIMING line")
    assertEqual(popupCount(NS), 1, "the open is still counted")
end)

test("timing: the test-mode start is timed as a popup open", function()
    local NS = T.enableAddon()
    NS.State.debug = true
    NS.addon:OnSlashCommand("test")
    assertTrue(NS.State.testMode, "test mode is on")
    local lines = timingLines(NS)
    assertEqual(#lines, 1, "the start writes one TIMING line")
    assertTrue(lines[1]:find("test mode", 1, true) ~= nil, "the line says it was the test-mode start")
end)

test("timing: the diagnostics report carries the timing section", function()
    local NS = T.enableAddon()
    NS.addon:ShowFrame()
    local found = false
    for _, row in ipairs(NS.Diagnostics.Sections()) do
        if row[1] == "timing" then found = true end
    end
    assertTrue(found, "a timing section is listed")
    NS.addon:OnSlashCommand("diagnostics")
    local hit = false
    for _, l in ipairs(NS.DebugLog.buffer) do
        if l:find("popup: 1x", 1, true) then hit = true end
    end
    assertTrue(hit, "the report lists the popup's timed opens")
end)

test("timing: the long-frame watch is never armed, even with logging on", function()
    -- The library's watch is a per-frame OnUpdate while logging is on, which would be repeating
    -- work with the popup closed: the re-check trigger of this addon's performance-§12 deviation
    -- row (docs/ARCHITECTURE.md). Declined until the owner rules (docs/performance.md).
    -- red under: core/DebugLogSetup.lua calling NS.DebugLog:WatchLongFrames(true).
    local NS = T.enableAddon()
    NS.State.debug = false
    NS.DebugLog:SetEnabled(true)
    assertTrue(NS.DebugLog:__longFrameWatcher() == nil, "no watch frame with logging on")
    NS.DebugLog:SetEnabled(false)
end)
