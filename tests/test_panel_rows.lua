-- tests/test_panel_rows.lua — what the General page's tabs draw (settings/Panel.lua): the tab strip,
-- the rows and their widgets, the headings and buttons, the wording of labels and tooltips, and the
-- kept tab bodies. Split out of tests/test_panel.lua, which keeps registration, the deferred build,
-- the write-back path, the refreshers and the landing page.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local PF = dofile("tests/panel_fixture.lua")
local panels, open, lastWidget, openGeneral, widget, tabButton, selectTab =
    PF.panels, PF.open, PF.lastWidget, PF.openGeneral, PF.widget, PF.tabButton, PF.selectTab

-- ---------------------------------------------------------------------------
-- Schema → widget rendering
-- ---------------------------------------------------------------------------

test("panel: every schema row renders a widget, on its own tab", function()
    -- The page is TABBED (options-ui-§13), so only the ACTIVE tab's rows are on screen. Walking
    -- the strip is what keeps this case honest: asserting over the whole schema after one render
    -- would have to accept a row that never draws, and asserting only the first tab would let the
    -- other two rot. Each row is looked for after its own group is selected. A `skipRender` row
    -- (the skin rows) is drawn by the library's own Skin tab, never by the flow engine, and
    -- tests/test_skinsetup.lua holds that tab instead.
    local NS, _, mock = openGeneral()
    local seen = {}
    for _, def in ipairs(NS.addon.Settings.Schema) do
        -- A skipRender row is drawn by O.AppearanceTab (settings/Panel.lua), not as a row widget.
        if not def.skipRender and not seen[def.group] then
            seen[def.group] = true
            selectTab(mock, def.group)
        end
        if not def.skipRender then
            local wanted = def.type == "bool" and "CheckBox"
                        or def.type == "string" and "Dropdown"
                        or "Slider"
            assertTrue(widget(mock, wanted, def.label) ~= nil,
                "no widget rendered for " .. def.path .. " on tab " .. def.group)
        end
    end
end)

