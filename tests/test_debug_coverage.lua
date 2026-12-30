-- tests/test_debug_coverage.lua — the lines and report rows ruled in from docs/debug-coverage/
-- (debug-logging-§4, debug-logging-§8, debug-logging-§9, debug-logging-§14). One block per row of
-- the bundle of 2026-12-30, by its DC number. The older pins are in tests/test_debuglog.lua and
-- tests/test_diagnostics.lua.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

-- The part of a buffer line after the timestamp.
local function bodies(NS)
    local out = {}
    for i, line in ipairs(NS.DebugLog.buffer) do out[i] = line:match("^%d%d:%d%d:%d%d | (.*)$") or line end
    return out
end

local function countExact(NS, expected)
    local n = 0
    for _, body in ipairs(bodies(NS)) do if body == expected then n = n + 1 end end
    return n
end

local function countWith(NS, needle)
    local n = 0
    for _, body in ipairs(bodies(NS)) do if body:find(needle, 1, true) then n = n + 1 end end
    return n
end

local function assertOne(NS, expected)
    assertEqual(countExact(NS, expected), 1,
        "one line '" .. expected .. "' in:\n  " .. table.concat(bodies(NS), "\n  "))
end

-- Runs `fn` counting how often one of `marked` is turned into text, by the client's tostring or by
-- the addon's NS.SafeToString. Only the marked values count: a profile switch stringifies others
-- for reasons that are not a debug line's. The console holds the library's own formatter, not
-- NS.SafeToString, so a line written with logging on is not counted here.
local function countText(NS, mock, marked, fn)
    local want, n = {}, 0
    for _, v in ipairs(marked) do want[v] = true end
    local safe, plain = NS.SafeToString, mock.tostring
    NS.SafeToString = function(v) if want[v] then n = n + 1 end return safe(v) end
    mock.tostring = function(v) if want[v] then n = n + 1 end return tostring(v) end
    local ok, err = pcall(fn)
    NS.SafeToString, mock.tostring = safe, plain
    if not ok then error(err, 0) end
    return n
end

local MAP, SPELL = 2652, 445269

local function capture(overrides)
    local i = {
        title = "Stonevault Speedrun", leaderName = "Mockshield", numMembers = 3, voiceChat = "",
        age = 0, activityIDs = { 2516 }, activityID = 2516, fullName = "The Stonevault",
        activityName = "The Stonevault", maxNumPlayers = 5, isMythicPlus = true,
        isCurrentRaid = false, isHeroicRaid = false, categoryID = 1, mapID = MAP,
        generalPlaystyle = 3, playstyleString = "", shortName = "Mythic+",
    }
    for k, v in pairs(overrides or {}) do i[k] = v end
    return i
end

local function searchResult(activityID)
    return {
        name = "Queued", leaderName = "L", numMembers = 3, voiceChat = "",
        generalPlaystyle = 0, playstyleString = "", age = 0, activityIDs = { activityID },
    }
end

local STATUS = "LFG_LIST_APPLICATION_STATUS_UPDATED"

-- ── DC-1: no text is built while logging is off ─────────────────────────────────────────────

