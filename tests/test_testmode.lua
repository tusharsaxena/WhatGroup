-- tests/test_testmode.lua — the popup's test mode (options-ui-§15, preview-mode): the session-only
-- `Test mode` checkbox in General > Master controls, composed from `testModePath`, that puts the
-- popup up with placeholder group info and leaves it there until it is turned off.
--
-- What it must never do is touch `pendingInfo`: the placeholder is a record of its own, so a real
-- capture the player is still holding survives a round of placing the popup. And it must never be
-- on in a fight: it is refused in combat and ends at PLAYER_REGEN_DISABLED, because the popup
-- parents a secure button.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local PATH = "state.testMode"

local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local body = f:read("*a")
    f:close()
    return body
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

local function popup(mock) return mock.frames["WhatGroupFrame"] end

local function onScreen(mock)
    local f = popup(mock)
    return f ~= nil and f:IsShown() and f:GetAlpha() > 0
end

-- The Group row's value: the second FontString on the popup's content frame, which is the popup
-- child carrying the most FontStrings (tests/test_frame.lua's `fields` explains the layout).
local function groupText(mock)
    local content, most = nil, 0
    for _, kid in ipairs(popup(mock).__children or {}) do
        local n = #(kid.__fontStrings or {})
        if n > most then content, most = kid, n end
    end
    assertTrue(content ~= nil, "the popup content frame must exist")
    return content.__fontStrings[2]:GetText()
end

local function closeButton(mock)
    for _, kid in ipairs(popup(mock).__children or {}) do
        if kid.__text == "Close" and kid.__scripts and kid.__scripts.OnClick then return kid end
    end
end

local function pressEscape(mock)
    for _, name in ipairs(mock.UISpecialFrames) do
        local fr = mock.frames[name]
        if fr and fr:IsShown() then fr:Hide() end
    end
end

local function printedSince(mock, mark, needle)
    for i = mark + 1, #mock.prints do
        if mock.prints[i]:find(needle, 1, true) then return true end
    end
    return false
end

-- The General page, open on its first tab (Master controls), the way the client opens it.
local function openGeneral()
    local NS, env, mock = T.enableAddon()
    local general = mock.frames["WhatGroupGeneralPanel"]
    general:Show()
    mock.fireCTimers()
    return NS, env, mock
end

-- The LAST checkbox with this label: a refresh can re-render, and the stale widget stays in the
-- mock's ledger.
local function checkbox(mock, label)
    local found
    for _, w in ipairs(mock.aceWidgets) do
        if w.type == "CheckBox" and w.labelText == label then found = w end
    end
    return found
end

local function on(NS)  NS.addon.Settings.Helpers.Set(PATH, true)  end
local function isOn(NS) return NS.addon.Settings.Helpers.Get(PATH) end

-- `/wg test <rest>`, through the COMMANDS row the dispatcher runs (handler takes `rest` alone).
local function wgTest(NS, rest)
    for _, c in ipairs(NS.addon.COMMANDS) do
        if c[1] == "test" then return c[3](rest or "") end
    end
    error("no test verb")
end

-- ---------------------------------------------------------------------------
-- The verb: `/wg test` IS the test mode, on the checkbox's own setter
-- ---------------------------------------------------------------------------

test("testmode: bare /wg test toggles test mode, and the checkbox follows", function()
    -- red under: /wg test still running the one-shot RunTest flow.
    local NS, _, mock = openGeneral()
    NS.addon.pendingInfo = pending()
    wgTest(NS, "")
    assertTrue(isOn(NS), "the first /wg test turns it on")
    assertTrue(onScreen(mock))
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "showing the sample")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun", "and no capture was injected")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), true, "the box follows the verb")
    wgTest(NS, "")
    assertFalse(isOn(NS), "the second turns it off")
    assertFalse(onScreen(mock))
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false)
end)

test("testmode: /wg test on|off sets it, and repeating either changes nothing", function()
    local NS, _, mock = T.enableAddon()
    wgTest(NS, "on")
    assertTrue(isOn(NS))
    wgTest(NS, "ON")
    assertTrue(isOn(NS), "on is on, whatever it was; case-insensitive")
    assertTrue(onScreen(mock))
    wgTest(NS, "off")
    assertFalse(isOn(NS))
    wgTest(NS, "off")
    assertFalse(isOn(NS), "off is off")
    assertFalse(onScreen(mock))
end)

test("testmode: /wg test in combat is refused with one line and leaves it off", function()
    -- options-ui-§15 (v2.48.0): a start during combat is refused, with one line, box unticked.
    local NS, _, mock = openGeneral()
    mock.combat = true
    local mark = #mock.prints
    wgTest(NS, "")
    assertFalse(isOn(NS), "refused")
    assertEqual(#mock.prints - mark, 1, "one line")
    assertTrue(printedSince(mock, mark, "cannot start test mode during combat"), "the host's own line")
    assertTrue(printedSince(mock, mark, "|cff808080"), "in gray")
    assertEqual(#mock.blocked, 0, "no protected call was attempted")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false, "the box stays unticked")
    wgTest(NS, "on")
    assertFalse(isOn(NS), "/wg test on is refused the same way")
end)

test("testmode: /wg test with an unknown word prints usage and changes nothing", function()
    local NS, _, mock = T.enableAddon()
    local mark = #mock.prints
    wgTest(NS, "sideways")
    assertFalse(isOn(NS))
    assertNil(NS.addon.pendingInfo, "and no one-shot flow ran either")
    assertTrue(printedSince(mock, mark, "/wg test"), "the usage names the verb")
    assertTrue(printedSince(mock, mark, "/wg test sparse"), "and the sparse state word (TS-2)")
    assertTrue(printedSince(mock, mark, "/wg test long"), "and the long state word (TS-3)")
    assertTrue(printedSince(mock, mark, "/wg test raid"), "and the raid state word (TS3-2)")
end)

test("testmode: the COMMANDS row describes the mode and the notify sub-word", function()
    local NS = T.newAddon()
    local desc
    for _, c in ipairs(NS.addon.COMMANDS) do
        if c[1] == "test" then desc = c[2] end
    end
    assertTrue(desc ~= nil and desc:find("test mode", 1, true) ~= nil, tostring(desc))
    assertTrue(desc:find("notify", 1, true) ~= nil, "it names /wg test notify")
end)

-- ---------------------------------------------------------------------------
-- The row (options-ui-§15)
-- ---------------------------------------------------------------------------

test("testmode: the Test mode row is composed right after the Debug console, on its own line",
function()
    -- red under: no `testModePath` in the MasterControls call, or a hand-written row.
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    local at
    for i, row in ipairs(S) do
        if row.path == PATH then at = i end
    end
    assertTrue(at ~= nil, "the row exists")
    -- Since LibKa0s v1.39.0 the row PAIRS beside Minimap button on the line below Lock frame /
    -- Debug console (compose minor 7, options-ui-§15): the always-present row takes column 1 and
    -- the optional one sits to its right, so an addon with no test mode draws no hole.
    assertEqual(S[at - 1].path, "global.minimap.shown", "beside the Minimap button row")
    assertEqual(S[at - 2].path, "state.debugConsole", "on the line below Lock frame / Debug console")
    local row = S[at]
    assertEqual(row.label, "Test mode")
    assertEqual(row.type, "bool")
    assertEqual(row.group, "Master controls")
    assertTrue(row.sessionOnly, "session-only")
    assertNil(row.startsLine, "it pairs beside Minimap button rather than opening a line")
    assertEqual(row.default, false, "declared default = false, so Reset all settings ends it")
    assertNil(readFile("settings/Schema.lua"):match('path%s*=%s*"state%.testMode"'),
        "composed by the library, never declared by hand")
    assertTrue(readFile("settings/Panel.lua"):find('testModePath%s*=%s*"state%.testMode"') ~= nil,
        "handed to the composer as testModePath")
end)

test("testmode: the row's tooltip is this addon's, not the composer's generic one", function()
    local NS = T.newAddon()
    local tip = NS.addon.Settings.Helpers.FindSchema(PATH).tooltip
    assertTrue(type(tip) == "string" and tip:find("popup", 1, true) ~= nil,
        "it says what test mode shows here: " .. tostring(tip))
end)

test("testmode: it is session-only and never reaches db.profile", function()
    local NS = T.bootAddon()
    assertFalse(isOn(NS), "off at login")
    assertNil(NS.addon.Settings.BuildDefaults().profile.state, "no default is stored for it")
    on(NS)
    assertTrue(isOn(NS))
    assertNil(NS.addon.db.profile.state, "nothing was written to the profile")
    assertNil(NS.addon.db.profile.testMode)
end)

-- ---------------------------------------------------------------------------
-- On and off
-- ---------------------------------------------------------------------------

test("testmode: ticking the box shows the popup with placeholder content, pendingInfo untouched",
function()
    local NS, _, mock = openGeneral()
    local real = pending()
    NS.addon.pendingInfo = real
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    assertTrue(isOn(NS), "the mode is on")
    assertTrue(onScreen(mock), "the popup is up")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "showing the placeholder capture")
    assertEqual(NS.addon.pendingInfo, real, "the real capture is the same table, untouched")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), true, "and the box reads ticked")
