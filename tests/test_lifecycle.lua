-- tests/test_lifecycle.lua — the addon shell: OnInitialize / OnEnable wiring,
-- the file-load hooksecurefunc post-hooks, the GROUP_ROSTER_UPDATE state
-- machine, the chat-link handler, and the action slash commands.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- The first-run skin picker's login start (core/SkinSetup.lua) is an AceTimer on the same queue
-- these cases count the notify timer on, so a case about the notify drops it first and takes its
-- handle off the queue. tests/test_skin_picker.lua pins the start itself.
local function dropPickerStart(NS, mock)
    local h = NS.ScheduleSkinPicker()
    NS.HideSkinPicker()
    for i = #mock.__timers, 1, -1 do
        if h and mock.__timers[i].timer == h then table.remove(mock.__timers, i) end
    end
end

--- T.enableAddon, with the picker's login start dropped (above).
local function enableAddon()
    local NS, env, mock = T.enableAddon()
    dropPickerStart(NS, mock)
    return NS, env, mock
end

local function pending(overrides)
    local i = {
        title = "Stonevault Speedrun", leaderName = "Mockshield", numMembers = 3,
        voiceChat = "", age = 0, activityIDs = { 2516 }, activityID = 2516,
        fullName = "The Stonevault", activityName = "The Stonevault",
        maxNumPlayers = 5, isMythicPlus = true, isCurrentRaid = false,
        isHeroicRaid = false, categoryID = 1, mapID = 2652,
        generalPlaystyle = 3, playstyleString = "", shortName = "",
    }
    for k, v in pairs(overrides or {}) do i[k] = v end
    return i
end

-- ---------------------------------------------------------------------------
-- Namespace + bootstrap invariants
-- ---------------------------------------------------------------------------

test("lifecycle: the addon exposes no public global (WG-01)", function()
    local NS = T.bootAddon()
    assertNil(rawget(_G, "WhatGroup"), "the addon must stay in its private namespace")
    assertTrue(NS.addon ~= nil, "NS.addon is the only handle")
end)

test("lifecycle: NS IS the addon object (AceAddon mixes into the namespace)", function()
    local NS = T.bootAddon()
    assertEqual(NS.addon, NS, "NS.addon aliases the same table")
end)

test("lifecycle: earlier files' fields survive NewAddon", function()
    local NS = T.bootAddon()
    -- locales, Util, Compat and Database all hang fields on NS BEFORE
    -- AceAddon:NewAddon runs; NewAddon must preserve them.
    for _, field in ipairs({ "L", "Util", "Compat", "Windows", "SafeToString" }) do
        assertTrue(NS[field] ~= nil, "NewAddon dropped NS." .. field)
    end
    assertEqual(type(NS.RunMigrations), "function")
end)

test("lifecycle: the shared chat prefix is the cyan [WG] tag", function()
    local NS = T.bootAddon()
    assertEqual(NS.PREFIX, "|cff00FFFF[WG]|r")
end)

test("lifecycle: NS.Print, WhatGroup._print and NS.Util.print are one seam", function()
    local NS = T.bootAddon()
    assertEqual(NS.Print, NS.Util.print)
    assertEqual(NS.addon._print, NS.Util.print)
end)

test("lifecycle: debug state is session-only and starts off", function()
    local NS = T.bootAddon()
    assertFalse(NS.State.debug)
    assertNil(NS.addon.db.profile.debug, "it is never persisted (WG-12)")
end)

-- ---------------------------------------------------------------------------
-- OnInitialize / OnEnable
-- ---------------------------------------------------------------------------

test("lifecycle: OnInitialize builds the db from the schema defaults", function()
    local NS = T.bootAddon()
    assertTrue(NS.addon.db ~= nil)
    assertEqual(NS.addon.db.profile.enabled, true)
    assertEqual(NS.addon.db.global.schemaVersion, 2)
end)