test("debug coverage: with logging off, four event lines turn no value into text (debug-logging-§4)", function()
    -- red under: tostring() or NS.SafeToString() around an argument of the NS.Debug call in
    -- dropApplication, ResolveSearchResultID, OnProfileChanged or HoldTestSample.
    local NS, _, mock = T.enableAddon()
    mock.searchResults[4711] = searchResult(2516)
    NS.addon:OnApplyToGroup(4711)
    mock.C_LFGList.GetApplicationInfo = function() return nil end   -- "gave no id"
    assertEqual(countText(NS, mock, { 4711, "declined_full" }, function()
        NS.addon[STATUS](NS.addon, "evt", 4711, "declined_full")
    end), 0, "a dropped application with no id")
    assertEqual(countText(NS, mock, { "Marked" }, function()
        NS.addon:OnProfileChanged("OnProfileChanged", NS.addon.db, "Marked")
    end), 0, "a profile switch")
    NS.addon.Settings.Helpers.Set("state.testMode", true)
    assertEqual(countText(NS, mock, { "sparse" }, function() NS.addon:HoldTestSample("sparse") end), 0,
        "a sample change")
    assertEqual(#NS.DebugLog.buffer, 0, "and nothing was written")
end)

test("debug coverage: with logging on, the same four lines read as before", function()
    -- red under: dropping any of the four calls, or changing a word of one.
    local NS, _, mock = T.enableAddon()
    mock.searchResults[4711] = searchResult(2516)
    NS.addon:OnApplyToGroup(4711)
    mock.C_LFGList.GetApplicationInfo = function() return nil end
    NS.addon.Settings.Helpers.Set("state.testMode", true)
    NS.State.debug = true
    NS.addon[STATUS](NS.addon, "evt", 4711, "declined_full")
    NS.addon:HoldTestSample("sparse")
    NS.addon:OnProfileChanged("OnProfileChanged", NS.addon.db, "Marked")
    assertOne(NS, "[LFG] dropped the capture for appID=4711 (declined_full)")
    assertOne(NS, "[Capture] GetApplicationInfo gave no id for appID=4711; falling back to appID")
    assertOne(NS, "[Test] test mode holds the sparse sample")
    assertOne(NS, "[Profile] switched to 'Marked'")
end)

test("debug coverage: a secret application id reaches the dropped-capture line as <secret>", function()
    -- red under: any join, compare or bare %s of the id on the way to the console.
    local NS, _, mock = T.enableAddon()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local id = T.secret(4711)
        mock.searchResults[4711] = searchResult(2516)
        NS.addon:OnApplyToGroup(4711)
        mock.C_LFGList.GetApplicationInfo = function() return 4711 end
        NS.State.debug = true
        NS.addon[STATUS](NS.addon, "evt", id, "declined_full")
        assertOne(NS, "[LFG] dropped the capture for appID=<secret> (declined_full)")
    end)
    restore()
    if not ok then error(err, 0) end
end)

-- ── DC-2: a deleted profile ─────────────────────────────────────────────────────────────────