end)

test("testmode: with no capture at all, it still shows the placeholder and leaves pendingInfo nil",
function()
    local NS, _, mock = T.enableAddon()
    on(NS)
    assertTrue(onScreen(mock))
    assertEqual(groupText(mock), NS.addon:SampleInfo().title)
    assertNil(NS.addon.pendingInfo, "test mode never injects a capture")
end)

test("testmode: it shows the popup whatever General visibility and Open Automatically say",
function()
    -- An explicit request to see the popup, so neither the join-time autoShow nor the visibility
    -- gate applies to it.
    local NS, _, mock = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    H.Set("visibility", "never")
    H.Set("frame.autoShow", false)
    on(NS)
    assertTrue(onScreen(mock), "visibility = never does not stop test mode")
    H.Set("visibility", "outOfCombat")
    H.Set("visibility", "always")
    assertTrue(onScreen(mock), "and moving the gate while it is up does not take it down")
end)

test("testmode: unticking hides the popup and puts the real capture back", function()
    local NS, _, mock = openGeneral()
    NS.addon.pendingInfo = pending()
    local cb = checkbox(mock, "Test mode")
    cb:Fire("OnValueChanged", true)
    checkbox(mock, "Test mode"):Fire("OnValueChanged", false)
    assertFalse(isOn(NS))
    assertFalse(onScreen(mock), "the popup went away with the mode")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false)
    NS.addon:ShowFrame()
    assertEqual(groupText(mock), "Stonevault Speedrun", "the real capture is what shows next")
end)

test("testmode: the popup's Close button ends test mode and unticks the box", function()
    local NS, _, mock = openGeneral()
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    local btn = closeButton(mock)
    btn.__scripts.OnClick(btn)
    assertFalse(onScreen(mock))
    assertFalse(isOn(NS), "closing the placeholder popup turns test mode off")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false, "and the box follows")
end)

test("testmode: ESC ends test mode and unticks the box", function()
    local NS, _, mock = openGeneral()
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    pressEscape(mock)
    assertFalse(onScreen(mock))
    assertFalse(isOn(NS))
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false)
end)

