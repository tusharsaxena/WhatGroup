#!/usr/bin/env lua
-- tests/perf.lua — the offline performance runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on
-- it. The table scenarios assert only deterministic quantities — API calls on the addon's own
-- frames and bytes allocated per iteration, each isolated by a full collect either side — and print
-- timings for orientation only (compare scenarios within a run, never across machines). The
-- frame-budget checks (performance-§13, the `budget:` lines) also judge ms, against the owner's
-- budgets times the kit's machine factor; see their section below.
--
-- WHY THIS FILE EXISTS, GIVEN THE DEVIATION REGISTER SAYS IT DOES NOT.
--
-- `docs/ARCHITECTURE.md`'s `performance-§12` row declines the in-game Perf wiring — no
-- `core/PerfSetup.lua`, no `WhatGroupPerfDB`, no `perf` verb, no suspend/resume — and that decision
-- stands, for the reasons the row gives: every in-game bucket here would read `0.000`, which
-- `performance-§3` itself calls *a lie in every report*, and `suspend` would make a **capture**
-- addon miss the invite-accept it exists to record. None of that argument touches THIS file.
-- Offline scenarios suspend nothing, ship nothing to the client and add no SavedVariable; they
-- measure allocations and API calls per iteration in a headless mock.
--
-- And they measure exactly the claim the register rests on. That row's whole defense of the one
-- repeating timer in the addon is that the cooldown ticker is cheap and window-bounded. Until now
-- that was argued. `cooldownTick` below measures it, so a regression on the one path the register
-- promises is cheap reddens here instead of being discovered by a player.

local Kit  = dofile("tests/_kit/framework.lua")
local mockf = dofile("tests/wow_mock.lua")

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write("usage: lua tests/perf.lua [--out <path>] [--label <text>]\n")
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────
--
-- The same instance factory every suite uses (tests/loader.lua), driven through the full in-game
-- lifecycle, so what is measured is the addon the client runs rather than a hand-assembled subset.

local loadAddon = dofile("tests/loader.lua")(".", mockf)
local NS, _, mock = loadAddon({})
NS.addon:OnInitialize()
NS.addon:OnEnable()

-- The popup's real payload: what the client hands the addon when it captures a group. Built once,
-- outside every measured loop — it is the client's data, not the addon's allocation.
local INFO = {
    title            = "Stonevault Speedrun",
    leaderName       = "Mockshield-Mockrealm",
    numMembers       = 3,
    voiceChat        = "",
    age              = 0,
    activityIDs      = { 2516 },
    activityID       = 2516,
    fullName         = "Dungeons > Mythic+ > The Stonevault",
    activityName     = "The Stonevault",
    maxNumPlayers    = 5,
    isMythicPlus     = true,
    isCurrentRaid    = false,
    isHeroicRaid     = false,
    categoryID       = 1,
    mapID            = 2652,
    generalPlaystyle = 3,
    playstyleString  = "",
    shortName        = "",
}

NS.addon.pendingInfo = INFO
NS.addon:ShowFrame()          -- builds the popup once, so no scenario measures the one-off build

-- ── the API counting layer ──────────────────────────────────────────────────────────────────
--
-- Counted on the addon's OWN frames and their regions — the calls this addon makes into the client
-- per pass. Installed here rather than in tests/wow_mock.lua so the gated suite keeps measuring the
-- addon, not a counting shim.

local apiCalls = 0
local COUNTED = {
    "SetText", "SetFormattedText", "Show", "Hide", "SetPoint", "ClearAllPoints",
    "SetScale", "SetAlpha", "SetWidth", "SetHeight", "SetSize", "SetTexture",
    "SetVertexColor", "SetTextColor", "SetAttribute", "SetCooldown",
}

-- Every wrap is recorded so it can be taken OFF again. That matters more than it looks: the
-- wrapper takes varargs, and a vararg call allocates under Lua 5.1 — so a byte figure measured
-- with the shim installed is partly the shim's. Installing it inflated combatGateFlipping from 492
-- to 1080 bytes/iter, which is the shim being charged to the addon. So each scenario is measured
-- TWICE: once with the wrappers on, for the API count, and once with them off, for the bytes.
local wraps = {}