test("debug coverage: deleting a profile logs one [Set] line naming it, and reloads nothing", function()
    -- AceDB fires OnProfileDeleted(event, db, deletedKey). The kit's fake database never fires it,
    -- so the registration is caught on the way in and called with those arguments.
    -- red under: no OnProfileDeleted registration, or a handler that drops the key.
    local handlers = {}
    local NS = T.enableAddon{ mock = function(mock)
        local AceDB = mock.__libs["AceDB-3.0"]
        local new = AceDB.New
        AceDB.New = function(...)
            local db = new(...)
            local register = db.RegisterCallback
            db.RegisterCallback = function(target, event, fn)
                handlers[event] = fn
                return register(target, event, fn)
            end
            return db
        end
    end }
    assertTrue(handlers.OnProfileDeleted ~= nil, "the addon listens for a deletion")
    handlers.OnProfileDeleted("OnProfileDeleted", NS.addon.db, "Alt")
    assertEqual(#NS.DebugLog.buffer, 0, "nothing with logging off")
    NS.State.debug = true
    handlers.OnProfileDeleted("OnProfileDeleted", NS.addon.db, "Alt")
    assertOne(NS, "[Set] deleted profile 'Alt'")
    assertEqual(#NS.DebugLog.buffer, 1, "and that is the whole of it")
end)

-- ── DC-3: an activity the client does not know ──────────────────────────────────────────────

test("debug coverage: an activity the client has no data for says so; a known one does not", function()
    -- red under: no else arm in CaptureGroupInfo. The [Apply] line alone reads the same for an
    -- activity that simply has no map.
    local NS, _, mock = T.enableAddon()
    mock.searchResults[102] = searchResult(4242)
    mock.searchResults[103] = searchResult(2516)
    mock.activities[2516] = { fullName = "The Stonevault", mapID = MAP }
    NS.addon:OnApplyToGroup(102)
    assertEqual(#NS.DebugLog.buffer, 0, "nothing with logging off")
    NS.State.debug = true
    NS.addon:OnApplyToGroup(102)
    assertOne(NS, "[Capture] no activity data for activity=4242 (id=102)")
    assertOne(NS, '[Apply] id=102 captured "Queued" (activity=4242 map=nil m+=false)')
    NS.addon:OnApplyToGroup(103)
    assertEqual(countWith(NS, "no activity data"), 1, "the known activity adds no such line")
end)

-- ── DC-4: a teleport with no spell name ─────────────────────────────────────────────────────

test("debug coverage: a known teleport the client gives no name for says the button is not armed", function()
    -- red under: logTeleportState without the name. The button is drawn as ready either way.
    local NS, _, mock = T.enableAddon()
    mock.knownSpells[SPELL] = true
    NS.addon.pendingInfo = capture()
    NS.State.debug = true
    NS.addon:ShowFrame()
    assertOne(NS, "[Frame] teleport spellID=445269 known=true (activity=2516 map=2652)")
    NS.Compat.GetSpellName = function() return nil end
    NS.addon:ShowFrame()
    assertOne(NS, "[Frame] teleport spellID=445269 known=true (activity=2516 map=2652)"
        .. " no spell name: button not armed")
    mock.knownSpells[SPELL] = nil
    NS.addon:ShowFrame()
    assertOne(NS, "[Frame] teleport spellID=445269 known=false (activity=2516 map=2652)")
end)

-- ── DC-5: the role on the accepted line ─────────────────────────────────────────────────────

test("debug coverage: an accepted invite names the role it captured, nil when there is none", function()
    -- red under: the accepted line without the role.
    for _, role in ipairs({ "HEALER", "none" }) do
        local NS, _, mock = T.enableAddon()
        mock.searchResults[100] = searchResult(2516)
        mock.activities[2516] = { fullName = "The Stonevault", mapID = MAP }
        mock.applications[7] = 100
        mock.applicationRoles[7] = role ~= "none" and role or nil
        NS.State.debug = true
        NS.addon[STATUS](NS.addon, "evt", 7, "inviteaccepted")
        assertOne(NS, '[Invite] accepted appID=7 \226\134\146 "Queued" map=2652 role='
            .. (role ~= "none" and role or "nil") .. " (source=fresh)")
    end
end)

-- ── DC-6: the captured group in the report ──────────────────────────────────────────────────

test("debug coverage: the report names every source of the role, the type and the playstyle", function()
    -- red under: no pendingRole line in modules/Diagnostics.lua.
    local NS, _, mock = T.enableAddon()
    mock.UnitGroupRolesAssigned = function() return "DAMAGER" end
    NS.addon.pendingInfo = capture{ role = "HEALER",
        appliedRoles = { tank = true, healer = false, damage = true } }
    NS.DebugLog:RunDiagnostics()
    assertOne(NS, "[Diag] pending role: application=HEALER offered=tank, damage assigned=DAMAGER"
        .. " type=Mythic+ playstyle=3")
end)

test("debug coverage: a sparse capture reports what is absent, and no capture has no role line", function()
    local NS, _, mock = T.enableAddon()
    mock.UnitGroupRolesAssigned = function() return "NONE" end
    NS.addon.pendingInfo = capture{ shortName = "", isMythicPlus = false, generalPlaystyle = 0,
        appliedRoles = { tank = false, healer = false, damage = false } }
    NS.DebugLog:RunDiagnostics()
    assertOne(NS, "[Diag] pending role: application=nil offered=none assigned=nil type=Dungeon playstyle=0")
    NS.DebugLog:Clear()
    NS.addon.pendingInfo = nil
    NS.DebugLog:RunDiagnostics()
    assertEqual(countWith(NS, "pending role:"), 0)
end)

test("debug coverage: secret values in the role line degrade in place", function()
    -- red under: a compare or a join on the captured role or playstyle.
    local NS = T.enableAddon()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        NS.addon.pendingInfo = capture{ role = T.secret("HEALER"), generalPlaystyle = T.secret(3) }
        NS.DebugLog:RunDiagnostics()
        assertEqual(countWith(NS, "pending role: application=<secret>"), 1)
        assertEqual(countWith(NS, "playstyle=<secret>"), 1)
        assertEqual(countWith(NS, "section pending failed"), 0)
    end)
    restore()
    if not ok then error(err, 0) end
end)

test("debug coverage: stood down, the pending and teleport sections say the state was released", function()
    -- red under: `pending: none`, which reads as "nothing was ever captured".
    local NS = T.enableAddon()
    NS.addon.pendingInfo = capture()
    NS.addon.Settings.Helpers.Set("enabled", false)
    NS.DebugLog:RunDiagnostics()
    assertOne(NS, "[Diag] pending: stood down, runtime state released")
    assertOne(NS, "[Diag] teleport: stood down, runtime state released")
    assertEqual(countWith(NS, "pending: none"), 0)
end)

-- ── DC-7: the key pressed while off ─────────────────────────────────────────────────────────

test("debug coverage: the popup key refused while stood down logs the holds and opens nothing", function()
    -- red under: an OnClick that answers in chat only.
    local NS, _, mock = T.enableAddon()
    local button = mock.frames[NS.TOGGLE_BUTTON]
    local function press() button:GetScript("OnClick")(button, "LeftButton", true) end
    NS.addon.Settings.Helpers.Set("enabled", false)
    local holds, n = NS.Lifecycle.Holds, 0
    NS.Lifecycle.Holds = function(self) n = n + 1 return holds(self) end
    press()
    NS.Lifecycle.Holds = holds
    assertEqual(#NS.DebugLog.buffer, 0, "nothing with logging off")
    assertEqual(n, 0, "and the hold list was not read for it")
    NS.State.debug = true
    press()
    assertOne(NS, "[Frame] popup key refused: addon stood down (holds: disabled)")
    assertFalse(NS.addon:IsFrameOnScreen(), "and nothing opened")
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    press()
    assertOne(NS, "[Frame] popup key refused: addon stood down (holds: disabled, perf)")
end)

-- ── DC-8: one line per show request ─────────────────────────────────────────────────────────

test("debug coverage: a declined open says not shown, with its reason, and never shown", function()
    -- red under: preparePopup writing "popup shown" before the gate is asked.
    local NS = T.enableAddon()
    NS.addon.pendingInfo = capture()
    NS.addon.db.profile.visibility = "inCombat"
    NS.State.debug = true
    NS.addon:ShowFrame()
    assertOne(NS, '[Frame] popup not shown "Stonevault Speedrun" map=2652: visibility = inCombat')
    assertEqual(countWith(NS, "popup shown"), 0)
    NS.addon:ShowFrame(NS.addon:SampleInfo())
    assertOne(NS, "[Frame] preview not shown: visibility = inCombat")
    assertEqual(countWith(NS, "popup shown"), 0, "nor for a declined preview")
end)

test("debug coverage: a normal open, a preview and test mode each say shown exactly once", function()
    -- red under: a show path that lost its line when it left preparePopup.
    local NS = T.enableAddon()
    NS.addon.pendingInfo = capture()
    NS.State.debug = true
    NS.addon:ShowFrame()
    assertOne(NS, '[Frame] popup shown "Stonevault Speedrun" map=2652')
    assertEqual(countWith(NS, "not shown"), 0)
    NS.DebugLog:Clear()
    NS.addon:RunTest()
    assertEqual(countWith(NS, '[Frame] popup shown "Test Group'), 1, "the preview")
    NS.DebugLog:Clear()
    NS.addon.Settings.Helpers.Set("state.testMode", true)
    assertEqual(countWith(NS, '[Frame] popup shown "Test Group'), 1, "test mode")
end)