test("testmode: the lock is honored while it is up", function()
    -- Test mode shows the popup; it does not unlock it. `locked` is read at drag time.
    local NS, _, mock = T.enableAddon()
    NS.addon.Settings.Helpers.Set("locked", true)
    on(NS)
    -- The FIRST frame with an OnMouseUp is the title bar (tests/frame_fixture.lua's dragHandle): the
    -- test strip, built after it, carries one too for its right-click menu (TS-1).
    local handle
    for _, fr in ipairs(mock.frames) do
        if fr.__scripts.OnMouseUp then handle = fr; break end
    end
    local started = false
    local f = popup(mock)
    local orig = f.StartMoving
    f.StartMoving = function(...) started = true; if orig then return orig(...) end end
    handle.__scripts.OnMouseDown(handle)
    assertFalse(started, "a locked popup does not drag in test mode either")
    NS.addon.Settings.Helpers.Set("locked", false)
    handle.__scripts.OnMouseDown(handle)
    assertTrue(started, "unlocked, it drags")
end)

-- ---------------------------------------------------------------------------
-- The marker (preview-mode, *Where the strip sits*; anti-pattern #97; TS-1 of
-- docs/test-sim/2026-12-09/)
-- ---------------------------------------------------------------------------

local function contentFrame(mock)
    local content, most = nil, 0
    for _, kid in ipairs(popup(mock).__children or {}) do
        local n = #(kid.__fontStrings or {})
        if n > most then content, most = kid, n end
    end
    return content
end

-- The body's top offset under the title bar: content's TOPLEFT y (FrameLayout.Build's -8, less the
-- strip's offset while it shows), and the frame it hangs off.
local function bodyTop(mock)
    local point, rel, relPoint, _, y = contentFrame(mock):GetPoint(1)
    assertEqual(point, "TOPLEFT")
    assertEqual(relPoint, "BOTTOMLEFT", "content hangs off the title bar")
    return y, rel
end

local function testStrip(mock)
    local f = popup(mock)
    return f and f.testStrip
end

test("testmode: test mode shows the amber strip under the title bar, and every end hides it", function()
    -- red under: the popup drawing the sample with no strip (before TS-1).
    local NS, env, mock = openGeneral()
    local H = env.LibStub("LibKa0s-Widgets-1.0").TEST_STRIP.HEIGHT
    local ends = {
        { "/wg test off", function() wgTest(NS, "off") end },
        { "Close",        function() local b = closeButton(mock); b.__scripts.OnClick(b) end },
        { "ESC",          function() pressEscape(mock) end },
        { "combat start", function()
            mock.combat = true
            mock.__fireEvent("PLAYER_REGEN_DISABLED")
        end },
    }
    for _, e in ipairs(ends) do
        mock.combat = false
        mock.__fireEvent("PLAYER_REGEN_ENABLED")
        on(NS)
        local s = testStrip(mock)
        assertTrue(s ~= nil and s:IsShown(), "the strip shows in test mode (" .. e[1] .. ")")
        assertEqual(s.kind, "test", "the amber flavor")
        assertEqual(s.text:GetText(), NS.L["TEST MODE: sample group info, not a real group."])
        local point, rel, relPoint = s:GetPoint(1)
        local top, bar = bodyTop(mock)
        assertEqual(point, "TOPLEFT")
        assertTrue(rel == bar, "docked to the title bar")
        assertEqual(relPoint, "BOTTOMLEFT", "directly under it")
        assertEqual(s:BodyOffset(), H, "the dock reports its height")
        assertEqual(top, -8 - H, "the body moved down by TEST_STRIP.HEIGHT")
        assertFalse((popup(mock).title:GetText() or ""):find("Test", 1, true) ~= nil,
            "one marker per mode: no title word while the strip shows")
        local blocked = #mock.blocked
        e[2]()
        assertFalse(isOn(NS), e[1] .. " ended test mode")
        assertFalse(s:IsShown(), "the strip hides on " .. e[1])
        assertEqual(bodyTop(mock), -8, "and the body moves back up on " .. e[1])
        assertEqual(#mock.blocked, blocked, "no protected write on " .. e[1])
    end
end)

test("testmode: the strip's right-click ends test mode and unticks the box", function()
    -- red under: a strip built with no onEnd (its menu has no row to end the mode).
    local NS, env, mock = openGeneral()
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    local s = testStrip(mock)
    local rows
    env.LibStub("LibKa0s-Widgets-1.0").ContextMenu = function(_, r) rows = r end
    assertTrue(s.__scripts.OnMouseUp ~= nil, "the strip takes the right-click")
    s.__scripts.OnMouseUp(s, "RightButton")
    assertTrue(rows ~= nil and rows[1] ~= nil, "the right-click opens a menu")
    rows[1].onClick()
    assertFalse(isOn(NS), "its first row ended test mode")
    assertFalse(s:IsShown())
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false, "and the box follows")
end)

test("testmode: the strip is built on test mode's first start, not with the popup (AT-SF-1)", function()
    -- red under: buildStrip in FrameLayout.Build, whose library dock watch re-anchors the hidden
    -- strip on every popup show and hide with test mode off (tests/perf.lua, combatGateFlipping).
    local NS, _, mock = openGeneral()
    NS.addon.pendingInfo = pending()
    NS.addon:ShowFrame()
    assertTrue(onScreen(mock), "the real capture is on screen")
    assertNil(testStrip(mock), "no strip until test mode first starts")
    on(NS)
    local s = testStrip(mock)
    assertTrue(s ~= nil and s:IsShown(), "the first start builds the strip and shows it")
    assertEqual(bodyTop(mock), -8 - s:BodyOffset(), "and the body moves down under it")
    wgTest(NS, "off")
    assertFalse(s:IsShown(), "the end hides it")
    on(NS)
    assertTrue(testStrip(mock) == s and s:IsShown(), "a later start shows the same strip")
end)

test("testmode: a load with no Widgets library marks test mode in the title", function()
    -- preview-mode, *One marker per mode on screen*: the header word stays the marker on a load with
    -- no Widgets library. red under: startTestMode leaving the title as it is.
    local NS, _, mock = T.enableAddon{ skip = { "libs/LibKa0s/Widgets.lua" } }
    on(NS)
    assertTrue(onScreen(mock))
    assertNil(testStrip(mock), "no strip without the library")
    local word = NS.L["Test mode"]
    assertTrue((popup(mock).title:GetText() or ""):find(word, 1, true) ~= nil,
        "the title carries the mode word: " .. tostring(popup(mock).title:GetText()))
    wgTest(NS, "off")
    assertFalse((popup(mock).title:GetText() or ""):find(word, 1, true) ~= nil, "and loses it at the end")
end)

-- ---------------------------------------------------------------------------
-- The one-shot preview's marker (preview-mode, *A preview that is not the test mode wears the test
-- strip*, v2.129.0; anti-pattern #97; TS2-1 of docs/test-sim/2026-12-16/): `/wg test notify` and the
-- panel's Test notification button put the sample on the popup, a window, so it wears its own amber
-- strip, `f.previewStrip`, beside test mode's.
-- ---------------------------------------------------------------------------

local function previewStrip(mock)
    local f = popup(mock)
    return f and rawget(f, "previewStrip")
end

-- Every way a one-shot preview starts: the four notify words and the button's RunTest().
local PREVIEW_STARTS = {
    { "notify",        function(NS) wgTest(NS, "notify") end },
    { "notify sparse", function(NS) wgTest(NS, "notify sparse") end },
    { "notify long",   function(NS) wgTest(NS, "notify long") end },
    { "notify raid",   function(NS) wgTest(NS, "notify raid") end },
    { "the button",    function(NS) NS.addon:RunTest() end },
}

-- Every way it ends, each on a fresh addon: the player's two dismissals, the two real shows, the
-- stand-down and the gate's hide at combat start.
local PREVIEW_ENDS = {
    { "Close",     function(_, mock) local b = closeButton(mock); b.__scripts.OnClick(b) end },
    { "ESC",       function(_, mock) pressEscape(mock) end },
    { "/wg show",  function(NS)
        for _, c in ipairs(NS.addon.COMMANDS) do if c[1] == "show" then c[3]("") end end
    end },
    { "the details link", function(NS) NS.addon:OnSetItemRef() end },
    { "the stand-down",   function(NS) NS.addon:OnSlashCommand("disable") end },
    { "a gate hide", function(NS, mock)
        NS.addon.db.profile.visibility = "outOfCombat"
        mock.combat = true
        mock.__fireEvent("PLAYER_REGEN_DISABLED")
    end },
}

local function assertPreviewStrip(NS, env, mock, label)
    local H = env.LibStub("LibKa0s-Widgets-1.0").TEST_STRIP.HEIGHT
    local s = previewStrip(mock)
    assertTrue(s ~= nil and s:IsShown(), "the preview strip shows (" .. label .. ")")
    assertEqual(s.kind, "test", "the amber flavor (" .. label .. ")")
    assertEqual(s.text:GetText(),
        NS.L["PREVIEW: sample group info from a test notification, not a real group."], label)
    local point, rel, relPoint = s:GetPoint(1)
    local top, bar = bodyTop(mock)
    assertEqual(point, "TOPLEFT")
    assertTrue(rel == bar, "docked to the title bar (" .. label .. ")")
    assertEqual(relPoint, "BOTTOMLEFT", "directly under it")
    assertEqual(top, -8 - H, "the body moved down by TEST_STRIP.HEIGHT (" .. label .. ")")
    local title = popup(mock).title:GetText() or ""
    assertFalse(title:find(NS.L["Preview"], 1, true) ~= nil or title:find(NS.L["Test mode"], 1, true) ~= nil,
        "one marker per mode: no title word while the strip shows (" .. label .. ")")
    local t = testStrip(mock)
    assertFalse(t ~= nil and t:IsShown(), "never both strips (" .. label .. ")")
    return s
end

test("testmode: the one-shot preview wears the amber strip naming the preview, and every end hides it", function()
    -- red under: the one-shot preview drawing the sample with no strip (before TS2-1).
    for _, start in ipairs(PREVIEW_STARTS) do
        local NS, env, mock = T.enableAddon()
        NS.addon.pendingInfo = pending({ title = "Real Group" })
        start[2](NS)
        assertTrue(onScreen(mock), start[1] .. " puts the popup up")
        assertPreviewStrip(NS, env, mock, start[1])
    end
    for _, e in ipairs(PREVIEW_ENDS) do
        local NS, env, mock = T.enableAddon()
        NS.addon.pendingInfo = pending({ title = "Real Group" })
        NS.addon:RunTest()
        local s = assertPreviewStrip(NS, env, mock, e[1])
        local blocked = #mock.blocked
        e[2](NS, mock)
        assertFalse(s:IsShown(), "the preview strip hides on " .. e[1])
        assertEqual(bodyTop(mock), -8, "and the body moves back up on " .. e[1])
        assertEqual(#mock.blocked, blocked, "no protected write on " .. e[1])
    end
end)

test("testmode: the preview strip comes back with an alpha re-show in combat, no protected write", function()
    -- A preview dismissed in a fight is soft-hidden (alpha 0, still shown); a second preview asked
    -- for in the same fight comes back by alpha alone, and its strip with it.
    -- red under: ShowFrame putting the preview up without marking it.
    local NS, env, mock = T.enableAddon()
    NS.addon:RunTest()
    mock.combat = true
    local b = closeButton(mock)
    b.__scripts.OnClick(b)
    assertFalse(onScreen(mock), "the dismissal took it off screen")
    assertFalse(previewStrip(mock):IsShown(), "and the strip down")
    local blocked = #mock.blocked
    NS.addon:RunTest()
    assertTrue(onScreen(mock), "the preview is back by alpha")
    assertPreviewStrip(NS, env, mock, "alpha re-show")
    assertEqual(#mock.blocked, blocked, "no protected write")
end)

test("testmode: a test-mode start over a preview swaps the strips, never both", function()
    -- red under: startTestMode leaving the preview strip up beside the test strip.
    local NS, env, mock = openGeneral()
    NS.addon:RunTest()
    local p = assertPreviewStrip(NS, env, mock, "before the tick")
    on(NS)
    assertFalse(p:IsShown(), "the preview strip comes down")
    assertTrue(testStrip(mock):IsShown(), "the test strip replaces it")
    wgTest(NS, "notify")
    assertFalse(testStrip(mock):IsShown(), "and a preview over test mode swaps them back")
    assertPreviewStrip(NS, env, mock, "after the swap back")
end)

test("testmode: the preview strip is built on the first preview, never by test mode or a real show", function()
    -- red under: the preview strip built with the popup (the dock watch would charge every show and
    -- hide, tests/perf.lua's combatGateFlipping).
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending()
    NS.addon:ShowFrame()
    on(NS)
    wgTest(NS, "off")
    assertNil(previewStrip(mock), "no preview strip before the first preview")
    NS.addon:RunTest()
    assertTrue(previewStrip(mock) ~= nil, "the first preview builds it")
end)

test("testmode: the preview strip's right-click ends the preview", function()
    -- red under: a preview strip built with no onEnd (its menu has no row to end the preview).
    local NS, env, mock = T.enableAddon()
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    NS.addon:RunTest()
    local s = previewStrip(mock)
    local rows
    env.LibStub("LibKa0s-Widgets-1.0").ContextMenu = function(_, r) rows = r end
    assertTrue(s.__scripts.OnMouseUp ~= nil, "the strip takes the right-click")
    s.__scripts.OnMouseUp(s, "RightButton")
    assertTrue(rows ~= nil and rows[1] ~= nil, "the right-click opens a menu")
    assertEqual(rows[1].label, NS.L["End preview"], "its row says what it ends")
    rows[1].onClick()
    assertFalse(onScreen(mock), "the popup is put away, the Close button's path")
    assertFalse(s:IsShown(), "and the strip with it")
    assertTrue(NS.addon:ToggleFrame(), "the launcher's Show window opens the popup")
    assertEqual(groupText(mock), "Real Group", "on the real capture: the preview is over")
    assertFalse(s:IsShown(), "a real show wears no preview strip")
end)

test("testmode: a one-shot preview on a load with no Widgets library marks the title", function()
    -- preview-mode, *One marker per mode on screen*. red under: ShowFrame leaving the title as it is.
    local NS, _, mock = T.enableAddon{ skip = { "libs/LibKa0s/Widgets.lua" } }
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    NS.addon:RunTest()
    assertTrue(onScreen(mock))
    assertNil(previewStrip(mock), "no strip without the library")
    local word = NS.L["Preview"]
    assertTrue((popup(mock).title:GetText() or ""):find(word, 1, true) ~= nil,
        "the title carries the preview word: " .. tostring(popup(mock).title:GetText()))
    local b = closeButton(mock)
    b.__scripts.OnClick(b)
    NS.addon:ShowFrame()
    assertFalse((popup(mock).title:GetText() or ""):find(word, 1, true) ~= nil, "and a real show loses it")
end)

-- ---------------------------------------------------------------------------
-- Combat
-- ---------------------------------------------------------------------------

-- LibKa0s v1.46.1 (options-ui-§2, combat lock): the library refuses the settings checkbox's click
-- itself, with its own gray COMBAT_LOCKED_NOTICE, before the row's set runs -- so from the settings
-- surface the host's own "cannot start test mode" line never prints. The host's refusal in
-- startTestMode stays: it is what refuses `/wg test` (the slash write is not a settings-page
-- control), pinned by the "/wg test in combat" test above.
test("testmode: a start in combat from the checkbox is refused by the library's lock, box unticked",
function()
    local NS, env, mock = openGeneral()
    local notice = env.LibStub("LibKa0s-Options-1.0").STRINGS.COMBAT_LOCKED_NOTICE
    mock.combat = true
    local mark = #mock.prints
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    assertFalse(isOn(NS), "refused")
    assertTrue(popup(mock) == nil or not popup(mock):IsShown(), "nothing was shown")
    assertEqual(#mock.blocked, 0, "no protected call was attempted")
    assertTrue(printedSince(mock, mark, notice), "the library's combat-lock notice says why")
    assertFalse(printedSince(mock, mark, "cannot start test mode during combat"),
        "the host's own line never runs: the library refused before the set")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false, "the box stays unticked")
end)

test("testmode: combat starting ends it, says so once, and unticks the box", function()
    local NS, _, mock = openGeneral()
    checkbox(mock, "Test mode"):Fire("OnValueChanged", true)
    assertTrue(onScreen(mock))
    local mark = #mock.prints
    mock.combat = true
    mock.__fireEvent("PLAYER_REGEN_DISABLED")
    assertFalse(isOn(NS), "combat ended it")
    assertFalse(onScreen(mock), "no placeholder covers the screen in a fight")
    assertEqual(#mock.blocked, 0, "and it came down without a refused protected call")
    local n = 0
    for i = mark + 1, #mock.prints do
        if mock.prints[i]:find("Test mode off \226\128\148 combat started", 1, true) then n = n + 1 end
    end
    assertEqual(n, 1, "one line")
    assertEqual(checkbox(mock, "Test mode"):GetValue(), false, "the box follows")

    mock.combat = false
    mock.__fireEvent("PLAYER_REGEN_ENABLED")
    assertFalse(onScreen(mock), "and it does not come back when combat ends")
end)

test("testmode: combat with test mode off prints nothing about it", function()
    local _, _, mock = T.enableAddon()
    local mark = #mock.prints
    mock.combat = true
    mock.__fireEvent("PLAYER_REGEN_DISABLED")
    assertFalse(printedSince(mock, mark, "Test mode"))
end)

-- ---------------------------------------------------------------------------
-- Reset and the one-shot test
-- ---------------------------------------------------------------------------

test("testmode: Reset all settings ends it", function()
    -- The sweep's end of the player's test mode, not the picker the reset re-offers afterwards,
    -- whose preview starts it again (tests/test_skin_picker.lua, RV130-SF-1).
    local NS, _, mock = T.enableAddon()
    T.quietPicker(NS)
    on(NS)
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertFalse(isOn(NS), "the sessionOnly sweep turned it off")
    assertFalse(onScreen(mock), "and the popup went with it")
end)

-- The composed row's own `default = false` (OptionsComposeMaster minor 2, LibKa0s v1.130.0) reaches
-- the bound set on every reset's session sweep, so the set must take a VALUE: the sweep's write of
-- that default while test mode is already off ends nothing and says nothing (G-11 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/). Driven through the runtime's ApplyDefault,
-- the one call the sweep makes per row, so the profile reset's own side effects stay out of it.
-- red under: the set toggling instead of taking its argument, or printing "Test mode off" unasked.
test("testmode: the reset sweep's default write while it is off leaves it off, silently", function()
    local NS, _, mock = T.enableAddon()
    local row = NS.addon.Settings.Helpers.FindSchema("state.testMode")
    assertEqual(row.default, false, "the composed row carries the default the sweep writes")
    assertFalse(isOn(NS), "off to begin with")
    local mark = #mock.prints
    NS.SchemaRuntime.ApplyDefault(row)
    assertFalse(isOn(NS), "still off")
    assertFalse(onScreen(mock), "no popup")
    assertFalse(printedSince(mock, mark, "Test mode"), "no test-mode line for a mode that was not on")
end)

test("testmode: /wg test notify is the one-shot notify + popup flow, and ends test mode", function()
    local NS, _, mock = T.enableAddon()
    on(NS)
    local mark = #mock.prints
    wgTest(NS, "notify")
    assertFalse(isOn(NS), "the real flow takes the popup back")
    assertNil(NS.addon.pendingInfo, "the sample is previewed, never made the pending capture")
    assertTrue(printedSince(mock, mark, "You have joined a group!"), "the chat summary printed")
    assertTrue(printedSince(mock, mark, NS.addon:SampleInfo().title), "about the sample group")
    assertTrue(onScreen(mock), "and the popup is up, showing the sample")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title)
end)

-- The one-shot preview leaves the player's real capture alone (WG-R-03): it is shown through the
-- popup's preview record, not written to pendingInfo, and it is gone once the popup is closed, so
-- `/wg show`, the details link and the launcher's Show window open the real group again.
-- red under: RunTest writing pendingInfo
test("testmode: /wg test notify previews without replacing the real capture", function()
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    local mark = #mock.prints
    wgTest(NS, "notify")
    assertEqual(NS.addon.pendingInfo.title, "Real Group", "the real capture is still pending")
    assertTrue(printedSince(mock, mark, NS.addon:SampleInfo().title), "the notice names the sample")
    assertFalse(printedSince(mock, mark, "Real Group"), "and not the real group")
    assertTrue(onScreen(mock), "the popup is up")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "showing the sample")
    local btn = closeButton(mock)
    btn.__scripts.OnClick(btn)
    assertFalse(onScreen(mock), "closed")
    for _, c in ipairs(NS.addon.COMMANDS) do
        if c[1] == "show" then c[3]("") end
    end
    assertTrue(onScreen(mock), "/wg show opens the popup again")
    assertEqual(groupText(mock), "Real Group", "on the real capture, not the sample")
end)

test("testmode: the preview is one-shot under ESC and the launcher's Show window too", function()
    -- red under: RunTest writing pendingInfo
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    NS.addon:RunTest()
    pressEscape(mock)
    assertFalse(onScreen(mock), "ESC closed the preview")
    assertTrue(NS.addon:ToggleFrame(), "the launcher's Show window opens the popup")
    assertEqual(groupText(mock), "Real Group", "on the real capture")
end)

test("testmode: a preview asked for in combat lands as the preview at combat end", function()
    -- red under: replaying the deferred show without the preview (it would open the real capture)
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    mock.combat = true
    NS.addon:RunTest()
    assertFalse(onScreen(mock), "nothing opens in combat")
    mock.combat = false
    mock.__fireEvent("PLAYER_REGEN_ENABLED")
    assertTrue(onScreen(mock), "the deferred preview opens at combat end")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "showing the sample")
    assertEqual(NS.addon.pendingInfo.title, "Real Group", "and the real capture is untouched")
end)

test("testmode: a preview the gate hides in a fight is dropped, not brought back at combat end", function()
    -- The gate-hide half of declineShow's rule: a one-shot preview is dropped, never withheld, or
    -- the re-show arm puts the popup back up on the next combat edge -- on the real capture, since
    -- the real Hide that settles the debt ends the preview first.
    -- red under: applyVisibility setting gateWithheld for a one-shot preview
    local NS, _, mock = T.enableAddon()
    NS.addon.db.profile.visibility = "outOfCombat"
    NS.addon.pendingInfo = pending({ title = "Real Group" })
    NS.addon:RunTest()
    assertTrue(onScreen(mock), "the preview is up")
    mock.combat = true
    mock.__fireEvent("PLAYER_REGEN_DISABLED")
    assertFalse(onScreen(mock), "the gate took it down for the fight")
    mock.combat = false
    mock.__fireEvent("PLAYER_REGEN_ENABLED")
    assertFalse(onScreen(mock), "and nothing comes back unasked after it")
    assertFalse(NS.FrameSnapshot().gateWithheld, "the preview was never withheld")
    assertEqual(NS.addon.pendingInfo.title, "Real Group", "the real capture is still pending")
end)

test("testmode: a preview the gate hides with no real capture leaves nothing withheld", function()
    -- red under: applyVisibility setting gateWithheld for a one-shot preview
    local NS, _, mock = T.enableAddon()
    NS.addon.db.profile.visibility = "outOfCombat"
    NS.addon:RunTest()
    mock.combat = true
    mock.__fireEvent("PLAYER_REGEN_DISABLED")
    mock.combat = false
    mock.__fireEvent("PLAYER_REGEN_ENABLED")
    assertFalse(onScreen(mock), "nothing comes back")
    assertFalse(NS.FrameSnapshot().gateWithheld, "and the gate holds no debt after the fight")
end)

test("testmode: /wg show ends it and shows the real capture", function()
    local NS, _, mock = T.enableAddon()
    on(NS)
    NS.addon.pendingInfo = pending()
    for _, c in ipairs(NS.addon.COMMANDS) do
        if c[1] == "show" then c[3]("") end
    end
    assertFalse(isOn(NS), "asking for the real popup turns test mode off")
    assertTrue(onScreen(mock))
    assertEqual(groupText(mock), "Stonevault Speedrun")
end)

test("testmode: the join popup does NOT end it; the capture waits for the chat link", function()
    -- options-ui-§15: the mode is left on until it is turned off. A join is not the player turning it
    -- off, so the summary prints and the popup keeps the sample; the link is the explicit show.
    -- red under: _TryFireJoinNotify calling ShowFrame while test mode is on.
    local NS, _, mock = T.enableAddon()
    on(NS)
    local mark = #mock.prints
    NS.addon.pendingInfo = pending()
    mock.inGroup = true
    NS.addon:_TryFireJoinNotify("test")
    mock.__fireTimers()
    assertTrue(printedSince(mock, mark, "You have joined a group!"), "the chat summary still prints")
    assertTrue(isOn(NS), "test mode is still on")
    assertTrue(onScreen(mock))
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "still showing the sample")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun", "the real capture is pending")

    NS.addon:OnSetItemRef()
    assertFalse(isOn(NS), "the details link is an explicit show, and ends it")
    assertEqual(groupText(mock), "Stonevault Speedrun")
end)

-- ---------------------------------------------------------------------------
-- The held state word `sparse` (TS-2 of docs/test-sim/2026-12-09/): the sample with every row a
-- live capture can leave empty, so a player sees those rows before meeting them.
-- ---------------------------------------------------------------------------

local function rowValues(mock)
    local fs = contentFrame(mock).__fontStrings
    return { instance = fs[4]:GetText(), type = fs[6]:GetText(), leader = fs[8]:GetText(),
             role = fs[10]:GetText(),
             playstyle = fs[12]:GetText(), note = fs[14] }
end

local function teleportButton(mock)
    for _, fr in ipairs(mock.frames) do
        if fr.__template == "SecureActionButtonTemplate" then return fr end
    end
end

test("testmode: /wg test sparse holds the sparse sample", function()
    -- red under: the word falling through to the usage lines (before TS-2).
    local NS, _, mock = openGeneral()
    NS.addon.pendingInfo = pending()
    wgTest(NS, "sparse")
    assertTrue(isOn(NS), "the word turns test mode on")
    assertTrue(onScreen(mock))
    assertEqual(checkbox(mock, "Test mode"):GetValue(), true, "the box follows")
    local v = rowValues(mock)
    assertEqual(groupText(mock), NS.addon:SampleInfo("sparse").title)
    assertEqual(v.instance, NS.L["Unknown"], "an empty instance path reads Unknown")
    assertEqual(v.type, NS.L["Dungeon"], "an empty short name reads the derived label")
    assertEqual(v.role, "—", "no role reads the dim dash")
    assertEqual(v.playstyle, "—", "no playstyle reads the dim dash")
    assertFalse(teleportButton(mock):IsShown(), "no teleport: the button is hidden")
    assertFalse(v.note:IsShown(), "and no note beside it")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun", "the real capture is untouched")
    assertTrue(popup(mock).testStrip:IsShown(), "the strip marks it like any test mode")

    wgTest(NS, "")
    assertFalse(isOn(NS), "bare /wg test ends it")
    wgTest(NS, "")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "and the next start holds the default")
    assertEqual(rowValues(mock).instance, NS.addon:SampleInfo().fullName)
end)

test("testmode: /wg test sparse while test mode is on swaps the held sample", function()
    -- red under: the word ignored once the mode is on (H.Set of an unchanged value redraws nothing).
    local NS, _, mock = T.enableAddon()
    wgTest(NS, "on")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title)
    wgTest(NS, "sparse")
    assertTrue(isOn(NS), "still on")
    assertEqual(groupText(mock), NS.addon:SampleInfo("sparse").title, "now holding the sparse sample")
    assertFalse(teleportButton(mock):IsShown(), "and its empty Teleport row")
end)

