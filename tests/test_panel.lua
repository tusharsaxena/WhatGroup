-- tests/test_panel.lua — the Blizzard canvas settings panel (settings/Panel.lua):
-- registration, the deferred lazy build, schema→widget rendering, the widget
-- write-back path, refresher re-sync, and the landing page.
--
-- The panel builds nothing synchronously: OnShow only schedules a
-- C_Timer.After(0, …) hop (so no AceGUI frame is ever created inside one of
-- Blizzard's secure-execute chains). Suites therefore drive it in two beats —
-- fire OnShow, then `mock.fireCTimers()` — which is exactly the client's
-- sequence, and means the deferral itself is under test rather than bypassed.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local function panels(mock)
    return mock.frames["WhatGroupParentPanel"], mock.frames["WhatGroupGeneralPanel"]
end

-- Open a panel the way the client does: Show it (which fires OnShow), then the
-- next frame. `Show` rather than a bare `__fire("OnShow")`, because the library
-- refuses to refresh a page whose panel does not report itself shown — so a
-- panel driven by firing the handler alone would render once and then never
-- re-sync (options-ui-§11).
local function open(mock, panel)
    panel:Show()
    mock.fireCTimers()
end

-- The LAST widget matching a predicate. A re-render releases its widgets and
-- builds new ones, so a search from the front keeps finding the stale copy.
local function lastWidget(mock, widgetType, labelText)
    local found
    for _, w in ipairs(mock.aceWidgets) do
        if w.type == widgetType and (w.labelText == labelText or w.text == labelText) then
            found = w
        end
    end
    return found
end

-- Build the General page and return (NS, env, mock).
local function openGeneral()
    local NS, env, mock = T.enableAddon()
    local _, general = panels(mock)
    open(mock, general)
    return NS, env, mock
end

local function widget(mock, widgetType, labelText)
    return mock.findWidget(function(w)
        return w.type == widgetType and (w.labelText == labelText or w.text == labelText)
    end)
end

-- The tab strip's buttons are NOT AceGUI widgets: `LibKa0s-Options-1.0` builds them with
-- CreateFrame inside the page's chrome band (options-ui-§13), so they live in `mock.frames`
-- rather than in `mock.aceWidgets`. Last match wins, for the reason `lastWidget` gives — a tab
-- click rebuilds the whole strip and the stale buttons stay in the mock's ledger.
local function tabButton(mock, label)
    local found
    for _, f in ipairs(mock.frames) do
        if f.__kind == "Button" and f.__text == label then found = f end
    end
    return found
end

-- Click a tab and let it re-render. The re-render is SYNCHRONOUS: the deferral this addon wraps
-- around SetRenderer covers the library's OnShow path, and a tab click is not that path — it is a
-- ClearScroll plus a fresh RenderTabbedSchema inside an already-open panel.
local function selectTab(mock, label)
    local b = tabButton(mock, label)
    assertTrue(b ~= nil, "no tab labeled " .. label)
    b.__fire("OnClick")
    return b
end

-- ---------------------------------------------------------------------------
-- Registration
-- ---------------------------------------------------------------------------

test("panel: OnEnable registers the parent category and the General subcategory", function()
    local _, _, mock = T.enableAddon()
    assertEqual(#mock.categories, 2)
    assertEqual(mock.categories[1].label, "Ka0s WhatGroup")
    assertEqual(mock.categories[2].label, "General")
end)

test("panel: the parent category is added to the AddOns list", function()
    local _, _, mock = T.enableAddon()
    assertEqual(mock.registeredCategory, mock.categories[1])
end)

test("panel: Register is idempotent — a second call registers nothing more", function()
    local NS, _, mock = T.enableAddon()
    NS.addon.Settings.Register()
    NS.addon.Settings.Register()
    assertEqual(#mock.categories, 2)
end)

-- End combat the way the client does for LibKa0s Options' registration park (minor 24): the
-- library's private park frame hears PLAYER_REGEN_ENABLED. Answers the park frame, so a case can
-- assert the event was let go after the replay.
local function endCombat(env, mock)
    mock.combat = false
    local lib = env.LibStub("LibKa0s-Options-1.0")
    local f = lib.__parkFrame
    assertTrue(f ~= nil and f.__events.PLAYER_REGEN_ENABLED,
        "the library parked the registration and listens for the end of combat")
    f.__fire("OnEvent", "PLAYER_REGEN_ENABLED")
    return f
end

-- options-ui-§9: the category still registers at login with no user action; in combat the library
-- parks it and lands it at combat end. WhatGroup's `Settings.Register` carries no combat guard of
-- its own: an `InCombatLockdown()` early-return there would leave the idempotence flag unset and
-- WhatGroup missing from the Settings → AddOns list after any `/reload` taken in combat, which is
-- exactly what WG-A-12 filed. Restoring such a guard turns this case red.
-- red under: LibKa0s Options registering immediately under InCombatLockdown (pre-LK-25)
test("panel: a registration taken in combat is parked and lands at PLAYER_REGEN_ENABLED, with no second host call", function()
    local NS, env, mock = T.bootAddon()
    mock.combat = true
    NS.addon.Settings.Register()
    assertTrue(NS.addon._settingsRegistered, "the idempotence flag is set; the library owns the replay")
    assertEqual(#mock.categories, 0, "nothing registers under InCombatLockdown()")
    local f = endCombat(env, mock)
    assertEqual(#mock.categories, 2, "the parked registration lands at combat end")
    assertFalse(f.__events.PLAYER_REGEN_ENABLED and true or false,
        "the park lets go of PLAYER_REGEN_ENABLED once drained")
    NS.addon.Settings.Register()
    assertEqual(#mock.categories, 2, "a second Register registers nothing more")
end)

-- red under: LibKa0s Options registering immediately under InCombatLockdown (pre-LK-25)
test("panel: a login taken in combat is parked and lands at combat end, with no second registration", function()
    local NS, env, mock = T.bootAddon()
    mock.combat = true
    NS.addon:OnEnable()
    assertEqual(#mock.categories, 0, "the login registration is parked in combat")
    endCombat(env, mock)
    assertEqual(#mock.categories, 2, "and lands at combat end with no user action")
    NS.addon.Settings.Register()
    assertEqual(#mock.categories, 2, "the landed registration stands; the second call is a no-op")
end)

test("panel: registration validates the schema", function()
    local NS = T.enableAddon()
    assertEqual(NS.addon.Settings.Helpers.ValidateSchema(), 0,
        "the shipped schema must register cleanly")
end)

test("panel: both panels start hidden", function()
    local _, _, mock = T.enableAddon()
    local main, general = panels(mock)
    assertFalse(main:IsShown())
    assertFalse(general:IsShown())
end)

-- ---------------------------------------------------------------------------
-- The deferred build (taint contract)
-- ---------------------------------------------------------------------------

test("panel: registration creates no AceGUI widgets", function()
    local _, _, mock = T.enableAddon()
    assertEqual(#mock.aceWidgets, 0,
        "nothing is built at PLAYER_LOGIN — not even the Defaults button")
end)

test("panel: OnShow itself builds nothing; the deferred hop does", function()
    local _, _, mock = T.enableAddon()
    local _, general = panels(mock)
    general.__fire("OnShow")
    assertEqual(#mock.aceWidgets, 0, "the synchronous OnShow body stays a no-op")
    assertTrue(#mock.timers > 0, "a next-frame hop is queued instead")
    mock.fireCTimers()
    assertTrue(#mock.aceWidgets > 0, "the widgets appear on the next frame")
end)

test("panel: the build is one-shot across repeated shows", function()
    local _, _, mock = T.enableAddon()
    local _, general = panels(mock)
    open(mock, general)
    local built = #mock.aceWidgets
    open(mock, general)
    open(mock, general)
    assertEqual(#mock.aceWidgets, built, "re-opening does not rebuild the page")
end)

test("panel: two OnShows before the hop runs still build only once", function()
    local _, _, mock = T.enableAddon()
    local _, general = panels(mock)
    general.__fire("OnShow")
    general.__fire("OnShow")
    mock.fireCTimers()
    local cbs = 0
    for _, w in ipairs(mock.aceWidgets) do
        if w.type == "CheckBox" and w.labelText == "Enable WhatGroup" then cbs = cbs + 1 end
    end
    assertEqual(cbs, 1, "the `scheduled` guard prevents a double build")
end)

test("panel: the Defaults button is built lazily, on the General page only", function()
    local _, _, mock = T.enableAddon()
    local main, general = panels(mock)
    open(mock, main)
    assertNil(widget(mock, "Button", "Defaults"),
        "the landing page opts out of a Defaults button")
    open(mock, general)
    assertTrue(widget(mock, "Button", "Defaults") ~= nil)
end)

test("panel: clicking Defaults raises the confirmation popup rather than resetting", function()
    local NS, env, mock = openGeneral()
    NS.addon.Settings.Helpers.Set("notify.delay", 6)
    widget(mock, "Button", "Defaults"):Fire("OnClick")
    assertEqual(mock.popups[#mock.popups], "WHATGROUP_RESET_ALL")
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 6,
        "nothing is reset until the player confirms")
    assertTrue(env.StaticPopupDialogs["WHATGROUP_RESET_ALL"] ~= nil,
        "the dialog is registered lazily at click time")
end)

test("panel: confirming the popup restores defaults", function()
    local NS, env, mock = openGeneral()
    NS.addon.Settings.Helpers.Set("notify.delay", 6)
    widget(mock, "Button", "Defaults"):Fire("OnClick")
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 0)
end)

test("panel: the reset dialog is not registered before it is needed (taint)", function()
    local _, env = T.enableAddon()
    assertNil(env.StaticPopupDialogs["WHATGROUP_RESET_ALL"],
        "writing to StaticPopupDialogs at load taints GameMenu callbacks")
end)

-- A HOST CONFIRMATION IS REFUSED IN COMBAT TOO (options-ui-§2, LibKa0s v1.130.0, anti-pattern #132).
-- The popup sits at DIALOG above the page's combat cover, so it can be opened before a pull and
-- accepted during one, where the library's write seam never sees it. Both halves ask the options
-- instance's O.RefuseInCombat: the press before StaticPopup_Show, and OnAccept before it writes.
local function countPrinted(mock, mark, needle)
    local n = 0
    for i = mark + 1, #mock.prints do
        if mock.prints[i]:find(needle, 1, true) then n = n + 1 end
    end
    return n
end

-- red under: Settings.ConfirmResetAll showing the popup without asking RefuseInCombat first.
test("panel: in combat the reset press opens no popup and the library says why, once", function()
    local NS, env, mock = openGeneral()
    local notice = env.LibStub("LibKa0s-Options-1.0").STRINGS.COMBAT_LOCKED_NOTICE
    local shown = #mock.popups
    mock.combat = true
    local mark = #mock.prints
    NS.addon.Settings.ConfirmResetAll()
    NS.addon.Settings.ConfirmResetAll()
    assertEqual(#mock.popups, shown, "no popup opened in combat")
    assertEqual(countPrinted(mock, mark, notice), 1, "the library's gray notice, once per combat")
    mock.combat = false
end)

-- red under: OnAccept resetting without asking RefuseInCombat first.
test("panel: a popup opened before combat and accepted in it resets nothing", function()
    local NS, env, mock = openGeneral()
    NS.addon.Settings.Helpers.Set("notify.delay", 6)
    NS.addon.Settings.ConfirmResetAll()
    assertEqual(mock.popups[#mock.popups], "WHATGROUP_RESET_ALL", "opened out of combat")
    mock.combat = true
    local mark = #mock.prints
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 6, "the profile is untouched")
    assertEqual(countPrinted(mock, mark, "all settings reset to defaults"), 0,
        "no acknowledgment for a reset that did not happen")
    mock.combat = false
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertEqual(NS.addon.Settings.Helpers.Get("notify.delay"), 0, "out of combat it resets as before")
end)

test("panel: both reset presses go through the one combat-gated opener", function()
    local src = assert(io.open((T.root or ".") .. "/settings/Panel.lua", "r")):read("*a")
    local _, opener = src:gsub("Settings%.ConfirmResetAll%(%)", "")
    local _, bare = src:gsub("StaticPopup_Show%(", "")
    assertEqual(opener, 2, "onResetAll and the page's defaultsOnClick both call the opener")
    assertEqual(bare, 0, "no press shows the popup around the gate")
end)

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
    assertEqual(widget(mock, "Slider", "Delay after joining (seconds)").type, "Slider")
end)

test("panel: widgets open showing the current profile value", function()
    local NS, _, mock = T.enableAddon()
    NS.addon.Settings.Helpers.Set("enabled", false)
    NS.addon.Settings.Helpers.Set("notify.delay", 2.5)
    local _, general = panels(mock)
    open(mock, general)
    assertEqual(widget(mock, "CheckBox", "Enable WhatGroup"):GetValue(), false)
    selectTab(mock, "Notifications")
    assertEqual(widget(mock, "Slider", "Delay after joining (seconds)"):GetValue(), 2.5)
end)

test("panel: the slider inherits its bounds and step from the schema row", function()
    local _, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local s = widget(mock, "Slider", "Delay after joining (seconds)")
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
    -- a slider that says WHEN standing among seven checkboxes that say WHAT is two subjects under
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
-- The session-only Debug console checkbox (WG-12 — never persisted)
-- ---------------------------------------------------------------------------

test("panel: the Debug console renders as an ordinary Master controls checkbox", function()
    -- It was a bespoke SessionCheckbox drawn through `pairWith` beside "Enable". options-ui-§15
    -- makes it one of the canonical eight, so it is a schema row drawn by the ordinary checkbox
    -- maker now — and still session-only, which the settings suite pins at the storage seam.
    -- red under: re-adding a pairWith entry for it, which would draw it twice.
    local NS, _, mock = openGeneral()
    local n = 0
    for _, w in ipairs(mock.aceWidgets) do
        if w.type == "CheckBox" and w.labelText == "Debug console" then n = n + 1 end
    end
    assertEqual(n, 1, "drawn exactly once")
    assertTrue(NS.addon.Settings.Helpers.FindSchema("state.debugConsole") ~= nil,
        "and it is a schema row, on the canonical path")
end)

test("panel: ticking Debug console shows the window without touching db.profile", function()
    local NS, _, mock = openGeneral()
    widget(mock, "CheckBox", "Debug console"):Fire("OnValueChanged", true)
    assertTrue(NS.DebugLog:IsShown(), "the console window opened")
    assertNil(NS.addon.db.profile.debug, "nothing was persisted")
    assertFalse(NS.State.debug, "and logging itself stays off")
end)

test("panel: unticking Debug console hides the window", function()
    local NS, _, mock = openGeneral()
    local cb = widget(mock, "CheckBox", "Debug console")
    cb:Fire("OnValueChanged", true)
    cb:Fire("OnValueChanged", false)
    assertFalse(NS.DebugLog:IsShown())
end)

test("panel: opening the console while General is OPEN moves the checkbox", function()
    -- The console's descriptor carries onVisibilityChanged, so a window opened by `/wg debug` (or
    -- closed with Esc or its ×) repaints a panel that is already on screen — in place, through the
    -- widget's own refresher, with no rebuild.
    local NS, _, mock = openGeneral()
    local cb = lastWidget(mock, "CheckBox", "Debug console")
    assertEqual(cb:GetValue(), false)
    NS.DebugLog:Show()
    assertEqual(cb:GetValue(), true, "the checkbox followed the window")
    NS.DebugLog:Hide()
    assertEqual(cb:GetValue(), false, "and followed it back")
end)

test("panel: re-opening General re-syncs the Debug console checkbox", function()
    local NS, _, mock = openGeneral()
    assertEqual(lastWidget(mock, "CheckBox", "Debug console"):GetValue(), false)
    -- The console can be opened by `/wg debug` while the panel is CLOSED, in which case the
    -- library flags the page dirty rather than refreshing it, and the re-render happens on the
    -- next show. Either way the checkbox must read the window's live state once the page is up.
    local _, general = panels(mock)
    general:Hide()
    NS.DebugLog:Show()
    open(mock, general)
    assertEqual(lastWidget(mock, "CheckBox", "Debug console"):GetValue(), true)
end)

-- ---------------------------------------------------------------------------
-- Widget write-back + refreshers
-- ---------------------------------------------------------------------------

test("panel: ticking a checkbox writes through to db.profile", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    widget(mock, "CheckBox", "Leader"):Fire("OnValueChanged", false)
    assertEqual(NS.addon.db.profile.notify.showLeader, false)
end)

test("panel: a checkbox coerces its value to a real boolean", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    widget(mock, "CheckBox", "Type"):Fire("OnValueChanged", nil)
    assertEqual(NS.addon.db.profile.notify.showType, false)
end)

test("panel: releasing the slider writes through to db.profile", function()
    -- The library's slider commits on RELEASE (OnMouseUp), not on every drag frame. A live commit
    -- is opt-in per row (`commitOn = "change"`) or per descriptor (`sliderCommit`), and this addon
    -- passes neither: the one number row is a notify delay, which nothing previews while dragging.
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local s = widget(mock, "Slider", "Delay after joining (seconds)")
    s:Fire("OnValueChanged", 7.5)
    assertEqual(NS.addon.db.profile.notify.delay, 0, "a drag alone does not commit")
    s:Fire("OnMouseUp", 7.5)
    assertEqual(NS.addon.db.profile.notify.delay, 7.5)
end)

test("panel: the slider snaps its committed value to the schema step", function()
    -- Snapped relative to `min`, not to zero, so a step that does not divide min evenly cannot
    -- commit a value the slider could never reach by dragging.
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    widget(mock, "Slider", "Delay after joining (seconds)"):Fire("OnMouseUp", 3.3)
    assertEqual(NS.addon.db.profile.notify.delay, 3.5, "step 0.5 from min 0")
end)

test("panel: unticking Enable fires the master-switch onChange", function()
    local NS, _, mock = openGeneral()
    NS.addon.pendingInfo = { title = "in flight" }
    widget(mock, "CheckBox", "Enable WhatGroup"):Fire("OnValueChanged", false)
    assertNil(NS.addon.pendingInfo, "the capture is wiped through the schema onChange")
end)

test("panel: rendering registers one refresher per rendered widget", function()
    -- The registry is the library's and lives on the page's ctx, un-keyed — one closure per widget
    -- it made, appended in render order: one per schema row on the tab that is open.
    local NS, _, mock = openGeneral()
    local ctx = NS.addon.Settings.Helpers.__panelFor("general")
    assertTrue(ctx ~= nil, "the page's ctx is reachable through the library's test seam")
    -- The ACTIVE TAB's rows, not the whole schema: a tabbed page renders one group at a time, so
    -- counting every row would be counting widgets that do not exist (options-ui-§13).
    local function rowsOn(group)
        local n = 0
        for _, def in ipairs(NS.addon.Settings.Schema) do
            if def.group == group then n = n + 1 end
        end
        return n
    end
    assertEqual(#ctx.refreshers, rowsOn("Master controls"),
        "one per Master controls row — the Debug console is one of them now, not an extra")
    selectTab(mock, "Notifications")
    assertEqual(#ctx.refreshers, rowsOn("Notifications"),
        "and the Notifications tab re-registers its own")
end)

test("panel: a re-render REPLACES the refresher list rather than growing it", function()
    -- Keeping the old closures would make every later write pcall an ever-growing pile of dead
    -- ones, each still holding a released widget (options-ui-§11).
    local NS, _, mock = openGeneral()
    local ctx = NS.addon.Settings.Helpers.__panelFor("general")
    local first = #ctx.refreshers
    local _, general = panels(mock)
    general:Hide()
    NS.addon.Settings.Helpers.RefreshAllPanels()   -- flags the hidden page dirty
    open(mock, general)                            -- which re-renders it on show
    assertEqual(#ctx.refreshers, first, "the list was reassigned, not appended to")
end)

test("panel: a /wg set re-syncs the open widget", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local cb = widget(mock, "CheckBox", "Instance")
    assertEqual(cb:GetValue(), true)
    NS.addon.Settings.Helpers.Set("notify.showInstance", false)
    assertEqual(cb:GetValue(), false, "RefreshAll pushed the new value into the widget")
end)

test("panel: RestoreAllDefaults re-syncs every open widget once", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    NS.addon.Settings.Helpers.Set("notify.delay", 9)
    assertEqual(widget(mock, "Slider", "Delay after joining (seconds)"):GetValue(), 9,
        "the Notifications tab's slider followed the write")
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(widget(mock, "Slider", "Delay after joining (seconds)"):GetValue(), 0)
    -- And again on another tab, because the reset has to reach the widgets of whichever group is
    -- open, not just the one the page happened to start on.
    selectTab(mock, "Master controls")
    selectTab(mock, "Notifications")
    widget(mock, "CheckBox", "Leader"):Fire("OnValueChanged", false)
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(widget(mock, "CheckBox", "Leader"):GetValue(), true)
end)

test("panel: a throwing refresher does not abort the remaining ones", function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local ctx = NS.addon.Settings.Helpers.__panelFor("general")
    -- Inserted FIRST, so a sweep that aborted on it would never reach the widget asserted below.
    table.insert(ctx.refreshers, 1, function() error("refresher exploded") end)
    NS.addon.Settings.Helpers.Set("notify.delay", 4)
    assertEqual(widget(mock, "Slider", "Delay after joining (seconds)"):GetValue(), 4,
        "later refreshers still ran")
end)

-- ---------------------------------------------------------------------------
-- Scrollbar patch (options-ui-§10 — always-visible gutter)
-- ---------------------------------------------------------------------------

test("panel: the scroll container is patched to always show its scrollbar", function()
    local _, _, mock = openGeneral()
    local scroll = mock.findWidget(function(w) return w.type == "ScrollFrame" end)
    assertTrue(scroll ~= nil, "the page renders inside a ScrollFrame")
    -- `_ka0sAlwaysScrollbar`, not a per-addon marker: AceGUI pools ScrollFrames across every addon
    -- in the session, so two addons carrying differently-named markers would each patch a widget
    -- the other had already patched and stack two overrides on one FixScroll.
    assertTrue(scroll._ka0sAlwaysScrollbar, "the patch is applied")
    assertTrue(scroll.__stockFixScroll ~= nil, "and the stock implementation was preserved")
    assertTrue(scroll.scrollBarShown)
    assertTrue(scroll.scrollbar:IsShown())
end)

test("panel: the patch is one-shot per widget", function()
    local NS, _, mock = openGeneral()
    local scroll = mock.findWidget(function(w) return w.type == "ScrollFrame" end)
    local patched = scroll.FixScroll
    NS.addon.Settings.Helpers.PatchAlwaysShowScrollbar(scroll)
    assertEqual(scroll.FixScroll, patched, "re-patching is a no-op")
end)

test("panel: releasing the widget restores AceGUI's stock behavior", function()
    local _, _, mock = openGeneral()
    local scroll = mock.findWidget(function(w) return w.type == "ScrollFrame" end)
    scroll:OnRelease()
    assertNil(scroll._ka0sAlwaysScrollbar, "the pooled widget goes back clean")
    assertTrue(scroll.released, "the stock OnRelease still ran")
    assertTrue(scroll.scrollbar.__enabled, "the scrollbar is re-enabled for the next acquirer")
end)

-- ---------------------------------------------------------------------------
-- Landing page
-- ---------------------------------------------------------------------------

test("panel: the landing page lists one row per slash command", function()
    local NS, _, mock = T.enableAddon()
    local main = panels(mock)
    open(mock, main)
    for _, entry in ipairs(NS.addon.COMMANDS) do
        local found = mock.findWidget(function(w)
            return w.type == "Label" and w.text and w.text:find("/wg " .. entry[1], 1, true)
        end)
        assertTrue(found ~= nil, "the landing page is missing /wg " .. entry[1])
    end
end)

test("panel: the landing page shows the TOC Notes line", function()
    local _, _, mock = T.enableAddon()
    local main = panels(mock)
    open(mock, main)
    local desc = mock.findWidget(function(w)
        return w.type == "Label" and w.text == mock.metadata.Notes
    end)
    assertTrue(desc ~= nil, "the Notes one-liner is rendered from TOC metadata")
end)

test("panel: the landing page renders the Slash Commands heading and the logo", function()
    local _, _, mock = T.enableAddon()
    local main = panels(mock)
    open(mock, main)
    assertTrue(widget(mock, "Heading", "Slash Commands") ~= nil)
    local logo
    for _, tex in ipairs(mock.textures) do
        if tex:GetTexture() and tostring(tex:GetTexture()):find("whatgroup.logo", 1, true) then
            logo = tex
        end
    end
    assertTrue(logo ~= nil, "the brand logo texture is created")
end)

test("panel: the landing logo path is built from the folder this copy loaded from", function()
    -- The launcher's icon already follows the folder (test_launcher.lua); the landing page's logo
    -- is the same asset tree, so a copy loaded as another folder must draw its own logo too
    -- (library-stack-§8).
    -- red under: the hand-typed WhatGroup literal
    local _, _, mock = T.enableAddon{ addonName = "WhatGroupCopy" }
    local main = panels(mock)
    open(mock, main)
    local want = "Interface\\AddOns\\WhatGroupCopy\\media\\logos\\whatgroupcopy.logo.tga"
    local logo
    for _, tex in ipairs(mock.textures) do
        if tex:GetTexture() == want then logo = tex end
    end
    assertTrue(logo ~= nil, "the landing logo names the folder it loaded from")
end)

-- Characterization (CCN split): the landing page is four independent sub-parts — logo, TOC notes
-- line, "Slash Commands" heading, one Label per command — and what a reader sees is the ORDER they
-- are added to the scroll in and the spacer heights BETWEEN them. Nothing else pinned that, so the
-- whole child list is asserted here, positionally.
test("panel: the landing page adds logo, notes, heading and command rows in that order", function()
    local NS, _, mock = T.enableAddon()
    local AceGUI = NS.addon.Settings.Helpers.AceGUI
    -- The mock's FontString stub no-ops SetJustifyH through its metatable, so the left-justify the
    -- notes line and every command row rely on is only observable by intercepting the label as the
    -- widget is created.
    local baseCreate = AceGUI.Create
    AceGUI.Create = function(s, widgetType)
        local w = baseCreate(s, widgetType)
        w.label.SetJustifyH = function(fs, v) w.justifyH = v; return fs end
        return w
    end
    local main = panels(mock)
    open(mock, main)
    AceGUI.Create = baseCreate

    local scroll
    for _, w in ipairs(mock.aceWidgets) do
        if w.type == "ScrollFrame" then scroll = w end
    end
    local kids = scroll.children

    assertEqual(kids[1].type, "SimpleGroup", "the logo group leads")
    assertEqual(kids[1].height, 300, "at the texture's native size")
    assertTrue(kids[1].fullWidth)
    assertNil(kids[1].layout, "with the deliberate nil layout, so the texture stays pixel-exact")
    assertEqual(kids[2].height, 8, "LANDING_GAP_LOGO")

    assertEqual(kids[3].type, "Label")
    assertEqual(kids[3].text, mock.metadata.Notes, "the TOC Notes one-liner")
    assertEqual(kids[3].justifyH, "LEFT")
    assertTrue(kids[3].fullWidth)
    assertEqual(kids[4].height, 12, "LANDING_GAP_DESC")

    assertEqual(kids[5].type, "Heading")
    assertEqual(kids[5].text, "Slash Commands")
    -- One 6 under the heading, not two: the library's Section emits it (LANDING_GAP_HEAD), and
    -- BuildLandingPage does not stack the private body's MAIN_GAP_BELOW_HEAD on top of it.
    assertEqual(kids[6].height, 6, "the Section's own trailing spacer")

    local rows = NS.SlashCommands:LandingRows()
    assertTrue(#rows > 0, "there is at least one command row to render")
    assertEqual(#kids, 6 + #rows, "and nothing beyond the rows")
    for i, line in ipairs(rows) do
        local row = kids[6 + i]
        assertEqual(row.type, "Label")
        assertEqual(row.text, line, "row " .. i .. " comes from LandingRows()")
        assertEqual(row.justifyH, "LEFT")
        assertTrue(row.fullWidth)
    end
end)

-- The library re-runs a page's renderer on exactly ONE re-entry path: the page was marked dirty by
-- a structural refresh while it was hidden. A plain Hide/Show is turned away by
-- `if ctx._rendered and not ctx._dirty then return end` and never re-enters BuildMainContent at
-- all — so a test driven that way pins nothing, whatever it asserts afterwards. Drive the real
-- path. What it pins is the ClearScroll at the top of BuildMainContent: ClearScroll REUSES the
-- same ScrollFrame and only releases its children, so without it the second render appends a
-- second logo and a second command list to the first one's widgets.
test("panel: a dirty landing page re-renders in place instead of stacking a second copy", function()
    local NS, _, mock = T.enableAddon()
    local main = panels(mock)
    open(mock, main)

    -- The LAST ScrollFrame, for the reason lastWidget() gives: a re-render can make a new one.
    local function landingScroll()
        local found
        for _, w in ipairs(mock.aceWidgets) do
            if w.type == "ScrollFrame" then found = w end
        end
        return found
    end

    local first = #landingScroll().children
    assertTrue(first > 0, "the landing page put widgets in the scroll on its first show")

    main:Hide()
    NS.addon.Settings.Helpers.RefreshAllPanels()   -- flags the hidden page dirty
    open(mock, main)                               -- which re-renders it on show

    assertEqual(#landingScroll().children, first, "one logo and one command list, not two")
end)

-- Owner report: the landing page showed the logo twice, the second under the Slash Commands
-- heading. A private body drew it as a texture on a pooled AceGUI frame and never took it off, so
-- the frame came back from the pool as another SimpleGroup still carrying it; the library's
-- BuildLandingPage hides it on release. The page body must go through the library's builder.
test("panel: the landing page is drawn by the library's BuildLandingPage, logo and commands", function()
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local seen
    local real = H.BuildLandingPage
    H.BuildLandingPage = function(ctx, spec) seen = spec; return real(ctx, spec) end
    H.BuildMainContent({})
    H.BuildLandingPage = real
    -- red under: the private addLogo / addCommandRows body in settings/Panel.lua
    assertTrue(seen ~= nil, "BuildMainContent delegates to the library")
    assertTrue(seen.logo:find("media\\logos\\whatgroup.logo.tga", 1, true) ~= nil, seen.logo)
    -- red under: a host passes its own logoSize (options-ui-§5 omits it; options-ui-§8 forbids
    -- a host copy of the library's LAYOUT.LANDING_LOGO).
    assertNil(seen.logoSize, "the landing logo takes the library's size")
    assertEqual(#seen.sections, 1)
    assertEqual(seen.sections[1].heading, "Slash Commands")
    assertEqual(#seen.sections[1].rows(), #NS.addon.COMMANDS)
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
    assertEqual(H.FindSchema("notify.delay").label, "Delay after joining (seconds)")
    assertEqual(H.FindSchema("notify.enabled").label, "Print to chat")
    assertEqual(H.FindSchema("frame.autoShow").label, "Open on join")
end)

test("panel: the delay and size sliders name their units (options-ui-§21, WG-OC3)", function()
    -- red under: a slider label without its unit, so the reader learns it only from the value.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    assertEqual(H.FindSchema("notify.delay").label, "Delay after joining (seconds)")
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
    assertEqual(delay:sub(1, 52), "Applies to both the chat summary and the popup. Seco")
    assertTrue(endsWith(H.FindSchema("notify.enabled").tooltip,
        "The popup always shows every line; these choose the chat summary only."))
    assertNil(H.FindSchema("notify.showRole").tooltip:find("popup always shows it", 1, true))
    for _, path in ipairs({ "notify.showInstance", "notify.showType", "notify.showLeader",
        "notify.showRole", "notify.showPlaystyle", "notify.showTeleport", "notify.showClickLink" }) do
        assertTrue(H.FindSchema(path).tooltip:find("in the chat summary", 1, true) ~= nil,
            path .. " does not say chat summary")
    end
    assertTrue(H.FindSchema("frame.autoShow").tooltip:find("the chat summary still prints", 1, true)
        ~= nil)
    for _, path in ipairs({ "frame.width", "frame.height" }) do
        assertTrue(H.FindSchema(path).tooltip:find(
            "Tick Test mode on General > Master controls to see the popup while you size it.", 1, true)
            ~= nil, path)
    end
end)

test("panel: the nine dependent tooltips end on their parent, exactly (options-ui-§21, SR 2026-12-09)", function()
    -- red under: a line toggle's tooltip not ending "Needs Print to chat.", a size slider's not ending
    -- on Master scale's location, or either tail reworded. Whole tooltips, so a tail cannot pass by
    -- appearing mid-sentence.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local want = {
        ["notify.showInstance"] = "Include the Instance line in the chat summary. Needs Print to chat.",
        ["notify.showType"] = "Include the Type line (Mythic+, Raid, Dungeon, ...) in the chat summary."
            .. " Needs Print to chat.",
        ["notify.showLeader"] = "Include the Leader line in the chat summary. Needs Print to chat.",
        ["notify.showRole"] = "Include the Role line (the role you signed up as: the one the leader"
            .. " assigned, else the one your application carried, else the roles you offered) in the"
            .. " chat summary. Needs Print to chat.",
        ["notify.showPlaystyle"] = "Include the Playstyle line (Learning / Fun (Relaxed) / Fun (Serious)"
            .. " / Expert) in the chat summary. Needs Print to chat.",
        ["notify.showTeleport"] = "Include a Teleport line in the chat summary, with the dungeon's"
            .. " teleport spell link (and a \"not learned\" tag if you don't have it). Skipped silently"
            .. " when the dungeon has no known teleport. Needs Print to chat.",
        ["notify.showClickLink"] = "Include the clickable \"Click here to view details\" link in the"
            .. " chat summary; it re-opens the popup. Disable if you only want the summary lines."
            .. " Needs Print to chat.",
        ["frame.width"] = "Width of the group info popup, in pixels. Tick Test mode on General >"
            .. " Master controls to see the popup while you size it. Multiplied by Master scale on"
            .. " General > Master controls.",
        ["frame.height"] = "Height of the group info popup, in pixels. Tick Test mode on General >"
            .. " Master controls to see the popup while you size it. Multiplied by Master scale on"
            .. " General > Master controls.",
    }
    for _, path in ipairs({ "notify.showInstance", "notify.showType", "notify.showLeader",
        "notify.showRole", "notify.showPlaystyle", "notify.showTeleport", "notify.showClickLink",
        "frame.width", "frame.height" }) do
        assertEqual(H.FindSchema(path).tooltip, want[path], path)
    end
    -- The master and the popup's own switch are not dependents: no tail on either.
    assertNil(H.FindSchema("notify.enabled").tooltip:find("Needs Print to chat.", 1, true))
    assertNil(H.FindSchema("frame.autoShow").tooltip:find("Multiplied by", 1, true))
end)

test("panel: the seven line toggles gray out while Print to chat is off (options-ui-§22, SR 2026-12-09)", function()
    -- red under: a line toggle without the predicate, a bare `disabledIf = "notify.enabled"` (which
    -- dims them while the master is ON), a predicate reading a captured value, or Print to chat or a
    -- Popup window row dimmed along with them.
    local NS = T.enableAddon()
    local H = NS.addon.Settings.Helpers
    local lines = { "notify.showInstance", "notify.showType", "notify.showLeader", "notify.showRole",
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
    local slider = lastWidget(mock, "Slider", "Delay after joining (seconds)")
    assertTrue(slider ~= nil, "the Notifications tab drew its delay slider")
    selectTab(mock, "Master controls")
    local before = #mock.aceWidgets
    selectTab(mock, "Notifications")
    assertEqual(#mock.aceWidgets, before, "the click back made no widget: the body was re-shown")
    assertTrue(lastWidget(mock, "Slider", "Delay after joining (seconds)") == slider,
        "the delay slider on screen is the one the first visit drew")
end)

test("panel: a kept General tab re-reads a value written while another tab showed (LibKa0s#160)",
    function()
    local NS, _, mock = openGeneral()
    selectTab(mock, "Notifications")
    local slider = lastWidget(mock, "Slider", "Delay after joining (seconds)")
    selectTab(mock, "Master controls")
    NS.addon.Settings.Helpers.Set("notify.delay", 3.5)
    selectTab(mock, "Notifications")
    assertTrue(lastWidget(mock, "Slider", "Delay after joining (seconds)") == slider,
        "the body was re-shown, not built")
    assertEqual(slider:GetValue(), 3.5, "the kept slider shows the value written meanwhile")
end)
