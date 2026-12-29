-- tests/test_frame_fade.lua — the window fade (LibKa0s#98, LibKa0s v1.134.0's WidgetsFade): the
-- General > Window tab's settings (Tool window scale too, LibKa0s#167), their registration with the library, and the group info
-- popup shown through the fader (modules/Frame.lua).
--
-- The popup PARENTS THE SECURE TELEPORT BUTTON, so it is a protected frame and the fader's secure
-- rule applies (plan call C4): it fades IN on a show and HIDES AT ONCE, never a fade-out, and in
-- combat the fader does nothing (the popup's own soft hide stays the combat route). The cases run the
-- fader live (`W.FadeMode("live")`) and step it by hand (`W.FadeStep`), restoring the kit's instant
-- mode (`W.FadeMode(nil)`) at the end of every case, so no other suite sees a running fade.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/frame_fixture.lua")
local popup, closeButton = F.popup, F.closeButton

local function near(a, b) return math.abs((a or -1) - b) < 1e-6 end

-- A booted addon with the fader in live mode; `fn(NS, mock, W, f?)` runs inside, and the mode is put
-- back whatever the case does.
local function live(fn)
    local NS, _, mock = T.bootAddon()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    local ok, err = pcall(fn, NS, mock, W)
    W.FadeMode(nil)
    if not ok then error(err, 0) end
end

-- ---------------------------------------------------------------------------
-- The settings: General > Window (plan calls C1, C2)
-- ---------------------------------------------------------------------------

test("fade: General carries a Window tab with the library's rows and their defaults", function()
    -- red under: no O.FadeRows splice in settings/Panel.lua, or no `window` table in defaults/Profile.lua.
    local NS = T.bootAddon()
    local S = NS.SchemaRuntime
    local want = { { "window.fade", "bool", true }, { "window.fadeIn", "number", 0.2 },
                   { "window.fadeOut", "number", 0.2 }, { "window.toolScale", "number", 1 } }
    for _, w in ipairs(want) do
        local row = S.Find and S.Find(w[1])
        if not row then
            for _, r in ipairs(S.AllRows()) do if r.path == w[1] then row = r end end
        end
        assertTrue(row ~= nil, w[1] .. " is a schema row")
        assertEqual(row.type, w[2], w[1] .. " type")
        assertEqual(row.group, "Window", w[1] .. " sits on the Window tab")
        assertEqual(row.page, "general", w[1] .. " sits on the General page")
        assertEqual(row.default, w[3], w[1] .. " default")
        local tip = row.tooltip or row.desc
        assertTrue(type(tip) == "string" and tip ~= "", w[1] .. " has tooltip words")
    end
    local p = NS.addon.db.profile.window
    assertTrue(p ~= nil, "the profile carries the window table")
    assertEqual(p.fade, true)
    assertEqual(p.fadeIn, 0.2)
    assertEqual(p.fadeOut, 0.2)
end)

-- LibKa0s#167 (v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or no `window.toolScale` default.
    local NS, _, mock = T.bootAddon()
    local W, rows = mock.LibStub("LibKa0s-Widgets-1.0"), {}
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do
        if r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4)
    local row = rows[4]
    assertEqual(row.path, "window.toolScale")
    assertEqual(row.label, "Tool window scale")
    assertEqual(row.default, 1)
    assertEqual(row.min, 0.5)
    assertEqual(row.max, 2)
    assertTrue(near(row.step, 0.05), "step")
    assertNil(row.disabledIf, "the fade switch does not dim it")
    assertEqual(NS.addon.db.profile.window.toolScale, 1, "the profile default")
    assertEqual(W.ToolScale("WhatGroup"), 1)
    NS.SchemaRuntime.Set("window.toolScale", 1.5)
    assertTrue(near(W.ToolScale("WhatGroup"), 1.5), "the library reads the profile")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange put over the library's (the console keeps its size until reopened).
    local NS = T.bootAddon()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SchemaRuntime.Set("window.toolScale", 1.5)
    NS.SchemaRuntime.Set("window.toolScale", 1)
    NS.DebugLog:Hide()
    assertEqual(#got, 2, "resized on each write, while open")
    assertTrue(near(got[1], 1.5) and near(got[2], 1), table.concat(got, ","))
end)

-- LibKa0s#179 (v1.149.0): the tooltip is composed from the windows settings/Panel.lua names. This addon opens
-- three of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
    -- opens left out, or masterScale left out.
    local NS = T.bootAddon()
    local tip = NS.SchemaRuntime.FindRow("window.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, ["skin picker"] = true, simulator = false,
                              performance = false, export = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(NS.SchemaRuntime.FindRow("scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy and skin picker windows. Separate from Master scale.")
end)

-- LibKa0s#168 (v1.148.0): the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
    -- red under: a row rebuilt without the library's stamp, or words that already say the default.
    local NS, _, mock = T.enableAddon()
    mock.frames["WhatGroupGeneralPanel"]:Show()
    mock.fireCTimers()
    local H, byPath = NS.addon.Settings.Helpers, {}
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do byPath[r.path or ""] = r end
    local ctx, tip = H.__panelFor("general"), mock.GameTooltip
    for path, want in pairs({ scale = "Default: 1.", ["window.fadeIn"] = "Default: 0.2 seconds.",
                              ["window.toolScale"] = "Default: 1." }) do
        local widget, body = H.RenderField(ctx, byPath[path], H.EnsureScroll(ctx)), ""
        tip.AddLine = function(_, text) body = body .. tostring(text) end
        widget:__fire("OnEnter")
        tip.AddLine = nil
        local _, n = body:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. body)
        assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
    end
end)