test("testmode: /wg test sparse in combat is refused, and the next start holds the default", function()
    -- red under: a refused start leaving the word held for the next bare /wg test.
    local NS, _, mock = T.enableAddon()
    mock.combat = true
    local mark = #mock.prints
    wgTest(NS, "sparse")
    assertFalse(isOn(NS), "refused")
    assertTrue(printedSince(mock, mark, "cannot start test mode during combat"))
    assertEqual(#mock.blocked, 0)
    mock.combat = false
    mock.__fireEvent("PLAYER_REGEN_ENABLED")
    wgTest(NS, "")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "the default sample")
end)

test("testmode: /wg test notify sparse prints the sparse summary", function()
    -- red under: the notify form ignoring its word (the default sample prints Role and Teleport).
    local NS, _, mock = T.enableAddon()
    local mark = #mock.prints
    wgTest(NS, "notify sparse")
    assertTrue(printedSince(mock, mark, NS.addon:SampleInfo("sparse").title), "the sparse sample")
    assertTrue(printedSince(mock, mark, "Unknown"), "Instance: Unknown")
    assertFalse(printedSince(mock, mark, "Role:"), "no Role row: an unknown role is an absent row")
    assertFalse(printedSince(mock, mark, "Playstyle:"), "no Playstyle row")
    assertFalse(printedSince(mock, mark, "Teleport:"), "no Teleport row")
    assertFalse(isOn(NS), "the one-shot preview, not test mode")
    assertNil(NS.addon.pendingInfo, "never the pending capture")
    assertEqual(groupText(mock), NS.addon:SampleInfo("sparse").title, "the popup previews it too")
end)