local function count(obj)
    if type(obj) ~= "table" or rawget(obj, "__perfCounted") then return end
    rawset(obj, "__perfCounted", true)
    for _, m in ipairs(COUNTED) do
        local orig = rawget(obj, m) or obj[m]
        if type(orig) == "function" then
            local wrapped = function(self, ...)
                apiCalls = apiCalls + 1
                return orig(self, ...)
            end
            rawset(obj, m, wrapped)
            wraps[#wraps + 1] = { obj = obj, method = m, orig = orig, wrapped = wrapped }
        end
    end
end

local function countingEnabled(on)
    for _, w in ipairs(wraps) do rawset(w.obj, w.method, on and w.wrapped or w.orig) end
end

-- Every frame the addon built, and every FontString and texture hanging off one. Walked from the
-- mock's registry rather than from a hand-kept list, so a field added to the popup is counted
-- without this file being edited — the failure mode a hand-kept list has is under-counting silently.
local function countEverything()
    for _, f in ipairs(mock.frames) do
        count(f)
        for _, fs in ipairs(f.__fontStrings or {}) do count(fs) end
        for _, tx in ipairs(f.__textures or {}) do count(tx) end
        for _, kid in ipairs(f.__children or {}) do count(kid) end
    end
end
countEverything()

-- ── measurement ─────────────────────────────────────────────────────────────────────────────

local results, failures = {}, {}

local function assert_(cond, msg)
    if not cond then failures[#failures + 1] = msg end
    return cond
end

-- Two passes over the same closure, and the second one is the honest byte figure. Pass one counts
-- API calls with the shim installed; pass two runs the identical work with the real methods back in
-- place and measures allocation and time. Both passes are isolated by a full collect either side.
--
-- A scenario whose work is NOT idempotent gets the same treatment — every scenario here either
-- repaints the same state or alternates between two, so running it twice changes no conclusion.
local function measure(name, iterations, fn)
    countingEnabled(true)
    collectgarbage("collect")
    collectgarbage("collect")
    apiCalls = 0
    for i = 1, iterations do fn(i) end
    local calls = apiCalls

    countingEnabled(false)
    collectgarbage("collect")
    collectgarbage("collect")
    local kbBefore = collectgarbage("count")
    local t0 = os.clock()
    for i = 1, iterations do fn(i) end
    local elapsed = os.clock() - t0
    local kbAfter = collectgarbage("count")
    countingEnabled(true)

    local r = {
        name = name, iterations = iterations,
        totalMs = elapsed * 1000, msPerIter = (elapsed * 1000) / iterations,
        apiCalls = calls, apiPerIter = calls / iterations,
        bytesPerIter = ((kbAfter - kbBefore) * 1024) / iterations,
    }
    results[#results + 1] = r
    return r
end

local N = 2000

-- 1. The cooldown ticker's per-second body — the one repeating timer in the addon, and the path the
--    `performance-§12` deviation row's argument rests on.
--
--    DRIVEN THROUGH THE ADDON'S OWN CODE, not a re-implementation of it. The first draft of this
--    scenario hand-rolled the note render inline, which measured this file rather than the addon —
--    the exact counting-shim failure the header above warns about, and it would have gone on
--    passing after the real renderer changed. Instead the popup is armed with a real cooldown the
--    way tests/test_frame.lua arms one, the addon schedules its own repeating timer, and the
--    closure it queued on `mock.__timers` IS what the loop calls. The timer is driven directly
--    rather than through `__fireTimers`, because AceTimer's re-queue per repeat is the harness's
--    garbage and would be charged to the addon.
local fmt = NS.FormatDuration
local SPELL, MAP = 445269, 2652
mock.spellNames[SPELL] = "Path of the Corrupted Foundry"
mock.knownSpells[SPELL] = true
NS.TeleportSpells[MAP] = SPELL
mock.spellCooldowns[SPELL] =
    { startTime = mock.now - 60, duration = 60 + 28692, isEnabled = true, modRate = 1 }

local tickBody
do
    local before = #mock.__timers
    NS.addon.pendingInfo = INFO
    INFO.mapID = MAP
    NS.addon:ShowFrame()          -- arms the ticker: popup on screen, spell known, cooldown running
    for i = before + 1, #mock.__timers do
        local entry = mock.__timers[i]
        if entry and type(entry.fn) == "function" then tickBody = entry.fn end
    end
end
assert_(tickBody ~= nil,
    "the cooldown ticker armed no timer — the tick scenario would have measured nothing")
countEverything()   -- the popup gained regions when it populated; count those too

local cooldownTick = measure("cooldownTick", N, function()
    if tickBody then tickBody() end
end)
assert_(cooldownTick.apiPerIter == 2,
    ("cooldownTick made %.1f API calls, expected 2 (one SetText, one Show)"):format(
    cooldownTick.apiPerIter))

-- 2. The formatter the tick calls every second, on its own — three branches, and the one that
--    allocates most (h > 0) is the one a long teleport cooldown actually takes.
measure("formatDurationLong", N, function(i) return fmt(3600 + (i % 3600)) end)
measure("formatDurationShort", N, function(i) return fmt(i % 60) end)

-- 3. The combat gate: one evaluation on each edge of a pull, which is the addon's entire
--    combat-path cost (`core/WhatGroup.lua`'s PLAYER_REGEN_DISABLED / _ENABLED pair). The popup is
--    on screen and `visibility` is the default, so the gate answers "allowed" and changes nothing —
--    the common case, and the one that must not repaint.
local p = NS.addon.db.profile
p.visibility = "always"
local gateSteady = measure("combatGateSteady", N, function(i)
    NS.addon:ApplyFrameVisibility(i % 2 == 0)
end)
assert_(gateSteady.apiPerIter == 0,
    ("a combat transition that changes nothing made %.1f API calls, expected 0"):format(gateSteady.apiPerIter))

-- 4. The same gate with `visibility = inCombat`, where each transition genuinely flips the popup.
--    This is the worst case the addon has, and MEASURED rather than guessed: the first draft of
--    this file asserted "at most one Show or Hide per edge" and was simply wrong about the design.
--    A hide edge is `Hide, Hide, SetAlpha` — the popup, its secure child, and the alpha restore
--    that undoes a lockdown-deferred hide. A show edge re-anchors and repopulates the fields, which
--    is the work that puts the right group on screen. 7.5 calls per edge, averaged over the pair
--    (seven until the window fade, 2026-12-15).
--
--    What is asserted is the property that matters: it is CONSTANT. A player in combat crosses two
--    edges per pull, so a figure that does not grow is a cost that does not accumulate. A rise here
--    means a repaint has started running per transition that did not before.
p.visibility = "inCombat"
local gateFlip = measure("combatGateFlipping", N, function(i)
    NS.addon:ApplyFrameVisibility(i % 2 == 0)
end)
assert_(gateFlip.apiPerIter <= 8,
    ("a flipping combat transition made %.1f API calls/edge, over its measured 7.5 (at most 8)"):format(
        gateFlip.apiPerIter))
p.visibility = "always"
NS.addon:ApplyFrameVisibility(false)

-- 5. A group capture arriving: the popup repopulated from a fresh info table and shown. This is the
--    addon's busiest single act, and it happens once per group join.
local showRepeat = measure("showFrameRepeat", 500, function()
    NS.addon.pendingInfo = INFO
    NS.addon:ShowFrame()
end)
-- The fields' colors stay out of a repopulate: a value's token only moves between its placeholder
-- and its data (modules/FrameSkin.lua's Value), so a rise here is a repaint on every group join.
assert_(showRepeat.apiPerIter <= 19,
    ("a repeated show made %.1f API calls, over its measured 19"):format(showRepeat.apiPerIter))

-- 6. Settings writes, the path a player drags a slider along: scale and alpha, each a full reapply.
measure("applyScale", 500, function(i)
    p.scale = 0.8 + ((i % 40) / 100)
    NS.addon:ApplyFrameScale()
end)
measure("applyAlpha", 500, function(i)
    p.alpha = 0.6 + ((i % 40) / 100)
    NS.addon:ApplyFrameAlpha()
end)

-- ── ceilings ────────────────────────────────────────────────────────────────────────────────
--
-- Every ceiling is PINNED: a figure derived from the same run can never trip, which is how
-- combatGateFlipping rose 960 -> 1056 unseen. Each is the figure measured on 2026-10-31 (three runs,
-- identical bytes) rounded up plus 24 bytes — SMALLER than the cheapest regression it exists to
-- catch, since one extra table per iteration costs 64 bytes under this interpreter, so the smallest
-- allocation anyone can add to one of these paths trips it. Raise one only by re-measuring and
-- saying why; a rise IS the finding.
--
-- The string-building paths (cooldownTick, the two formatters, showFrameRepeat) allocate by
-- construction: Lua interns no format result, and the note's text genuinely changes every second.
-- Their ceilings are set from measurement rather than aspiration, and the number that matters is
-- that they do not GROW.
local CEILINGS = {
    cooldownTick        = 241 + 24,
    formatDurationLong  = 35 + 24,
    formatDurationShort = 1 + 24,
    combatGateSteady    = 24,
    -- Measured 912.0: the mock's per-miss closures, which charged +96 (EnableMouse, 27befff) and older
    -- ones to the addon, are gone (tests/wow_mock.lua). A measurement fix, not an addon saving.
    combatGateFlipping  = 912 + 24,
    -- Measured 1648.2. Down from the 1745 pin for the same mock fix. The 3712.2 that tripped it on
    -- 2026-10-31 was the skin paint on every repopulate, fixed in modules/FrameSkin.lua's Value.
    -- Measured 2936.8 (2026-12-20, PL-R-WhatGroup): up from 1648.2 for the popup's open timer
    -- (D:OpenTimer, four parts and Done per open, LibKa0s-DebugLog-1.0's DebugLogTiming 1), kept
    -- with logging off by design so /wg diagnostics can list the opens. A rise IS the finding.
    showFrameRepeat     = 2937 + 24,
    applyScale          = 24,
    applyAlpha          = 24,
}
-- combatGateSteady is the one hard ceiling, and it is hard on purpose: a combat transition that
-- changes nothing must allocate nothing. applyScale and applyAlpha measure 0.0 and sit at the same
-- 24. Everything else is pinned at its measured figure so the next run compares against a number
-- rather than against a feeling.
for _, r in ipairs(results) do
    local ceiling = CEILINGS[r.name]
    if ceiling then
        assert_(r.bytesPerIter <= ceiling,
            ("%s allocated %.1f bytes/iter, over its %d-byte ceiling"):format(
                r.name, r.bytesPerIter, ceiling))
    end
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- The scenarios above pin bytes and API calls on paths that repeat. These hold the owner's frame
-- budgets (2026-12-19) through the kit's tests/_kit/perf_budget.lua: a window's first open 50 ms, a
-- transition or repaint 16 ms, any other frame 16 ms, wall clock times the kit's machine factor.
-- Each check also holds deterministic figures strictly to its CEIL row: bytes (gross, the collector
-- stopped), client API calls (`PB.countCalls`, the global functions; frame methods are the table
-- above's business), frames created, AceGUI widgets acquired, and for the reports the lines written.
--
-- ON A FRESH INSTANCE, not the one above: that one pre-builds the popup so no repeating scenario
-- pays the one-off build, which is exactly what `popupFirstOpen` exists to measure (the audit's
-- coverage gap, PL-AUD-WhatGroup). The ms is the mock's: real frame cost is in the frame and
-- widget counts, which is why they are ceilinged and a count that grows is the finding.
--
-- WHAT IS COVERED. The popup (the addon's one window): its first open, a full repaint (a group
-- capture repopulating it), the combat-gate flip (the only transition it has: no tabs, list, filter
-- or history), the cooldown tick, the two test-mode starts (the checkbox and `/wg test notify`,
-- performance-§13: test and sim starts are transitions) and a slider write. The General settings
-- page carries one control of this addon's building (Helpers.InlineButton, the Notifications tab's
-- Test notification button), so its first draw and every tab switch are measured. Then the two
-- report verbs that walk SavedVariables: `/wg list` and `/wg diagnostics`. Nothing here is stepped,
-- and the audit marks nothing over budget.
--
-- THE CEILINGS: bytes are measured 2026-12-20 (default kit profile; WhatGroup is Retail only) plus
-- about 2%, rounded up, the largest of eight runs (bytes move by a few hundred between runs:
-- table-hash order in the library's renderer). The COUNTS (api, frames, widgets, lines) are the
-- measured figures exactly, no slack: they are deterministic, and on small integers a +2% rule
-- rounds up to a whole extra unit, which let one leaked frame or call per open pass (review,
-- PL-R-WhatGroup: a test-mode start leaking a frame read frames=2/2 and passed). scaleSliderWrite measures 0 bytes and sits at the file's 24, as
-- applyScale does above. One-off frames (the test strip, the preview strip, the debug console) land
-- in the first iteration only, so `frames` is the largest single iteration, never a per-start leak.
-- Raise a ceiling only by re-measuring and saying why in the commit.
--
-- LibKa0s v1.148.0 (RV-WG, 2026-12-28): the Window tab draws a fourth row, Tool window scale
-- (tabWindow 229265 -> 256569 bytes, 7 -> 8 widgets), and `/wg list` prints it (reportList 37 -> 38
-- calls and lines, 27197 -> 27665 bytes).
--
-- Re-pinned 2026-12-31 for the Group line's checkbox (D-1 of docs/settings/2026-12-30/): one more
-- widget on the Notifications tab (tabNotifications 996011 -> 1022611 bytes, 37 -> 38 widgets) and one
-- more printed setting in `/wg list` (reportList 27659 -> 28559 bytes, 38 -> 39 calls and lines).
local PB = dofile("tests/_kit/perf_budget.lua")

local CEIL = {
    -- Re-pinned 2026-12-20 for the open timer (PL-R-WhatGroup): +7 API calls (the clock and heap
    -- reads) and about 1.3-1.7 KB a timed open (the timer, its parts, the Done line's fields).
    popupFirstOpen     = { bytes = 625200, api = 134, frames = 16, widgets = 0 },
    popupRepaint       = { bytes = 2420, api = 17, frames = 0, widgets = 0 },
    combatGateFlip     = { bytes = 1500, api = 6, frames = 0, widgets = 0 },
    cooldownTickFrame  = { bytes = 900, api = 4, frames = 0, widgets = 0 },
    testModeStart      = { bytes = 43900, api = 29, frames = 1, widgets = 0 },
    testNotifyStart    = { bytes = 50900, api = 49, frames = 1, widgets = 0 },
    scaleSliderWrite   = { bytes = 24, api = 1, frames = 0, widgets = 0 },
    generalFirstOpen   = { bytes = 1067300, api = 13, frames = 7, widgets = 22 },
    tabNotifications   = { bytes = 1035800, api = 1, frames = 0, widgets = 38 },
    tabWindow          = { bytes = 261800, api = 1, frames = 0, widgets = 8 },
    tabSkin            = { bytes = 1305600, api = 1, frames = 0, widgets = 48 },
    tabKeybindings     = { bytes = 265400, api = 5, frames = 0, widgets = 8 },
    -- Re-pinned 2026-12-31: the library keeps a tab the player leaves (LibKa0s#160), so the click
    -- back re-shows this one (694663 -> 37176 bytes, 20 -> 0 widgets). A rebuilt tab trips it.
    tabMasterControls  = { bytes = 38000, api = 1, frames = 0, widgets = 0 },
    reportList         = { bytes = 29200, api = 39, frames = 0, widgets = 0, lines = 39 },
    -- Re-pinned 2026-12-20 (PL-R-WhatGroup): the timing section's line and its read (507268 bytes,
    -- 137 api, 49 lines measured); the long-frame watch is not armed, so no extra frame.
    -- Re-pinned 2026-12-31 (DC-6 of docs/debug-coverage/2026-12-30/): the captured group's
    -- `pending role:` line (api 137 -> 139, lines 49 -> 50 measured; 513948 bytes, ceiling kept).
    reportDiagnostics  = { bytes = 517500, api = 139, frames = 16, widgets = 0, lines = 50 },
}

local bNS, _, bMock = loadAddon({})
bNS.addon:OnInitialize()
bNS.addon:OnEnable()
local bApi = PB.countCalls(bMock)
local B = PB.new{ counters = {
    api     = bApi.count,
    frames  = function() return #bMock.frames end,
    widgets = function() return #bMock.aceWidgets end,
} }

-- The popup's first open: the build (frame, layout, secure button, cooldown, ESC proxy) and the
-- first populate, from a capture the way the join notify hands it over.
bNS.addon.pendingInfo = INFO
B:open("popupFirstOpen", function() bNS.addon:ShowFrame() end, { ceilings = CEIL.popupFirstOpen })

-- A full repaint: a fresh capture repopulating the popup already on screen (size, scale, alpha,
-- six fields, the teleport resolve).
B:repaint("popupRepaint", function()
    bNS.addon.pendingInfo = INFO
    bNS.addon:ShowFrame()
end, { iters = 50, ceilings = CEIL.popupRepaint })

-- The combat gate flipping the popup (visibility = inCombat), each edge a real hide or show.
do
    local bp = bNS.addon.db.profile
    bp.visibility = "inCombat"
    local edge = false
    B:transition("combatGateFlip", function()
        edge = not edge
        bNS.addon:ApplyFrameVisibility(edge)
    end, { iters = 50, ceilings = CEIL.combatGateFlip })
    bp.visibility = "always"
    bNS.addon:ApplyFrameVisibility(false)
end

-- The cooldown ticker's per-second frame, through the timer the addon armed itself.
do
    bMock.spellNames[SPELL] = "Path of the Corrupted Foundry"
    bMock.knownSpells[SPELL] = true
    bNS.TeleportSpells[MAP] = SPELL
    bMock.spellCooldowns[SPELL] =
        { startTime = bMock.now - 60, duration = 60 + 28692, isEnabled = true, modRate = 1 }
    local before, tick = #bMock.__timers, nil
    bNS.addon.pendingInfo = INFO
    bNS.addon:ShowFrame()
    for i = before + 1, #bMock.__timers do
        local entry = bMock.__timers[i]
        if entry and type(entry.fn) == "function" then tick = entry.fn end
    end
    assert_(tick ~= nil, "budget: the cooldown ticker armed no timer on the budget instance")
    B:frame("cooldownTickFrame", function() if tick then tick() end end,
        { iters = 50, ceilings = CEIL.cooldownTickFrame })
end

-- The test-mode starts. The checkbox (and bare `/wg test`): sample in, amber strip, popup shown;
-- ended untimed before each start. `/wg test notify`: the join notice and the one-shot preview.
do
    local box = bNS.addon:TestModeCheckbox()
    B:transition("testModeStart", function() box.set(true) end, {
        iters = 20, setup = function() box.set(false) end, ceilings = CEIL.testModeStart })
    box.set(false)
    B:transition("testNotifyStart", function() bNS.addon:RunTest() end,
        { iters = 20, ceilings = CEIL.testNotifyStart })
end

-- A slider write the player drags along (scale): one frame per value.
do
    local bp, i = bNS.addon.db.profile, 0
    B:frame("scaleSliderWrite", function()
        i = i + 1
        bp.scale = 0.8 + ((i % 40) / 100)
        bNS.addon:ApplyFrameScale()
    end, { iters = 50, ceilings = CEIL.scaleSliderWrite })
end

-- The General settings page: its first draw (Show, then the library's next-frame render, as the
-- client sequences it), then each tab from the one before it. Tab buttons are frames, re-read every
-- click (a switch rebuilds the strip; the last match is the live one, as tests/panel_fixture.lua finds).
do
    local general = bMock.frames["WhatGroupGeneralPanel"]
    B:open("generalFirstOpen", function()
        general:Show()
        bMock.fireCTimers()
    end, { ceilings = CEIL.generalFirstOpen })
    local function clickTab(label)
        local found
        for _, f in ipairs(bMock.frames) do
            if f.__kind == "Button" and f.__text == label then found = f end
        end
        assert(found, "budget: no settings tab labeled " .. label)
        found.__fire("OnClick")
    end
    local TABS = {
        { "tabNotifications", "Notifications", "Master controls" },
        { "tabWindow", "Window", "Notifications" },
        { "tabSkin", "Skin", "Window" },
        { "tabKeybindings", "Keybindings", "Skin" },
        { "tabMasterControls", "Master controls", "Keybindings" },
    }
    for _, t in ipairs(TABS) do
        B:transition(t[1], function() clickTab(t[2]) end,
            { iters = 10, setup = function() clickTab(t[3]) end, ceilings = CEIL[t[1]] })
    end
    general:Hide()
end

-- The report verbs that walk SavedVariables. `/wg list` prints every schema row's stored value to
-- chat (`lines` = prints added); `/wg diagnostics` into an emptied console (`lines` = the count
-- RunDiagnostics answers). Neither passes REPORT_SYNC_LINES into the console.
B:frame("reportList", function() bNS.addon:OnSlashCommand("list") end, {
    iters = 10,
    counters = { lines = function() return #bMock.prints end },
    ceilings = CEIL.reportList,
})
do
    local diagLines = 0
    B:frame("reportDiagnostics", function()
        diagLines = diagLines + (bNS.DebugLog:RunDiagnostics() or 0)
    end, {
        iters = 10, setup = function() bNS.DebugLog:Clear() end,
        counters = { lines = function() return diagLines end },
        ceilings = CEIL.reportDiagnostics,
    })
end

bApi.restore()
local budgetOver = B:finish(true)
assert_(budgetOver == 0, ("%d frame-budget check%s over (the budget: lines above)"):format(
    budgetOver, budgetOver == 1 and "" or "s"))

-- ── report ──────────────────────────────────────────────────────────────────────────────────

print(("Ka0s WhatGroup \226\128\148 offline perf  (v%s, label '%s')"):format(
    tostring(NS.addon.VERSION or "?"), opts.label))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header, so a sixth column makes every row invisible to it.
print(("%-20s %8s %11s %9s %11s"):format("scenario", "iters", "ms/iter", "api/iter", "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-20s %8d %11.5f %9.1f %11.1f"):format(
        r.name, r.iterations, r.msPerIter, r.apiPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────
--
-- WRITTEN BY HAND rather than through NS.Perf.EncodeJSON, which is what every other addon in the
-- collection uses. There is no NS.Perf here: the in-game Perf wiring is the declined half of the
-- `performance-§12` deviation, so the encoder that ships with it does not exist in this addon. The
-- shape is the same shared record schema, so the bundle's perf.json reads like every other one.
local function encode(v, indent)
    local t = type(v)
    if t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return "0" end
        if v == math.floor(v) then return string.format("%d", v) end
        return string.format("%.4f", v)
    elseif t == "boolean" then return tostring(v)
    elseif t == "string" then
        return '"' .. v:gsub('[%c"\\]', function(c)
            if c == '"' then return '\\"' elseif c == "\\" then return "\\\\"
            elseif c == "\n" then return "\\n" else return string.format("\\u%04x", c:byte()) end
        end) .. '"'
    elseif t == "table" then
        local pad, inner = string.rep("  ", indent), string.rep("  ", indent + 1)
        if v[1] ~= nil or next(v) == nil then
            local out = {}
            for _, item in ipairs(v) do out[#out + 1] = inner .. encode(item, indent + 1) end
            if #out == 0 then return "[]" end
            return "[\n" .. table.concat(out, ",\n") .. "\n" .. pad .. "]"
        end
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys)   -- sorted, so two runs of the same code diff clean
        local out = {}
        for _, k in ipairs(keys) do
            out[#out + 1] = inner .. encode(tostring(k), indent + 1) .. ": " .. encode(v[k], indent + 1)
        end
        return "{\n" .. table.concat(out, ",\n") .. "\n" .. pad .. "}"
    end
    return "null"
end

if opts.out then
    local buckets = {}
    for _, r in ipairs(results) do
        buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                            apiPerIter = r.apiPerIter, bytesPerIter = r.bytesPerIter }
    end
    local fh, err = io.open(opts.out, "w")
    if not fh then
        io.stderr:write("cannot write " .. opts.out .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(encode({
        schema = 1, addon = "WhatGroup", source = "offline",
        version = tostring(NS.addon.VERSION or "?"), interface = 0, timestamp = os.time(),
        label = opts.label, buckets = buckets, failures = failures,
    }, 0), "\n")
    fh:close()
    print("wrote " .. opts.out)
end

local _ = Kit   -- the kit is loaded for parity with the suite's environment, not called here

os.exit(#failures == 0 and 0 or 1)