test("fade: the Window tab sits after Notifications and before the Skin tab", function()
    -- red under: appending the rows at the end of the schema (after Appearance), which the tabbed
    -- renderer would draw as a tab after Skin, against the standard's order (v2.133.0).
    local NS = T.bootAddon()
    local order, seen = {}, {}
    for _, r in ipairs(NS.SchemaRuntime.AllRows()) do
        if r.group and not seen[r.group] then
            seen[r.group] = true
            order[#order + 1] = r.group
        end
    end
    assertEqual(table.concat(order, " | "), "Master controls | Notifications | Window | Appearance")
end)

test("fade: the Window settings are what the library reads for this addon", function()
    -- red under: no W.RegisterFade in OnInitialize (FadeConfig then answers the library defaults,
    -- whatever the profile says).
    local NS, _, mock = T.bootAddon()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    NS.addon.Settings.Helpers.Set("window.fade", false)
    NS.addon.Settings.Helpers.Set("window.fadeIn", 0.5)
    local on, fin, fout = W.FadeConfig("WhatGroup")
    assertFalse(on, "the fade switch is the profile's")
    assertEqual(fin, 0.5, "the fade-in is the profile's")
    assertEqual(fout, 0.2, "the fade-out keeps its default")
end)

-- ---------------------------------------------------------------------------
-- The popup through the fader (plan calls C3-C5, C8)
-- ---------------------------------------------------------------------------

test("fade: the popup fades in on show and rests at the master opacity", function()
    -- red under: showPopup's plain f:Show() (no fade: the popup is at full opacity at once).
    live(function(NS, mock, W)
        NS.addon.db.profile.alpha = 0.6
        NS.addon:ShowFrame()
        local f = popup(mock)
        assertTrue(f:IsShown(), "shown at once")
        assertEqual(W.FadeIsFading(f), "in", "and fading in")
        assertTrue(f:GetAlpha() < 0.6, "below its resting opacity while the fade runs")
        assertTrue(NS.addon:IsFrameOnScreen(), "on screen, logically, from the first frame")
        W.FadeStep(0.25)
        assertNil(W.FadeIsFading(f), "the fade is over after 0.2 s")
        assertTrue(near(f:GetAlpha(), 0.6), "resting at the master opacity")
    end)
end)

test("fade: the popup hides at once, never fading out (a protected frame fades in only)", function()
    -- red under: attaching the fader without `secure = true` (the mock's IsProtected answers false,
    -- so the popup would fade out and stay shown for 0.2 s).
    live(function(NS, mock, W)
        NS.addon:ShowFrame()
        W.FadeFinish()
        local f = popup(mock)
        closeButton(mock).__fire("OnClick")
        assertFalse(f:IsShown(), "hidden at once")
        assertNil(W.FadeIsFading(f), "no fade-out")
        assertTrue(near(f:GetAlpha(), 1), "and the resting opacity is put back for the next show")
    end)
end)

test("fade: a double toggle reverses: closed mid-fade-in, then opened again with a fresh fade", function()
    -- red under: the launcher toggle reading a stale shown state (a second press re-hiding), or the
    -- show bypassing the fader after a hide (no fade on the re-open).
    live(function(NS, mock, W)
        NS.addon:ShowFrame()
        local f = popup(mock)
        W.FadeStep(0.1)
        assertEqual(W.FadeIsFading(f), "in", "half-way through the fade-in")
        assertFalse(NS.addon:ToggleFrame(), "the first press closes it")
        assertFalse(f:IsShown(), "closed at once")
        assertNil(W.FadeIsFading(f), "the fade-in is dropped")
        assertTrue(NS.addon:ToggleFrame(), "the second press opens it again")
        assertEqual(W.FadeIsFading(f), "in", "with a fresh fade-in")
        W.FadeFinish()
        assertTrue(near(f:GetAlpha(), 1), "ending at the resting opacity")
    end)
end)

test("fade: a 0 s fade-in shows the popup at once", function()
    -- red under: no W.RegisterFade (the library default 0.2 s would apply).
    live(function(NS, mock, W)
        NS.addon.db.profile.window.fadeIn = 0
        NS.addon.db.profile.alpha = 0.8
        NS.addon:ShowFrame()
        local f = popup(mock)
        assertNil(W.FadeIsFading(f), "no fade")
        assertTrue(near(f:GetAlpha(), 0.8), "at its resting opacity at once")
    end)
end)

test("fade: with the fade off the popup shows at once", function()
    -- red under: no W.RegisterFade (the library default, fade on, would apply).
    live(function(NS, mock, W)
        NS.addon.db.profile.window.fade = false
        NS.addon:ShowFrame()
        local f = popup(mock)
        assertNil(W.FadeIsFading(f), "no fade")
        assertTrue(near(f:GetAlpha(), 1), "at full opacity at once")
    end)
end)

test("fade: an opacity change during the fade-in is where the fade ends", function()
    -- red under: a fixed resting alpha on the fader (spec.alpha a number read once at build).
    live(function(NS, mock, W)
        NS.addon:ShowFrame()
        local f = popup(mock)
        W.FadeStep(0.05)
        NS.addon.Settings.Helpers.Set("alpha", 0.3)
        assertEqual(W.FadeIsFading(f), "in", "the write does not cut the fade short")
        W.FadeStep(0.25)
        assertTrue(near(f:GetAlpha(), 0.3), "the fade ends at the new opacity")
    end)
end)

test("fade: closed in combat mid-fade-in, the popup stays invisible when the fade ends", function()
    -- The combat close is the popup's soft hide (alpha 0, the real Hide owed to combat end), and
    -- the fader ends a secure frame's fade at once in combat at its resting alpha. That resting
    -- alpha must be 0 while soft-hidden, or the fade's end puts the popup back on screen.
    -- red under: spec.alpha answering the master opacity without the soft-hidden check.
    live(function(NS, mock, W)
        NS.addon:ShowFrame()
        local f = popup(mock)
        W.FadeStep(0.05)
        mock.combat = true
        closeButton(mock).__fire("OnClick")
        W.FadeStep(0.05)
        assertNil(W.FadeIsFading(f), "the fade ended at once in combat")
        assertEqual(f:GetAlpha(), 0, "and left the soft-hidden popup invisible")
        assertFalse(NS.addon:IsFrameOnScreen(), "off screen, as the player asked")
        assertEqual(#mock.blocked, 0, "and no protected call was attempted")
        mock.combat = false
    end)
end)

test("fade: a show in combat is still deferred, never a fade on a protected frame", function()
    -- Pins behavior kept: the popup's own combat defer runs before the fader is reached.
    -- red under: routing the show to the fader ahead of the InCombatLockdown defer.
    live(function(NS, mock)
        mock.combat = true
        NS.addon:ShowFrame()
        local f = popup(mock)
        assertFalse(f ~= nil and f:IsShown(), "not shown in combat")
        assertEqual(#mock.blocked, 0, "no protected call was attempted")
        mock.combat = false
    end)
end)