test("panel: the strip draws one tab per schema group, in declaration order", function()
    -- red under: a group losing its rows, a new group, or a row filed out of its run (which
    -- RenderTabbedSchema would draw as a second tab with the same name).
    local NS, _, mock = openGeneral()
    local want = {}
    local seen = {}
    for _, def in ipairs(NS.addon.Settings.Schema) do
        if not seen[def.group] then
            seen[def.group] = true
            want[#want + 1] = def.group
        end
    end
    assertEqual(table.concat(want, " | "), "Master controls | Notifications | Window | Appearance",
        "the designed strip, in the order the array declares it")
    -- The Appearance group's tab is the library's host tab keyed by it, which the library labels
    -- "Skin" (OptionsAppearance minor 3, skinning-§3).
    local LABEL = { Appearance = "Skin" }
    for _, name in ipairs(want) do
        assertTrue(tabButton(mock, LABEL[name] or name) ~= nil, "the strip is missing " .. name)
    end
end)

test("panel: bool rows render checkboxes, number rows sliders, enum rows dropdowns", function()
    local _, _, mock = openGeneral()
    assertEqual(widget(mock, "CheckBox", "Enable WhatGroup").type, "CheckBox")
    assertEqual(widget(mock, "Dropdown", "General visibility").type, "Dropdown")
    assertEqual(widget(mock, "Slider", "Master scale").type, "Slider")
    selectTab(mock, "Notifications")
    assertEqual(widget(mock, "Slider", "Notification delay (seconds)").type, "Slider")
end)

test("panel: widgets open showing the current profile value", function()
    local NS, _, mock = T.enableAddon()
    NS.addon.Settings.Helpers.Set("enabled", false)
    NS.addon.Settings.Helpers.Set("notify.delay", 2.5)
    local _, general = panels(mock)
    open(mock, general)
    assertEqual(widget(mock, "CheckBox", "Enable WhatGroup"):GetValue(), false)
    selectTab(mock, "Notifications")
    assertEqual(widget(mock, "Slider", "Notification delay (seconds)"):GetValue(), 2.5)
end)

test("panel: the slider inherits its bounds and step from the schema row", function()
    local _, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local s = widget(mock, "Slider", "Notification delay (seconds)")
    assertEqual(s.sliderMin, 0)
    assertEqual(s.sliderMax, 10)
    assertEqual(s.sliderStep, 0.5)
end)

test("panel: a tabbed page draws its group names as TABS, never as headings", function()
    -- It used to assert the opposite — one Heading per section — and that was right while the page
    -- scrolled. RenderTabbedSchema passes `noHeadings` for exactly this reason: the strip already
    -- names the group, and a heading under it repeats the tab the reader just clicked.
    local _, _, mock = openGeneral()
    assertTrue(tabButton(mock, "Master controls") ~= nil, "the group name is on the strip")
    assertNil(widget(mock, "Heading", "Master controls"),
        "and not repeated as a heading below it")
    selectTab(mock, "Notifications")
    assertNil(widget(mock, "Heading", "Notifications"))
end)

test("panel: a mixed tab draws its SUBGROUPS as headings (options-ui-§7)", function()
    -- The one heading a tabbed page still draws. The group heading is suppressed because the strip
    -- already says it; a subgroup names a KIND of control inside that tab and is not suppressed —
    -- a slider that says WHEN standing among eight checkboxes that say WHAT is two subjects under
    -- one label.
    -- red under: dropping `subgroup` from a row, or the flow engine suppressing it with the group.
    local _, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    assertTrue(widget(mock, "Heading", "Chat summary") ~= nil, "the include-toggles' heading")
    assertTrue(widget(mock, "Heading", "Popup window") ~= nil, "and the popup's three rows'")
    -- The delay governs both subsections, so it leads the tab unheaded (options-ui-§7 U-05b(c),
    -- standard v2.129.0, G-08): no one-row Timing subsection.
    for _, gone in ipairs({ "Timing", "Text", "Behavior", "Layout" }) do
        assertNil(widget(mock, "Heading", gone), "the retired " .. gone .. " heading")
    end
end)

test("panel: no subgroup heading repeats its own tab's name", function()
    -- options-ui-§7 forbids it outright: a heading that repeats the tab the reader just clicked is
    -- the same label twice, which is the exact thing suppressing the group heading removed.
    -- red under: `subgroup = "Notifications"` on a Notifications row.
    local NS = T.enableAddon()
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.subgroup then
            assertTrue(row.subgroup ~= row.group,
                row.path .. " repeats its tab name as a subgroup")
        end
    end
end)

test("panel: paired rows get half width, solo rows go full width", function()
    local _, _, mock = openGeneral()
    -- Everything in the two-column grid is rendered at 0.5 relative width; the
    -- `solo` flag controls line breaks, not the column width.
    assertEqual(widget(mock, "CheckBox", "Enable WhatGroup").relWidth, 0.5)
    selectTab(mock, "Notifications")
    assertEqual(widget(mock, "CheckBox", "Leader").relWidth, 0.5)
end)

test("panel: the Notifications group renders its Test notification button", function()
    -- It followed the tab its group ended up on. "General" is options-ui-§15's Master controls tab
    -- now, whose afterGroup is the composer's reset pair; the button's own tooltip already said it
    -- previews the chat-output toggles, so Chat is where it belongs.
    local _, _, mock = openGeneral()
    assertNil(widget(mock, "Button", "Test notification"),
        "and NOT on the Master controls tab, which the page opens on")
    selectTab(mock, "Notifications")
    assertTrue(widget(mock, "Button", "Test notification") ~= nil,
        "afterGroup emits the button below the Notifications grid")
end)

test("panel: the Master controls tab closes with the reset button PAIR", function()
    -- options-ui-§15's closing pair, drawn by the composer's own afterGroup — Reset position on
    -- the left because this addon is not frameless, Reset all settings on the right.
    -- red under: renaming the group (which detaches the hook and raises nothing), or passing the
    -- tail to any other group.
    local _, _, mock = openGeneral()
    assertTrue(widget(mock, "Button", "Reset position") ~= nil)
    assertTrue(widget(mock, "Button", "Reset all settings") ~= nil)
    -- COUNTED, not searched: a released AceGUI widget stays in the mock's ledger, so a second
    -- draw is a second entry rather than a different answer to `widget`.
    local function drawn(label)
        local n = 0
        for _, w in ipairs(mock.aceWidgets) do
            if w.type == "Button" and w.text == label then n = n + 1 end
        end
        return n
    end
    local before = drawn("Reset position")
    selectTab(mock, "Notifications")
    assertEqual(drawn("Reset position"), before, "and neither follows the reader across")
end)

test("panel: Reset all settings raises the confirmation, it does not reset on the click", function()
    -- The same body the header Defaults button parks and `/wg resetall` reaches (options-ui-§12):
    -- one act, one wording, one confirmation.
    local NS, _, mock = openGeneral()
    NS.addon.Settings.Helpers.Set("notify.delay", 6)
    widget(mock, "Button", "Reset all settings"):Fire("OnClick")
    assertEqual(NS.addon.db.profile.notify.delay, 6, "nothing was reset on the click")
    assertEqual(mock.popups[#mock.popups], "WHATGROUP_RESET_ALL")
end)

test("panel: Reset position drops the stored point and re-anchors", function()
    -- red under: clearing the anchor without dropping db.global.windows.popup, which the next
    -- login would restore over the reset.
    local NS, _, mock = openGeneral()
    NS.addon.db.global.windows.popup = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 12, y = -34 }
    widget(mock, "Button", "Reset position"):Fire("OnClick")
    assertNil(NS.addon.db.global.windows.popup, "the persisted point is gone")
end)

test("panel: the Test notification button runs the same path as /wg test notify", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local mark = #mock.prints
    widget(mock, "Button", "Test notification"):Fire("OnClick")
    assertNil(NS.addon.pendingInfo, "the sample is previewed, never made the pending capture")
    assertTrue(#mock.prints > mark, "the chat summary printed")
    assertTrue(mock.frames["WhatGroupFrame"]:IsShown(), "and the popup opened")
end)

test("panel: a throwing button onClick is caught, not propagated", function()
    local NS, _, mock = openGeneral()
    local btn = NS.addon.Settings.Helpers.InlineButton(
        { panel = {}, body = {}, scroll = mock.aceWidgets[1] },
        { text = "Boom", onClick = function() error("kaboom") end })
    local ok = pcall(function() btn:Fire("OnClick") end)
    assertTrue(ok, "the pcall wrapper keeps a broken handler from reaching the UI")
    assertTrue(mock.prints[#mock.prints]:find("onClick failed", 1, true) ~= nil)
end)

-- ---------------------------------------------------------------------------
-- Item 020, the settings layout (WG-LY): placement, labels and tooltips
-- ---------------------------------------------------------------------------

--- The tooltip a widget raises, body lines only (the title is the label), as one string.
local function tooltipOf(mock, w)
    local tip = mock.GameTooltip
    tip.__lines = {}
    w:Fire("OnEnter")
    return table.concat(tip.__lines or {}, "\n")
end

local function endsWith(s, tail)
    return type(s) == "string" and s:sub(-#tail) == tail
end

test("panel: the Notifications tab declares the join flow in print order (WHA-L01..L04)", function()
    -- red under: Role back at the end of the list, Details link mid-list, a second Popup tab, or
    -- the popup's rows split over two subsections again.
    local NS = T.enableAddon()
    local got = {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.group == "Notifications" then
            got[#got + 1] = (row.subgroup or "(unheaded)") .. ": " .. row.path
        end
    end
    assertEqual(table.concat(got, "\n"), table.concat({
        "(unheaded): notify.delay",
        "Chat summary: notify.enabled",
        "Chat summary: notify.showGroup",
        "Chat summary: notify.showInstance",
        "Chat summary: notify.showType",
        "Chat summary: notify.showLeader",
        "Chat summary: notify.showRole",
        "Chat summary: notify.showPlaystyle",
        "Chat summary: notify.showTeleport",
        "Chat summary: notify.showClickLink",
        "Popup window: frame.autoShow",
        "Popup window: frame.width",
        "Popup window: frame.height",
    }, "\n"))
    local H = NS.addon.Settings.Helpers
    assertTrue(H.FindSchema("frame.autoShow").solo, "Open on join stays on a line of its own")
end)

-- A GOVERNING ROW LEADS UNHEADED (options-ui-§7 U-05b(c), standard v2.129.0; G-08 of Ka0sAddonsCommonTasks
-- docs/2026-12-09-ADDON_POLISH/). The delay applies to the chat summary and the popup alike, so it
-- is a shared input: it sits above the first subsection with no heading of its own, its tooltip
-- names both subsections, and it is the tab's only unheaded setting row. OptionsFlow minor 4
-- reports a no-subgroup row only AFTER a subsection, never a leading one.
-- red under: `subgroup = "Timing"` back on the row, or a second row losing its subgroup.
test("panel: the delay leads Notifications unheaded, the one governing row (U-05b)", function()
    local NS = T.enableAddon()
    local rows = {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.group == "Notifications" and not row.skipRender then rows[#rows + 1] = row end
    end
    assertEqual(rows[1].path, "notify.delay", "the delay is the tab's first row")
    assertNil(rows[1].subgroup, "with no heading of its own")
    assertTrue(rows[1].tooltip:find("both the chat summary and the popup", 1, true) ~= nil,
        "its tooltip names the two subsections it governs")
    for i = 2, #rows do
        assertTrue(rows[i].subgroup ~= nil, rows[i].path .. " sits under a subsection heading")
    end
end)

test("panel: the join-flow rows are sentence case and say what they wait on (WHA-L05..L07)", function()
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    assertEqual(H.FindSchema("notify.delay").label, "Notification delay (seconds)")
    assertEqual(H.FindSchema("notify.enabled").label, "Print to chat")
    assertEqual(H.FindSchema("frame.autoShow").label, "Open on join")
end)

test("panel: the delay and size sliders name their units (options-ui-§21, WG-OC3)", function()
    -- red under: a slider label without its unit, so the reader learns it only from the value.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    assertEqual(H.FindSchema("notify.delay").label, "Notification delay (seconds)")
    assertEqual(H.FindSchema("frame.width").label, "Width (px)")
    assertEqual(H.FindSchema("frame.height").label, "Height (px)")
end)

test("panel: one noun per output -- chat summary, group info popup (WHA-L06, L09, L13, L15)", function()
    -- red under: a row tooltip still saying "chat notification" or "group-info popup", Role's
    -- tooltip carrying the chat-only rule alone, or the delay not saying it holds back both.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    for _, row in ipairs(NS.addon.Settings.Schema) do
        local tip = row.tooltip or ""
        assertNil(tip:find("chat notification", 1, true), row.path .. " says chat notification")
        assertNil(tip:find("group-info", 1, true), row.path .. " hyphenates group info")
    end
    local delay = H.FindSchema("notify.delay").tooltip
    assertEqual(delay, "How long to wait after you join before printing the chat summary and showing the"
        .. " popup. Applies to both the chat summary and the popup, and lets the zone-in settle."
        .. " Default: 0 seconds.")
    assertTrue(endsWith(H.FindSchema("notify.enabled").tooltip,
        "The popup always shows every line; these choose the chat summary only. Default: on."))
    assertNil(H.FindSchema("notify.showRole").tooltip:find("popup always shows it", 1, true))
    for _, path in ipairs({ "notify.showGroup", "notify.showInstance", "notify.showType",
        "notify.showLeader",
        "notify.showRole", "notify.showPlaystyle", "notify.showTeleport", "notify.showClickLink" }) do
        assertTrue(H.FindSchema(path).tooltip:find("in the chat summary", 1, true) ~= nil,
            path .. " does not say chat summary")
    end
    -- red under: "the chat summary still prints", which is untrue while Print to chat is off.
    assertEqual(H.FindSchema("frame.autoShow").tooltip, "Open the group info popup automatically when"
        .. " joining. With this off, you can still open it with /wg show, or with the link in the chat"
        .. " summary when that is printed. Default: on.")
    for _, path in ipairs({ "frame.width", "frame.height" }) do
        assertTrue(H.FindSchema(path).tooltip:find(
            "Tick Test mode on General > Master controls to see the popup while you size it.", 1, true)
            ~= nil, path)
    end
end)

-- D-3 of docs/settings/2026-12-30/ (options-ui-§32): the library adds this sentence only to the rows it
-- composes, so a host row says it itself. The value is worked out from the row's own default, so a
-- default that moves without its tooltip fails here.
-- red under: a tooltip with no default sentence, one naming another value, or text between it and the
-- closing tails other than the tails themselves.
test("panel: every Notifications tooltip states its row's own default (options-ui-§32)", function()
    local NS = T.enableAddon()
    local TAILS = { "", " Needs Print to chat.",
        " Multiplied by Master scale on General > Master controls." }
    local n = 0
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.group == "Notifications" then
            n = n + 1
            local value = row.default
            if type(value) == "boolean" then
                value = value and "on" or "off"
            else
                value = ("%d %s"):format(value, row.path == "notify.delay" and "seconds" or "px")
            end
            local closes = false
            for _, tail in ipairs(TAILS) do
                closes = closes or endsWith(row.tooltip, " Default: " .. value .. "." .. tail)
            end
            assertTrue(closes, row.path .. " tooltip: " .. row.tooltip)
        end
    end
    assertEqual(n, 13, "every row on the tab was read")
end)

test("panel: the ten dependent tooltips end on their parent, exactly (options-ui-§21, SR 2026-12-09)", function()
    -- red under: a line toggle's tooltip not ending "Needs Print to chat.", a size slider's not ending
    -- on Master scale's location, or either tail reworded. Whole tooltips, so a tail cannot pass by
    -- appearing mid-sentence.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local want = {
        ["notify.showGroup"] = "Include the Group line, the listing's title, in the chat summary."
            .. " Default: on. Needs Print to chat.",
        ["notify.showInstance"] = "Include the Instance line in the chat summary. Default: on. Needs Print to chat.",
        ["notify.showType"] = "Include the Type line (Mythic+, Raid, Dungeon, ...) in the chat summary."
            .. " Default: on. Needs Print to chat.",
        ["notify.showLeader"] = "Include the Leader line in the chat summary. Default: on. Needs Print to chat.",
        ["notify.showRole"] = "Include the Role line (the role you signed up as: the one the leader"
            .. " assigned, else the one your application carried, else the roles you offered) in the"
            .. " chat summary. Default: on. Needs Print to chat.",
        ["notify.showPlaystyle"] = "Include the Playstyle line (Learning / Fun (Relaxed) / Fun (Serious)"
            .. " / Expert) in the chat summary. Default: on. Needs Print to chat.",
        ["notify.showTeleport"] = "Include a Teleport line in the chat summary, with the dungeon's"
            .. " teleport spell link (and a \"not learned\" tag if you don't have it). Skipped silently"
            .. " when the dungeon has no known teleport. Default: on. Needs Print to chat.",
        ["notify.showClickLink"] = "Include the clickable \"Click here to view details\" link in the"
            .. " chat summary; it re-opens the popup. Disable if you only want the summary lines."
            .. " Default: on. Needs Print to chat.",
        ["frame.width"] = "Width of the group info popup, in pixels. Tick Test mode on General >"
            .. " Master controls to see the popup while you size it. Default: 420 px. Multiplied by Master scale on"
            .. " General > Master controls.",
        ["frame.height"] = "Height of the group info popup, in pixels. Tick Test mode on General >"
            .. " Master controls to see the popup while you size it. Default: 280 px. Multiplied by Master scale on"
            .. " General > Master controls.",
    }
    for _, path in ipairs({ "notify.showGroup", "notify.showInstance", "notify.showType",
        "notify.showLeader",
        "notify.showRole", "notify.showPlaystyle", "notify.showTeleport", "notify.showClickLink",
        "frame.width", "frame.height" }) do
        assertEqual(H.FindSchema(path).tooltip, want[path], path)
    end
    -- The master and the popup's own switch are not dependents: no tail on either.
    assertNil(H.FindSchema("notify.enabled").tooltip:find("Needs Print to chat.", 1, true))
    assertNil(H.FindSchema("frame.autoShow").tooltip:find("Multiplied by", 1, true))
end)

test("panel: the eight line toggles gray out while Print to chat is off (options-ui-§22, SR 2026-12-09)", function()
    -- red under: a line toggle without the predicate, a bare `disabledIf = "notify.enabled"` (which
    -- dims them while the master is ON), a predicate reading a captured value, or Print to chat or a
    -- Popup window row dimmed along with them.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local lines = { "notify.showGroup", "notify.showInstance", "notify.showType",
        "notify.showLeader", "notify.showRole",
        "notify.showPlaystyle", "notify.showTeleport", "notify.showClickLink" }
    local pred = H.FindSchema(lines[1]).disabledIf
    assertEqual(type(pred), "function", "a predicate, not a path")
    for _, path in ipairs(lines) do
        local row = H.FindSchema(path)
        assertTrue(row.disabledIf == pred, path .. " shares the Print to chat predicate")
        assertTrue(row.tooltip:sub(-#"Needs Print to chat.") == "Needs Print to chat.", path)
    end
    H.Set("notify.enabled", true)
    for _, path in ipairs(lines) do
        local row = H.FindSchema(path)
        assertFalse(row.disabledIf(row), path .. " is live while Print to chat is on")
    end
    H.Set("notify.enabled", false)
    for _, path in ipairs(lines) do
        local row = H.FindSchema(path)
        assertTrue(row.disabledIf(row), path .. " is dimmed while Print to chat is off")
    end
    H.Set("notify.enabled", true)
    assertFalse(pred(H.FindSchema(lines[1])), "read at call time, so it follows the setting back")
    for _, path in ipairs({ "notify.enabled", "frame.autoShow", "frame.width", "frame.height" }) do
        assertNil(H.FindSchema(path).disabledIf, path .. " carries no disabledIf")
    end
end)

test("panel: the composed rows name the popup through `notes`, never a host rewrite (WHA-L11, L17)",
function()
    -- red under: a host-side `row.tooltip =` stamp, which replaces the canonical words (XC-04),
    -- or a note dropped.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local want = {
        visibility       = "Here, that is the group info popup.",
        scale            = "Scales the group info popup; not changed in combat, applied on the next open.",
        alpha            = "Opacity of the group info popup.",
        locked           = "Stops the group info popup being dragged by its title bar.",
        ["state.testMode"] = "Untick Lock frame first if you want to move it.",
    }
    for path, tail in pairs(want) do
        local tip = H.FindSchema(path).tooltip
        assertTrue(endsWith(tip, tail), path .. " tooltip: " .. tostring(tip))
    end
    assertEqual(H.FindSchema("state.testMode").tooltip:sub(1, 22), "Show placeholder conte",
        "the canonical Test mode words still lead")
    local f = assert(io.open("settings/Panel.lua", "rb"))
    local src = f:read("*a")
    f:close()
    assertNil(src:find("row%.tooltip%s*="), "no host stamp of a composed row's tooltip")
end)

test("panel: Master controls draws no Sim mode row, because WhatGroup has no simulation (R6-RV2)",
function()
    -- LibKa0s OptionsCompose minor 19 (R6-SIM-L) draws a Sim mode box only for a host that passes
    -- isSimMode and toggleSim. WhatGroup passes neither, so the tab stays what minor 18 drew.
    -- red under: a stray sim hook on the MasterControls spec, or a composer that draws the row
    -- without both hooks.
    local NS, _, mock = openGeneral()
    local H = NS.addon.Settings.Helpers
    assertNil(H.FindSchema("state.sim"), "no state.sim row")
    assertNil(widget(mock, "CheckBox", "Sim mode"), "no Sim mode checkbox on Master controls")
    assertTrue(widget(mock, "CheckBox", "Test mode") ~= nil, "Test mode is still drawn")
end)

test("panel: the Test notification button names its run and its preview (WHA-L08)", function()
    local _, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local btn = widget(mock, "Button", "Test notification")
    assertEqual(btn.width, 160, "still the fixed 160 px action")
    assertEqual(tooltipOf(mock, btn), "Run the join notification once with sample group info: "
        .. "the chat summary, then the popup. Same as /wg test notify. For a popup that stays up "
        .. "while you adjust it, use Test mode on General > Master controls.")
end)

test("panel: the header Defaults tooltip is the library's Reset all settings wording (WHA-L12)",
function()
    local NS, _, mock = openGeneral()
    local H = NS.addon.Settings.Helpers
    local want = H.ResetAllTooltip(H.KEYBINDS_UNCHANGED)
    assertTrue(want:find(H.KEYBINDS_UNCHANGED, 1, true) ~= nil, "the keys tail is appended")
    assertEqual(tooltipOf(mock, widget(mock, "Button", "Defaults")), want)
end)

-- ---------------------------------------------------------------------------
-- Kept tab bodies (LibKa0s#160, OptionsTabbed minor 5, OWNER_DECISIONS R17)
-- ---------------------------------------------------------------------------
--
-- General opts in with `keep = true`, so a tab the player leaves is kept and the click back re-shows
-- the same widgets with their refreshers run, rather than building the tab again. A write made while
-- another tab shows still reaches the kept row, through that row's own refresher.
test("panel: a General tab left and clicked back is re-shown, its widgets kept (LibKa0s#160)", function()
    local _, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local slider = lastWidget(mock, "Slider", "Notification delay (seconds)")
    assertTrue(slider ~= nil, "the Notifications tab drew its delay slider")
    selectTab(mock, "Master controls")
    local before = #mock.aceWidgets
    selectTab(mock, "Notifications")
    assertEqual(#mock.aceWidgets, before, "the click back made no widget: the body was re-shown")
    assertTrue(lastWidget(mock, "Slider", "Notification delay (seconds)") == slider,
        "the delay slider on screen is the one the first visit drew")
end)

test("panel: a kept General tab re-reads a value written while another tab showed (LibKa0s#160)",
    function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local slider = lastWidget(mock, "Slider", "Notification delay (seconds)")
    selectTab(mock, "Master controls")
    NS.addon.Settings.Helpers.Set("notify.delay", 3.5)
    selectTab(mock, "Notifications")
    assertTrue(lastWidget(mock, "Slider", "Notification delay (seconds)") == slider,
        "the body was re-shown, not built")
    assertEqual(slider:GetValue(), 3.5, "the kept slider shows the value written meanwhile")
end)