test("lifecycle: OnInitialize registers both slash verbs", function()
    local NS, _, mock = T.bootAddon()
    local AceConsole = mock.LibStub("AceConsole-3.0")
    assertEqual(AceConsole.commands["wg"], "ACECONSOLE_WG")
    assertEqual(AceConsole.commands["whatgroup"], "ACECONSOLE_WHATGROUP")
    -- Both route to OnSlashCommand. The kit's handler looks the method up when the verb is typed,
    -- so a spy put in its place hears exactly what each verb delivers.
    local heard = {}
    NS.addon.OnSlashCommand = function(_, input) heard[#heard + 1] = input end
    AceConsole:__slash("wg", "one")
    AceConsole:__slash("whatgroup", "two")
    assertEqual(table.concat(heard, ","), "one,two")
end)

test("lifecycle: OnEnable registers the two capture events", function()
    local NS = T.enableAddon()
    assertTrue(NS.addon.__events["GROUP_ROSTER_UPDATE"])
    assertTrue(NS.addon.__events["LFG_LIST_APPLICATION_STATUS_UPDATED"])
end)

test("lifecycle: no events are registered before OnEnable", function()
    local NS = T.bootAddon()
    assertNil(NS.addon.__events["GROUP_ROSTER_UPDATE"])
end)

test("lifecycle: OnEnable seeds wasInGroup from the current roster state", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon:OnEnable()
    dropPickerStart(NS, mock)
    NS.addon.pendingInfo = pending()
    -- Already in a group at login → GROUP_ROSTER_UPDATE is not a transition,
    -- so it must not fire a join notify for a group we were already in.
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(#mock.__timers, 0)
end)

-- ---------------------------------------------------------------------------
-- File-load post-hooks (installed at load, NOT in OnEnable — taint)
-- ---------------------------------------------------------------------------

test("lifecycle: the ApplyToGroup hook installs at file load", function()
    local _, _, mock = T.newAddon()
    assertEqual(#(mock.hooks["ApplyToGroup"] or {}), 1)
end)

test("lifecycle: the ApplyToGroup hook routes into the capture pipeline", function()
    local NS, _, mock = T.bootAddon()
    mock.searchResults[42] = { name = "Hooked Group", activityIDs = { 500 } }
    mock.activities[500] = { fullName = "Somewhere", mapID = 111 }
    mock.fireHook("ApplyToGroup", 42)
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 42, "applied")
    mock.searchResults[42] = nil
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 42, "inviteaccepted")
    assertEqual(NS.addon.pendingInfo.title, "Hooked Group")
end)

-- ---------------------------------------------------------------------------
-- The details chat link, clicked through Blizzard's own SetItemRef
-- ---------------------------------------------------------------------------
--
-- Every click below goes through `mock.SetItemRef`, the transcription of Blizzard's (wow_mock.lua,
-- fidelity note 7), with the link the notification actually printed. Firing a recorded post-hook
-- by hand, which these cases did until 2026-09-12, skips the part of the click that failed in the
-- client: Blizzard's own body, which ran first and fell through to the ItemRef tooltip for an
-- unregistered link type before any hook of ours could run.

-- The details link, taken out of the chat line ShowNotification printed and returned as the chat
-- frame hands it to SetItemRef: the link data, then the whole hyperlink as the text.
local function detailsLink(NS, mock)
    local mark = #mock.prints
    NS.addon:ShowNotification()
    for i = mark + 1, #mock.prints do
        local data, display = mock.prints[i]:match("|H(.-)|h(.-)|h")
        if data and display:find("Click here", 1, true) then
            return data, "|H" .. data .. "|h" .. display .. "|h"
        end
    end
    error("ShowNotification printed no details link")
end

local function popupShown(mock)
    return mock.frames["WhatGroupFrame"] ~= nil and mock.frames["WhatGroupFrame"]:IsShown()
end