test("testmode: the sparse sample is deterministic and leaves the teleport keys unresolvable", function()
    local NS = T.newAddon()
    local a, b = NS.addon:SampleInfo("sparse"), NS.addon:SampleInfo("sparse")
    assertTrue(a ~= b, "a fresh table each time")
    assertEqual(a.title, b.title)
    assertNil(a.mapID, "no map, so nothing resolves a teleport")
    assertNil(NS.addon:GetTeleportSpell(a.activityID, a.mapID), "the synthetic activityID resolves nothing")
end)

test("testmode: the sparse sample shows an unknown leader, on the popup and in chat (TS3-1)", function()
    -- red under: the sparse sample naming the shared-set leader, which a listing without one never does.
    local NS, _, mock = T.enableAddon()
    wgTest(NS, "sparse")
    assertEqual(rowValues(mock).leader, NS.L["Unknown"], "the popup's Leader row")
    local mark = #mock.prints
    wgTest(NS, "notify sparse")
    assertFalse(printedSince(mock, mark, NS.addon:SampleInfo().leaderName), "no leader name in chat")
end)

-- The held state word `long` (TS-3 of docs/test-sim/2026-12-09/, unblocked by LibKa0s#135 TS-SF-1):
-- the longest title and instance path, so the popup's truncation at width 320 can be checked.
test("testmode: /wg test long holds the long sample, the longest title and instance path", function()
    -- red under: no such word (the usage lines print instead).
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    wgTest(NS, "long")
    assertTrue(isOn(NS), "the word turns test mode on")
    assertTrue(onScreen(mock))
    local long, default = NS.addon:SampleInfo("long"), NS.addon:SampleInfo()
    assertEqual(groupText(mock), long.title)
    assertEqual(rowValues(mock).instance, long.fullName)
    assertTrue(#long.title > #default.title and #long.fullName > #default.fullName, "longer than the default")
    assertEqual(long.mapID, default.mapID, "the teleport row still resolves")
    assertTrue(printedSince(mock, mark, "long sample"), "the word is acknowledged")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun", "the real capture is untouched")
    wgTest(NS, "")
    assertFalse(isOn(NS), "bare /wg test ends it")
end)

test("testmode: /wg test notify long prints the long summary", function()
    local NS, _, mock = T.enableAddon()
    local mark = #mock.prints
    wgTest(NS, "notify long")
    assertTrue(printedSince(mock, mark, NS.addon:SampleInfo("long").title), "the long sample")
    assertEqual(groupText(mock), NS.addon:SampleInfo("long").title, "the popup previews it too")
end)

test("testmode: the long sample shows the server's own playstyle text (TS3-3)", function()
    -- red under: an empty playstyleString in the long sample, which falls back to the enum's label.
    local NS, _, mock = T.enableAddon()
    wgTest(NS, "long")
    local long = NS.addon:SampleInfo("long")
    assertTrue(long.playstyleString ~= "", "the sample carries the server's text")
    assertTrue(long.playstyleString ~= NS.addon.Labels.PLAYSTYLE[long.generalPlaystyle],
        "and it is not the enum's label, so the row says which one it read")
    assertEqual(rowValues(mock).playstyle, long.playstyleString)
end)

-- The held state word `raid` (TS3-2 of docs/test-sim/2026-12-30/): the one Type label that is worked
-- out from the raid flag, and a real map the teleport list has no spell for.
test("testmode: /wg test raid holds the raid sample, its Type worked out and no teleport", function()
    -- red under: no such word (the usage lines print instead).
    local NS, _, mock = T.enableAddon()
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    wgTest(NS, "raid")
    assertTrue(isOn(NS), "the word turns test mode on")
    assertTrue(printedSince(mock, mark, "raid sample"), "the word is acknowledged")
    local raid = NS.addon:SampleInfo("raid")
    assertEqual(groupText(mock), raid.title)
    local v = rowValues(mock)
    assertEqual(v.instance, raid.fullName)
    assertEqual(v.type, NS.L["Raid (Current)"], "derived: the sample has no short name")
    assertEqual(v.role, NS.addon.Labels.GetRoleLabel({ role = "HEALER" }), "the healer role")
    assertTrue(raid.mapID ~= nil, "a real map, unlike the sparse sample")
    assertFalse(teleportButton(mock):IsShown(), "that has no teleport: the button is hidden")
    assertEqual(NS.addon.pendingInfo.title, "Stonevault Speedrun", "the real capture is untouched")
    wgTest(NS, "")
    wgTest(NS, "")
    assertEqual(groupText(mock), NS.addon:SampleInfo().title, "and the next start holds the default")
end)

test("testmode: /wg test notify raid prints the raid summary", function()
    -- red under: the notify form ignoring its word (the default sample prints Mythic+ and Teleport).
    local NS, _, mock = T.enableAddon()
    local mark = #mock.prints
    wgTest(NS, "notify raid")
    assertTrue(printedSince(mock, mark, NS.addon:SampleInfo("raid").title), "the raid sample")
    assertTrue(printedSince(mock, mark, NS.L["Raid (Current)"]), "its derived Type")
    assertFalse(printedSince(mock, mark, "Teleport:"), "no Teleport row")
    assertFalse(isOn(NS), "the one-shot preview, not test mode")
end)

-- The samples' synthetic activityID (preview-mode's invented-id rule, v2.129.0; TS2-2 of
-- docs/test-sim/2026-12-16/): 990001 names no activity on any client, so nothing may hand it to
-- the client. Every client read a sample can reach is spied: the activity lookup, every C_Spell and
-- spellbook reader, every NS.Compat member, and the teleport tooltip's SetSpellByID.
local SYNTHETIC_ACTIVITY = 990001
local SAMPLE_PORT = 1254400   -- Path of the Windrunners, the default and long samples' teleport

local function spyClientReads(NS, env, mock)
    local calls = {}
    local function wrap(tbl, key, label)
        local fn = tbl and rawget(tbl, key)
        if type(fn) ~= "function" then return end
        rawset(tbl, key, function(...)
            local args = { ... }
            -- A method call's first argument is its table; record the one after it.
            local first = (args[1] == tbl) and args[2] or args[1]
            calls[#calls + 1] = { label = label, arg = first }
            return fn(...)
        end)
    end
    for _, root in ipairs({ env, mock }) do
        wrap(root.C_LFGList, "GetActivityInfoTable", "C_LFGList.GetActivityInfoTable")
        for k in pairs(root.C_Spell or {}) do wrap(root.C_Spell, k, "C_Spell." .. k) end
        wrap(root.C_SpellBook, "IsSpellKnown", "C_SpellBook.IsSpellKnown")
        wrap(root, "IsSpellKnown", "IsSpellKnown")
        wrap(root.GameTooltip, "SetSpellByID", "GameTooltip:SetSpellByID")
    end
    for k, v in pairs(NS.Compat) do
        if type(v) == "function" then wrap(NS.Compat, k, "Compat." .. k) end
    end
    return calls
end

-- Hovers the teleport button when it shows with a tooltip script.
local function hoverTeleport(mock)
    local btn = teleportButton(mock)
    if btn and btn:IsShown() and btn:GetScript("OnEnter") then btn.__fire("OnEnter") end
end

-- Asserts no spied read got the synthetic activityID and every spell read got the sample's port;
-- answers whether any spell read was seen.
local function checkSampleReads(calls, variant)
    local readPort = false
    for _, c in ipairs(calls) do
        assertFalse(c.arg == SYNTHETIC_ACTIVITY,
            c.label .. " was handed the synthetic activityID (" .. variant .. ")")
        if c.label:find("Spell", 1, true) and type(c.arg) == "number" then
            assertEqual(c.arg, SAMPLE_PORT, c.label .. " read a spell id other than the sample's port")
            readPort = true
        end
    end
    return readPort
end

-- One sample variant ("" is the default): test mode, then notify, each with the button hovered.
local function checkSampleVariant(variant)
    local NS, env, mock = T.enableAddon()
    mock.spellNames[SAMPLE_PORT] = "Path of the Windrunners"
    mock.knownSpells[SAMPLE_PORT] = true
    local calls = spyClientReads(NS, env, mock)
    wgTest(NS, variant == "" and "on" or variant)
    assertTrue(isOn(NS), "test mode holds the " .. (variant == "" and "default" or variant) .. " sample")
    hoverTeleport(mock)
    wgTest(NS, "off")
    wgTest(NS, variant == "" and "notify" or ("notify " .. variant))
    hoverTeleport(mock)
    local readPort = checkSampleReads(calls, variant)
    if variant ~= "sparse" and variant ~= "raid" then
        assertTrue(readPort, "the spies saw the sample's teleport read (" .. variant .. ")")
    end
end

test("testmode: no sample hands its synthetic activityID to the client", function()
    -- red under: a sample read routed through Compat.GetActivityInfoTable(info.activityID)
    -- (falsified once by that mutation in core/TestPreview.lua's SampleInfo, then reverted).
    for _, variant in ipairs({ "", "sparse", "long", "raid" }) do checkSampleVariant(variant) end
end)

test("testmode: the sample capture is a fresh table each time", function()
    -- Test mode and /wg test both draw on it; neither may hand the other a table it then mutates.
    local NS = T.newAddon()
    local a, b = NS.addon:SampleInfo(), NS.addon:SampleInfo()
    assertTrue(a ~= b)
    assertEqual(a.mapID, 2805)
    assertEqual(a.title, b.title)
end)

-- The sample leader is one of the collection's shared sample characters (preview-mode, *Sample
-- characters*; LibKa0s#87), read from LibKa0s-Sim-1.0's retail set, never a real-looking
-- Name-Realm pair such as the old `Testadin-Silvermoon` (Silvermoon is a real realm).
local SIM_FILES = {
    "libs/LibKa0s/Sim.lua", "libs/LibKa0s/SimTimeline.lua",
    "libs/LibKa0s/SimPanel.lua", "libs/LibKa0s/SimPanelRender.lua",
}

local function sharedTank(env)
    for _, row in ipairs(env.LibStub("LibKa0s-Sim-1.0").Sample("retail")) do
        if row.role == "TANK" then return row.fullName end
    end
end

test("testmode: the sample leader is the shared set's tank, on a fictional realm (LibKa0s#87)", function()
    local NS, env = T.newAddon()
    local leader = NS.addon:SampleInfo().leaderName
    assertEqual(leader, sharedTank(env), 'read from Sim.Sample("retail")')
    assertEqual(leader, "Mockshield-Mockrealm")
    assertFalse(leader:find("Silvermoon", 1, true) ~= nil, "no real realm")
end)

-- No name list of this addon's own, a library-absent fallback included (preview-mode, *Sample
-- characters*, *Every name comes from the library*, v2.120.0; LibKa0s#104): without the Sim major
-- the leader reads "Unknown", what a live capture with no leader shows, never a copied name.
test("testmode: without the Sim major the sample leader is Unknown, never a copied name (LibKa0s#104)", function()
    -- red under: a hand-kept copy of the library's tank standing in when the Sim major is absent.
    local without, bare = T.newAddon{ skip = SIM_FILES }
    assertNil(bare.LibStub("LibKa0s-Sim-1.0", true), "the Sim major is absent")
    assertEqual(without.addon:SampleInfo().leaderName, without.L["Unknown"])
end)

-- Every sample person name the library can answer: the five protagonists and the whole crowd, on
-- both clients, with the two fictional realms. Read from the library, so this list is never kept.
local function libraryNames(env)
    local Sim = env.LibStub("LibKa0s-Sim-1.0")
    local names = { Mockrealm = true, Samplerealm = true }
    for _, client in ipairs({ "retail", "forever" }) do
        local rows = {}
        for _, r in ipairs(Sim.Sample(client)) do rows[#rows + 1] = r end
        for _, r in ipairs(Sim.SampleCrowd(client, Sim.CROWD_MAX)) do rows[#rows + 1] = r end
        for _, r in ipairs(rows) do
            for _, k in ipairs({ "name", "fullName", "pet", "petName", "surname" }) do
                local v = r[k]
                if type(v) == "string" then
                    for word in v:gmatch("[%a]+") do
                        if word:find("^Sample") or word:find("^Mock") then names[word] = true end
                    end
                end
            end
        end
    end
    return names
end

-- Every source file the client loads or a tool runs, outside tests/ and libs/ (the vendored
-- payloads). Docs are prose describing what the player sees, so they may name a person.
local function shippedSources()
    assertTrue(io.popen ~= nil, "io.popen is needed to list the sources")
    local cmd = "find . \\( -path ./tests -o -path ./libs -o -path ./.git -o -path ./docs \\) -prune"
        .. " -o -type f \\( -name '*.lua' -o -name '*.xml' -o -name '*.toc' \\) -print"
    local h = io.popen(cmd)
    local out = {}
    for line in h:lines() do out[#out + 1] = line end
    h:close()
    return out
end

test("testmode: no sample person name literal lives outside tests/ (LibKa0s#104)", function()
    -- red under: a Sample*/Mock* name the library answers typed into addon code (a fallback
    -- copy, a hand-kept pool), which drifts the day the library's set moves.
    local _, env = T.newAddon()
    local names = libraryNames(env)
    assertTrue(names.Mockshield, "the scan knows the shared tank")
    local files = shippedSources()
    assertTrue(#files >= 10, "the sources were listed, got " .. #files)
    local hits = {}
    for _, path in ipairs(files) do
        local body = readFile(path) or ""
        local n = 0
        for l in (body .. "\n"):gmatch("([^\n]*)\n") do
            n = n + 1
            for word in l:gmatch("[%a]+") do
                if names[word] then hits[#hits + 1] = ("%s:%d %s"):format(path, n, word) end
            end
        end
    end
    assertEqual(table.concat(hits, "; "), "", "sample names typed outside tests/")
end)