--- The live EventRegistry owners for one event, read off the kit's survey (revision 26), where each
--- callback is a `{ kind = "callback", event, owner }` row.
local function callbackOwners(mock, event)
    local out = {}
    for _, r in ipairs(mock.__registrations()) do
        if r.kind == "callback" and r.event == event then out[#out + 1] = r.owner end
    end
    return out
end

local function holdsCallback(mock, event, owner)
    for _, o in ipairs(callbackOwners(mock, event)) do
        if o == owner then return true end
    end
    return false
end

test("chat link: the details link is Blizzard's addon link type, addon:WhatGroup:show", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    assertEqual((detailsLink(NS, mock)), "addon:WhatGroup:show")
end)

test("chat link: a click through SetItemRef opens the popup and never reaches the ItemRef fallthrough", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local data, text = detailsLink(NS, mock)
    mock.SetItemRef(data, text, "LeftButton", mock.frames[1])
    assertTrue(popupShown(mock), "the popup opened")
    assertEqual(#mock.itemRefFallthrough, 0, "Blizzard handled the link; nothing reached the tooltip")
end)

test("chat link: a shift-click opens the popup and never reaches HandleModifiedItemClick", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local data, text = detailsLink(NS, mock)
    mock.modifiedClick = true
    mock.SetItemRef(data, text, "LeftButton", mock.frames[1])
    assertTrue(popupShown(mock))
    assertEqual(#mock.itemRefFallthrough, 0, "the modified-click fallthrough never ran")
end)

test("chat link: a stale link prints the hint, opens nothing and never reaches the fallthrough", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local data, text = detailsLink(NS, mock)
    NS.addon.pendingInfo = nil   -- the group was left, or /reload ran; the line is still in chat
    mock.SetItemRef(data, text, "LeftButton", mock.frames[1])
    assertNil(mock.frames["WhatGroupFrame"], "no 'No data' popup for a dead link")
    assertTrue(mock.prints[#mock.prints]:find("no longer available", 1, true) ~= nil)
    assertEqual(#mock.itemRefFallthrough, 0)
end)

test("chat link: another addon's addon: link is not ours", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    for _, data in ipairs({ "addon:OtherAddon:show", "addon:WhatGroupExtra:show" }) do
        mock.SetItemRef(data, "|H" .. data .. "|h[x]|h", "LeftButton", mock.frames[1])
    end
    assertNil(mock.frames["WhatGroupFrame"], "another addon's link must not open our popup")
    assertEqual(#mock.prints, mark, "nor print our stale-link hint")
    local ok = pcall(function() mock.EventRegistry:TriggerEvent("SetItemRef", nil, "", "LeftButton") end)
    assertTrue(ok, "a non-string link must not raise inside the callback")
end)

test("chat link: an item link goes to the ItemRef tooltip, not to us", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    mock.SetItemRef("item:12345", "|Hitem:12345|h[Some Item]|h", "LeftButton", mock.frames[1])
    assertNil(mock.frames["WhatGroupFrame"])
    assertEqual(#mock.itemRefFallthrough, 1, "the item link took Blizzard's normal path")
    assertEqual(mock.itemRefFallthrough[1].link, "item:12345")
end)

test("chat link: the SetItemRef callback registers at file load, exactly once", function()
    -- A re-registration by the same owner REPLACES in the client and in the kit's registry, so the
    -- live survey alone cannot show "registered twice". The calls are counted as they are made,
    -- through a pass-through installed before any source loads.
    local calls = 0
    local NS, _, mock = T.newAddon({ mock = function(m)   -- file load only: no OnInitialize, no OnEnable
        local register = m.EventRegistry.RegisterCallback
        m.EventRegistry.RegisterCallback = function(self, event, ...)
            if event == "SetItemRef" then calls = calls + 1 end
            return register(self, event, ...)
        end
    end })
    assertEqual(calls, 1, "one RegisterCallback, at file load")
    assertTrue(holdsCallback(mock, "SetItemRef", NS.addon), "owned by the addon object")
    assertNil(mock.hooks["SetItemRef"], "no SetItemRef post-hook on a client with the addon link path")
    NS.addon:OnInitialize()
    NS.addon:OnEnable()
    assertEqual(calls, 1, "and the lifecycle adds none")
end)

test("lifecycle: disable drops the SetItemRef callback and enable restores exactly one", function()
    -- slash-commands-§7: EventRegistry has a real unregister, so the stand-down must use it rather
    -- than lean on the IsStoodDown gate the hooksecurefunc fallback needs.
    -- red under: dropping the EventRegistry:UnregisterCallback in NS.StandDown, or the
    -- registerLinkCallback() call in NS.StandUp.
    local NS, _, mock = T.enableAddon()
    local function owners() return #callbackOwners(mock, "SetItemRef") end
    assertTrue(holdsCallback(mock, "SetItemRef", NS.addon), "registered while enabled")
    NS.addon:OnSlashCommand("disable")
    assertFalse(holdsCallback(mock, "SetItemRef", NS.addon), "gone after /wg disable")
    assertEqual(owners(), 0, "and no other owner stands in for it")
    NS.addon:OnSlashCommand("enable")
    assertTrue(holdsCallback(mock, "SetItemRef", NS.addon), "back after /wg enable")
    assertEqual(owners(), 1, "exactly one owner key")
end)

-- A client without Blizzard's addon-link path: the old unregistered link and the post-hook come
-- back. Its click still falls through to the ItemRef tooltip before the hook runs, which is the
-- cost that fallback carries, so the case asserts it rather than hiding it.
for _, shape in ipairs({
    { name = "no EventRegistry",   strip = function(m) m.EventRegistry = nil end },
    { name = "no LinkTypes.AddOn", strip = function(m) m.LinkTypes = {} end },
}) do
    test("chat link: degraded (" .. shape.name .. ") falls back to the WhatGroup: link and the post-hook", function()
        local NS, _, mock = T.bootAddon({ mock = shape.strip })
        assertEqual(#(mock.hooks["SetItemRef"] or {}), 1, "the post-hook installs at file load")
        assertEqual(#callbackOwners(mock, "SetItemRef"), 0, "and nothing is registered")
        NS.addon.pendingInfo = pending()
        local data, text = detailsLink(NS, mock)
        assertEqual(data, "WhatGroup:show")
        mock.SetItemRef(data, text, "LeftButton", mock.frames[1])
        assertTrue(popupShown(mock), "the post-hook opened the popup")
        assertEqual(#mock.itemRefFallthrough, 1, "after Blizzard fell through, as it does for this link")
    end)
end

test("chat link: the degraded post-hook ignores links that aren't ours", function()
    local NS, _, mock = T.bootAddon({ mock = function(m) m.EventRegistry = nil end })
    NS.addon.pendingInfo = pending()
    mock.SetItemRef("item:12345", "|Hitem:12345|h[Some Item]|h", "LeftButton", mock.frames[1])
    assertNil(mock.frames["WhatGroupFrame"], "another link must not open our popup")
end)

test("chat link: the degraded post-hook ignores a non-string link argument", function()
    local NS, _, mock = T.bootAddon({ mock = function(m) m.EventRegistry = nil end })
    NS.addon.pendingInfo = pending()
    local ok = pcall(function() mock.fireHook("SetItemRef", nil, "", "LeftButton") end)
    assertTrue(ok, "a nil link must not raise inside the hook")
    assertNil(mock.frames["WhatGroupFrame"])
end)

-- ---------------------------------------------------------------------------
-- GROUP_ROSTER_UPDATE
-- ---------------------------------------------------------------------------

test("lifecycle: joining a group with a capture waiting fires the notify", function()
    local NS, _, mock = enableAddon()
    NS.addon.pendingInfo = pending()
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(#mock.__timers, 1)
end)

test("lifecycle: a roster tick while already grouped is not a transition", function()
    local NS, _, mock = enableAddon()
    NS.addon.pendingInfo = pending()
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    mock.__fireTimers()
    NS.addon:GROUP_ROSTER_UPDATE()
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(#mock.__timers, 0, "repeat ticks schedule nothing")
end)

test("lifecycle: leaving the group wipes the capture", function()
    local NS, _, mock = enableAddon()
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    NS.addon.pendingInfo = pending()
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()
    assertNil(NS.addon.pendingInfo)
end)

test("lifecycle: leaving the group cancels an in-flight notify", function()
    local NS, _, mock = enableAddon()
    NS.addon.pendingInfo = pending()
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(mock.__fireTimers(), 0)
end)

-- An outstanding application, applied while solo: the queued capture is the only copy once the
-- fresh fetch at "inviteaccepted" comes back empty, so whether it survived is readable on pendingInfo.
local function applySolo(NS, mock)
    mock.searchResults[100] = { name = "Queued Group", leaderName = "L", numMembers = 3,
        voiceChat = "", generalPlaystyle = 0, playstyleString = "", age = 0, activityIDs = { 500 } }
    mock.activities[500] = { fullName = "Q", mapID = 111 }
    NS.addon:OnApplyToGroup(100, false, false, true)
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 100, "applied")
    mock.searchResults[100] = nil   -- the fresh re-fetch at accept time finds nothing
end

test("lifecycle: a roster tick while solo keeps an outstanding application's capture", function()
    -- GROUP_ROSTER_UPDATE can arrive while ungrouped (a zone change, a hearth) with an application
    -- still out. Its capture ends through APPLICATION_ENDED or "inviteaccepted", not through a
    -- roster tick: only the in-group -> out-of-group edge is a group leave.
    -- red under: wipe the whole capture on every ungrouped tick.
    local NS, _, mock = enableAddon()
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()
    applySolo(NS, mock)
    NS.addon:GROUP_ROSTER_UPDATE()   -- still solo: not a leave
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 100, "inviteaccepted")
    assertTrue(NS.addon.pendingInfo ~= nil, "the queued capture survived the solo tick")
    assertEqual(NS.addon.pendingInfo.title, "Queued Group")
    assertTrue(NS.addon.pendingInfo.appliedRoles.damage, "with the roles it was applied as")
end)

test("lifecycle: a roster tick while solo still clears a stale accepted capture", function()
    -- An accepted invite that never turned into a group leaves pendingInfo behind; a solo tick
    -- drops it (and its notify) as it always did. Only the outstanding applications are spared.
    local NS, _, mock = enableAddon()
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()
    NS.addon.pendingInfo = pending()
    NS.addon:GROUP_ROSTER_UPDATE()
    assertNil(NS.addon.pendingInfo)
end)

test("lifecycle: leaving the group wipes outstanding applications too", function()
    local NS, _, mock = enableAddon()
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    applySolo(NS, mock)
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()   -- the leave edge
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 100, "inviteaccepted")
    assertNil(NS.addon.pendingInfo, "the leave dropped the queued capture")
end)

test("lifecycle: rejoining after a leave fires a fresh notify", function()
    local NS, _, mock = enableAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:GROUP_ROSTER_UPDATE()
    mock.__fireTimers()
    mock.inGroup = false
    NS.addon:GROUP_ROSTER_UPDATE()
    mock.inGroup = true
    NS.addon.pendingInfo = pending({ title = "Next Group" })
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(#mock.__timers, 1)
end)

test("lifecycle: the retail ordering (ROSTER before inviteaccepted) still notifies", function()
    local NS, _, mock = enableAddon()
    -- On retail GROUP_ROSTER_UPDATE usually lands BEFORE the inviteaccepted
    -- status, i.e. while pendingInfo is still nil — so the transition is missed
    -- and only the inviteaccepted fallback can catch up.
    mock.inGroup = true
    NS.addon:GROUP_ROSTER_UPDATE()
    assertEqual(#mock.__timers, 0, "the transition passed with nothing to show")

    mock.searchResults[7] = { name = "Late Group", activityIDs = { 500 } }
    mock.activities[500] = { fullName = "Somewhere", mapID = 111 }
    NS.addon:LFG_LIST_APPLICATION_STATUS_UPDATED("evt", 7, "inviteaccepted")
    assertEqual(#mock.__timers, 1, "the inviteaccepted path catches up")
    mock.__fireTimers()
    assertEqual(NS.addon.pendingInfo.title, "Late Group")
end)

-- ---------------------------------------------------------------------------
-- InitSummary (debug-logging-§5)
-- ---------------------------------------------------------------------------

test("lifecycle: InitSummary reflects live runtime state", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon.Settings.Helpers.Set("enabled", false)
    local s = NS.addon:InitSummary()
    assertTrue(s:find("enabled=false", 1, true) ~= nil)
    assertTrue(s:find("inGroup=true", 1, true) ~= nil)
end)

test("lifecycle: InitSummary is safe before the db exists", function()
    local NS = T.newAddon()   -- no OnInitialize → no db
    local ok, s = pcall(function() return NS.addon:InitSummary() end)
    assertTrue(ok, "the summary must not raise pre-login")
    assertTrue(s:find("WhatGroup v", 1, true) ~= nil)
end)

-- ---------------------------------------------------------------------------
-- /wg config
-- ---------------------------------------------------------------------------

local function runCmd(NS, name, rest)
    for _, c in ipairs(NS.addon.COMMANDS) do
        -- Positional triples, and the handler takes `rest` ALONE: the library calls
        -- entry[3](rest), never entry[3](self, rest).
        if c[1] == name then return c[3](rest) end
    end
    error("no command: " .. tostring(name))
end

test("lifecycle: /wg config opens the parent settings category", function()
    local NS, _, mock = T.enableAddon()
    runCmd(NS, "config")
    assertEqual(#mock.openedTo, 1)
    assertEqual(mock.openedTo[1], mock.categories[1]:GetID())
end)

test("lifecycle: /wg config is refused during combat (options-ui-§2)", function()
    local NS, _, mock = T.enableAddon()
    mock.combat = true
    runCmd(NS, "config")
    assertEqual(#mock.openedTo, 0, "no defer-and-replay; it simply refuses")
    assertTrue(mock.prints[#mock.prints]:find("combat", 1, true) ~= nil)
end)

-- options-ui-§9: the category still registers at login with no user action; in combat the library
-- parks it and lands it at combat end, before `/wg config` can be run out of combat.
-- red under: LibKa0s Options registering immediately under InCombatLockdown (pre-LK-25)
test("lifecycle: a login taken in combat registers the panel at combat end", function()
    local NS, env, mock = T.bootAddon()
    mock.combat = true
    NS.addon:OnEnable()
    assertEqual(#mock.categories, 0, "the login registration is parked in combat")
    mock.combat = false
    local park = env.LibStub("LibKa0s-Options-1.0").__parkFrame
    assertTrue(park ~= nil and park.__events.PLAYER_REGEN_ENABLED, "the park listens for combat end")
    park.__fire("OnEvent", "PLAYER_REGEN_ENABLED")
    assertEqual(#mock.categories, 2, "the category is in the AddOns list once combat ends")
    runCmd(NS, "config")
    assertEqual(#mock.categories, 2, "and runConfig's fallback call registers nothing more")
    assertEqual(#mock.openedTo, 1)
end)

-- ---------------------------------------------------------------------------
-- /wg test and /wg show
-- ---------------------------------------------------------------------------

test("lifecycle: /wg test notify previews a synthetic capture through the full flow", function()
    local NS, _, mock = T.bootAddon()
    local mark = #mock.prints
    runCmd(NS, "test", "notify")
    assertNil(NS.addon.pendingInfo, "the sample is previewed, never made the pending capture")
    assertTrue(#mock.prints > mark, "the chat summary printed")
    assertTrue(mock.frames["WhatGroupFrame"]:IsShown(), "and the popup opened")
end)

-- THIS CASE REVERSED. It used to read "/wg test notify bypasses the master switch", and pinned
-- that a preview still worked with the addon disabled. slash-commands-§2, made precise in
-- standard v2.54.0, names a verb that "tests" as one that DRIVES THE ADDON'S FEATURES, so the
-- refusal covers `/wg test` in all three of its forms. The addon takes that SHOULD
-- (settings/Slash.lua's gate), which is a deliberate change to shipped behavior rather than a
-- consequence of one.
--
-- The preview is not lost, and that is why the trade is worth taking: the panel's own **Test**
-- button runs the same WhatGroup:RunTest body, and a player standing in the settings panel with
-- the addon switched off is looking at the Enable checkbox while they click it.
test("lifecycle: /wg test notify refuses while the master switch is off", function()
    -- THROUGH THE DISPATCHER, not through the COMMANDS row. The gate is the library's since Slash
    -- minor 13 and it sits in dispatch, after the COMMANDS lookup -- which is what keeps a TYPO
    -- answering `unknown command` rather than "the addon is disabled". `runCmd` reaches entry[3]
    -- directly and would walk straight past it, so a case written that way would assert on the
    -- handler rather than on the surface a player actually types at.
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("enabled", false)
    local mark = #mock.prints
    NS.addon:OnSlashCommand("test notify")
    assertNil(NS.addon.pendingInfo, "no synthetic capture was injected")
    assertEqual(#mock.prints - mark, 1, "one line, and no chat summary behind it")
    assertTrue(mock.prints[#mock.prints]:find("/wg enable", 1, true) ~= nil,
        "naming the verb that turns the addon back on")
end)

test("lifecycle: the panel Test button previews in chat only while the addon is disabled", function()
    -- The surviving preview route, and the reason the verb can afford to refuse. The button is a
    -- panel control rather than a slash verb, so slash-commands-§2 does not reach it, and a
    -- player who is in the panel can see the Enable checkbox from where they clicked.
    --
    -- CHAT ONLY. A stood-down addon builds no popup for it: no secure teleport button, no
    -- UISpecialFrames proxy, and nothing withheld by the gate, whose re-show arm would otherwise
    -- put the sample on screen unasked the moment the addon is enabled again (WG-R-04).
    -- red under: gateWithheld re-show arm
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("enabled", false)
    local mark = #mock.prints
    NS.addon:RunTest()
    local printed = false
    for i = mark + 1, #mock.prints do
        if mock.prints[i]:find(NS.addon:SampleInfo().title, 1, true) then printed = true end
    end
    assertTrue(printed, "the chat preview still runs from the panel")
    assertNil(mock.frames["WhatGroupFrame"], "no popup frame was built")
    assertNil(NS.addon.pendingInfo, "and no capture was injected")
    NS.addon.Settings.Helpers.Set("enabled", true)
    local f = mock.frames["WhatGroupFrame"]
    assertTrue(f == nil or not f:IsShown(), "re-enabling shows nothing unasked")
end)

test("lifecycle: /wg test notify fires immediately, without the notify delay", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.delay", 8)
    local mark = #mock.prints
    runCmd(NS, "test", "notify")
    assertTrue(#mock.prints > mark, "the preview is synchronous, not scheduled")
    assertEqual(#mock.__timers, 0)
end)

test("lifecycle: /wg show opens the popup when a capture exists", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    runCmd(NS, "show")
    assertTrue(mock.frames["WhatGroupFrame"]:IsShown())
end)

test("lifecycle: /wg show with no capture prints a hint and opens nothing", function()
    local NS, _, mock = T.bootAddon()
    runCmd(NS, "show")
    assertNil(mock.frames["WhatGroupFrame"])
    assertTrue(mock.prints[#mock.prints]:find("No group info available", 1, true) ~= nil)
end)

-- ---------------------------------------------------------------------------
-- /wg reset
-- ---------------------------------------------------------------------------

-- `reset` takes a PATH now (convergence #1). The global wipe moved to `resetall`, which kept the
-- confirmation the destructive path has always had — on BOTH entry points, since it and the panel's
-- Defaults button reach one OnAccept body.

test("lifecycle: /wg reset <path> resets one setting, with no confirmation", function()
    local NS, _, mock = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    H.Set("notify.delay", 5)
    H.Set("notify.showLeader", false)
    local before = #mock.popups
    runCmd(NS, "reset", "notify.delay")
    assertEqual(H.Get("notify.delay"), 0, "the named row went back to its default")
    assertEqual(H.Get("notify.showLeader"), false, "and nothing else moved")
    assertEqual(#mock.popups, before, "a one-row reset is not destructive enough to confirm")
end)

test("lifecycle: a bare /wg reset explains the change rather than resetting or erroring", function()
    -- It ships with a deprecation message rather than silently: the old form still PARSES as
    -- something, so "Usage: /wg reset <path>" would tell a user their syntax is wrong rather than
    -- that the verb changed.
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.delay", 5)
    local mark = #mock.prints
    runCmd(NS, "reset")
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 5, "nothing was reset")
    local said, pointed = false, false
    for i = mark + 1, #mock.prints do
        if mock.prints[i]:find("takes a setting PATH", 1, true) then said = true end
        if mock.prints[i]:find("/wg resetall", 1, true) then pointed = true end
    end
    assertTrue(said, "it says what changed")
    assertTrue(pointed, "and names the replacement for the old behavior")
end)

test("lifecycle: /wg resetall asks for confirmation rather than resetting outright", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.delay", 5)
    runCmd(NS, "resetall")
    assertEqual(mock.popups[#mock.popups], "WHATGROUP_RESET_ALL")
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 5)
end)

test("lifecycle: /wg resetall and the Defaults button share one OnAccept body", function()
    local NS, env = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.delay", 5)
    runCmd(NS, "resetall")
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 0)
end)
