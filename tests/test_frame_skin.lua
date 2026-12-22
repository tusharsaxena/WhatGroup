-- tests/test_frame_skin.lua — the popup's look on the skin (WG-02; modules/FrameSkin.lua over
-- core/SkinSetup.lua's NS.Skin, LibKa0s-Skin-1.0, skinning-§3).
--
-- What this pins: every string and control the popup draws takes its look from the skin's tokens,
-- never from a literal (anti-pattern #107). Under Ka0s Default that is today's pixels exactly: the
-- FFD700 brand span and field labels and the 888888 placeholders and teleport note through this
-- addon's owner tokens (the rollout's X1), the white values through `text.highlight`. A skin switch
-- repaints all of it live, the title's brand span included, and moves the secure teleport button
-- back beside its label when the new font moved the label (inventory risk R2), out of combat only.
--
-- THE RECORD. The library records every primitive call on its target (`Skin.painted[target]`,
-- owner and arguments), and tests/wow_mock.lua records the text color a string was given, so a
-- case reads both what the popup asked for and what the switch then drew.
--
-- Every case builds its own instance (tests/run.lua), so no skin state leaks between cases.

local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local F = dofile("tests/frame_fixture.lua")
local pending, popup = F.pending, F.popup

local OWNER = "WhatGroup"
local OTHER = "obsidian"

local function skinLib(mock) return mock.LibStub("LibKa0s-Skin-1.0") end

--- Run `fn` with chat output swallowed, so a skin switch's own lines stay out of the run's log.
local function quietly(NS, fn)
    local print = NS.Print
    NS.Print = function() end
    local ok, err = pcall(fn)
    NS.Print = print
    if not ok then error(err, 0) end
end

-- The popup's content strings, in modules/FrameLayout.lua's order: six label/value pairs, then the Teleport
-- label and the note beside the button. `content` is the frame carrying the most FontStrings, as
-- tests/test_frame.lua finds it.
local function strings(mock)
    local content, most = nil, 0
    for _, f in ipairs(mock.frames) do
        if #f.__fontStrings > most then content, most = f, #f.__fontStrings end
    end
    assertTrue(content ~= nil, "the popup content frame must exist")
    local fs = content.__fontStrings
    local s = { labels = {}, values = {}, port = fs[13], note = fs[14] }
    for i = 1, 6 do
        s.labels[i] = fs[2 * i - 1]
        s.values[i] = fs[2 * i]
    end
    s.labels[7] = fs[13]
    return s
end

local function closeBtn(mock)
    for _, f in ipairs(mock.frames) do
        if f.__template == "UIPanelButtonTemplate" then return f end
    end
end

local function teleportBtn(mock)
    for _, f in ipairs(mock.frames) do
        if f.__template == "SecureActionButtonTemplate" then return f end
    end
end

--- The token a primitive was asked to paint `fs` with: S.Text's second argument.
local function textRole(mock, fs)
    local rec = skinLib(mock).painted[fs]
    if not rec or rec.owner ~= OWNER or not rec.calls.Text then return nil end
    return rec.calls.Text[1]
end

local function rgb(r, g, b) return ("%.3f,%.3f,%.3f"):format(r, g, b) end
local function colorOf(fs)
    local c = fs.__textColor
    if not c then return "unpainted" end
    return rgb(c[1], c[2], c[3])
end
local function tokenColor(NS, name) return rgb(NS.Skin.Color(name)) end

--- A token's color as the |cffrrggbb escape the library writes, each channel rounded to the byte:
--- computed here from the token, so the title cases pin bytes without asking the code under test.
local function escapeOf(NS, name)
    local r, g, b = NS.Skin.Color(name)
    local function byte(v) return math.floor(v * 255 + 0.5) end
    return ("|cff%02x%02x%02x"):format(byte(r), byte(g), byte(b))
end

-- ── Ka0s Default: today's pixels, through tokens ─────────────────────────────────────────────

test("popup skin: the title's brand span reads wg.brand, FFD700 byte for byte on Ka0s Default", function()
    -- red under: the old inline |cffFFD700 literal (#107), or the brand span snapped to title.text.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local title = popup(mock).title
    assertEqual(title:GetText(), "|cffffd700WhatGroup|r — Group Info")
    assertEqual(title:GetText():sub(1, 10), "|cffffd700", "the brand gold, byte for byte")
end)

test("popup skin: without the library the title carries the same bytes", function()
    -- The degraded facade answers Ka0s Default from NS.SKIN_FALLBACK, so the library-absent popup's
    -- title is byte for byte the live one. red under: an escape the degraded arm cannot build (the
    -- brand span uncolored, or a stray |r with no opening escape).
    local NS, _, mock = T.bootAddon{ skip = T.loadAddon.libFiles }
    NS.addon:ShowFrame()
    assertEqual(popup(mock).title:GetText(), "|cffffd700WhatGroup|r — Group Info")
end)

test("popup skin: every field label is painted in wg.label, with no inline color", function()
    -- red under: a label that still carries |cffFFD700, or one painted from text.heading (6/255 off).
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    for i, label in ipairs(strings(mock).labels) do
        assertFalse(label:GetText():find("|c", 1, true) ~= nil, "label " .. i .. " carries inline markup")
        assertEqual(textRole(mock, label), "wg.label", "label " .. i .. " is not painted from wg.label")
        assertEqual(colorOf(label), rgb(1, 215 / 255, 0), "label " .. i .. ": FFD700 on Ka0s Default")
    end
end)

test("popup skin: values read text.highlight, and every placeholder wg.placeholder", function()
    -- red under: a |cff888888 placeholder escape left in PopulateFields, or a value that keeps the
    -- placeholder's gray after real data arrives (S.Text's arguments are replaced on each call).
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local s = strings(mock)
    for i, value in ipairs(s.values) do
        assertFalse((value:GetText() or ""):find("|c", 1, true) ~= nil, "value " .. i .. " carries inline markup")
        assertEqual(textRole(mock, value), "wg.placeholder", "placeholder " .. i)
        assertEqual(colorOf(value), rgb(136 / 255, 136 / 255, 136 / 255), "placeholder " .. i .. ": 888888")
    end
    NS.addon.pendingInfo = pending()
    NS.addon:ShowFrame()
    for i = 1, 4 do
        assertEqual(textRole(mock, s.values[i]), "text.highlight", "value " .. i .. " with data")
        assertEqual(colorOf(s.values[i]), rgb(1, 1, 1), "value " .. i .. ": white on Ka0s Default")
    end
    assertEqual(s.values[1]:GetText(), "Stonevault Speedrun")
end)

test("popup skin: the teleport note is painted in wg.placeholder, its text plain", function()
    -- red under: the note's |cff888888 escape, which a skin switch could never repaint.
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[2652] = 445269   -- never marked known
    NS.addon.pendingInfo = pending({ mapID = 2652 })
    NS.addon:ShowFrame()
    local note = strings(mock).note
    assertEqual(note:GetText(), "Teleport spell not learned")
    assertEqual(textRole(mock, note), "wg.placeholder")
    assertEqual(colorOf(note), rgb(136 / 255, 136 / 255, 136 / 255))
end)

test("popup skin: the Close button is the skin's button, painted after its click script", function()
    -- red under: no S.Button (the stock red art under every skin), or a SetScript after the paint,
    -- which would replace the primitive's hover hook.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local btn = closeBtn(mock)
    local rec = skinLib(mock).painted[btn]
    assertTrue(rec ~= nil and rec.owner == OWNER and rec.calls.Button ~= nil, "Close is not S.Button'd")
    assertTrue(btn.__hooks.OnEnter ~= nil and #btn.__hooks.OnEnter > 0, "the hover hook is missing")
    btn.__fire("OnClick")
    assertFalse(popup(mock):IsShown(), "the Close button still closes")
end)

test("popup skin: the window is the owner's Shell, so a switch repaints its edge and title", function()
    -- red under: NS.ApplySkin(f) with no owner (Core's fixed SKIN, never recorded, never repainted).
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local rec = skinLib(mock).painted[popup(mock)]
    assertTrue(rec ~= nil and rec.owner == OWNER and rec.calls.Shell ~= nil, "the popup is not the owner's Shell")
end)

-- ── a skin switch ─────────────────────────────────────────────────────────────────────────────

test("popup skin: a skin switch repaints the labels, values, note and brand span live", function()
    -- red under: a brand escape baked once at build (the title stays FFD700 under every skin), or
    -- a label colored with SetTextColor outside the facade (no replay on the switch).
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[2652] = 445269
    NS.addon.pendingInfo = pending({ mapID = 2652 })
    NS.addon:ShowFrame()
    local s = strings(mock)
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    local _, applied = skinLib(mock):GetChoice(OWNER)
    assertEqual(applied, OTHER)
    for i, label in ipairs(s.labels) do
        assertEqual(colorOf(label), tokenColor(NS, "text.heading"), "label " .. i .. " under " .. OTHER)
    end
    assertEqual(colorOf(s.values[1]), tokenColor(NS, "text.highlight"), "a value under " .. OTHER)
    assertEqual(colorOf(s.note), tokenColor(NS, "text.disabled"), "the note under " .. OTHER)
    local title = popup(mock).title
    assertEqual(title:GetText(), escapeOf(NS, "title.text") .. "WhatGroup|r — Group Info",
        "the brand span follows title.text under " .. OTHER)
    quietly(NS, function() NS.ApplySkinChoice("ka0s", "ka0s") end)
    assertEqual(title:GetText():sub(1, 10), "|cffffd700", "and is FFD700 again on Ka0s Default")
    assertEqual(colorOf(s.labels[1]), rgb(1, 215 / 255, 0), "the labels are FFD700 again")
end)

test("popup skin: a repopulate paints only the values whose token moved, and the look survives", function()
    -- red under: S.Text on every Value (3712 bytes and 25 API calls per group join, tests/perf.lua),
    -- or a cache that skips a real move and leaves data in the placeholder's gray.
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    NS.addon:ShowFrame()
    local s = strings(mock)
    local real, seen = NS.Skin.Text, {}
    NS.Skin.Text = function(fs, role, opts)
        seen[#seen + 1] = role
        return real(fs, role, opts)
    end
    NS.addon:ShowFrame()
    assertEqual(#seen, 0, "the same tokens repaint nothing")
    NS.addon.pendingInfo = nil
    NS.addon:ShowFrame()
    assertEqual(#seen, 5, "five values moved to their placeholder; the role was already on its own")
    assertEqual(seen[1], "wg.placeholder")
    assertEqual(colorOf(s.values[1]), rgb(136 / 255, 136 / 255, 136 / 255), "the placeholder's gray")
    NS.addon.pendingInfo = pending()
    NS.addon:ShowFrame()
    assertEqual(colorOf(s.values[1]), rgb(1, 1, 1), "and back to data's white")
    NS.Skin.Text = real
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    NS.addon:ShowFrame()
    assertEqual(colorOf(s.values[1]), tokenColor(NS, "text.highlight"), "a skipped paint still follows a switch")
end)

-- ── the title bar (cause L9 of Ka0sAddonsCommonTasks docs/2026-11-01-FULL_SKINNING/) ─────────

--- The popup's band holder, the frame S.Band answers (LibKa0s R5-L3): read off the Shell's record,
--- so the case asks the library nothing that would add a record of its own.
local function band(mock)
    local rec = skinLib(mock).painted[popup(mock)]
    return rec and rec.regions.band
end

--- Shell's inset and band height under the live skin, the arithmetic the library lays the band by.
local function bandGeometry(NS)
    local style = NS.Skin.Token("win.borderStyle") or "flat"
    local inset = style == "flat" and NS.Skin.Token("win.borderSize") or 1
    return inset, NS.Skin.Token("title.height") or 30
end

--- The header on the band in the live skin: the band where Shell paints, the bar on the band's rect,
--- the title on the band's middle by title.align.
local function assertHeaderOnBand(NS, mock, what)
    local f, bar, b = popup(mock), F.dragHandle(mock), band(mock)
    assertTrue(b ~= nil, what .. ": the popup has a band frame")
    local inset, h = bandGeometry(NS)
    local p1 = { b:GetPoint(1) }
    assertEqual(p1[1], "TOPLEFT", what .. ": the band's first anchor")
    assertTrue(p1[2] == f, what .. ": on the popup")
    assertEqual(p1[4], inset, what .. ": in by Shell's inset")
    assertEqual(p1[5], -inset, what .. ": down by Shell's inset")
    assertEqual(b:GetHeight(), h, what .. ": title.height high")
    assertEqual(bar:GetNumPoints(), 2, what .. ": the bar takes the band's rect")
    for i = 1, 2 do
        local _, rel, _, x, y = bar:GetPoint(i)
        assertTrue(rel == b, what .. ": the bar's anchor " .. i .. " is the band")
        assertEqual(x, 0, what .. ": flush, x")
        assertEqual(y, 0, what .. ": flush, y")
    end
    -- LibKa0s v1.138.0 (SkinPaintTitle minor 1, LibKa0s#140): once the band has a width the
    -- library bounds the title between the controls, two anchors (LEFT and RIGHT on the band) and
    -- justified by title.align; before that it is the one point it always had.
    local align = NS.Skin.Token("title.align") or "CENTER"
    local n = f.title:GetNumPoints()
    assertTrue(n == 1 or n == 2, what .. ": one anchor, or two when bounded (got " .. tostring(n) .. ")")
    if n == 1 then
        local point, rel, relPoint, _, y = f.title:GetPoint(1)
        assertEqual(point, align, what .. ": the title by title.align")
        assertTrue(rel == b, what .. ": the title hangs off the band")
        assertEqual(relPoint, align, what .. ": on the band's own " .. align)
        assertEqual(y, 0, what .. ": the band's vertical middle, no typed offset")
    else
        for i = 1, 2 do
            local point, rel, relPoint, _, y = f.title:GetPoint(i)
            assertTrue(point == "LEFT" or point == "RIGHT", what .. ": a bounded title's anchor " .. i .. " is a side")
            assertEqual(relPoint, point, what .. ": on the band's own " .. tostring(point))
            assertTrue(rel == b, what .. ": the title hangs off the band")
            assertEqual(y, 0, what .. ": the band's vertical middle, no typed offset")
        end
        if align == "CENTER" then   -- a centered title is bounded symmetrically, so it stays centered
            local _, _, _, x1 = f.title:GetPoint(1)
            local _, _, _, x2 = f.title:GetPoint(2)
            assertEqual(x1, -x2, what .. ": symmetric bounds keep the title on the band's middle")
        end
    end
end

test("popup skin: the title bar is the skin's TitleBar, and the header is placed on the band", function()
    -- red under: the R4 build, where the bar hung at the popup's (0,0) with S.TitleBar's `place`
    -- anchoring the title to the bar: a 2 px edge skin then sat the band 1 px high (LibKa0s R5-L3,
    -- the owner's item 5 of Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5).
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local f, bar = popup(mock), F.dragHandle(mock)
    local rec = skinLib(mock).painted[bar]
    assertTrue(rec ~= nil and rec.owner == OWNER and rec.calls.TitleBar ~= nil, "the bar is not S.TitleBar'd")
    assertTrue(rec.calls.TitleBar[1].text == f.title, "the title is the bar's text")
    local head = skinLib(mock).painted[f]
    assertTrue(head.calls.Header ~= nil, "the popup's header is S.Header'd")
    local spec = head.calls.Header[1]
    assertTrue(spec.title == f.title, "S.Header places the title")
    assertTrue(spec.bars and spec.bars[1] == bar, "and gives the drag bar the band's rect")
    assertHeaderOnBand(NS, mock, "Ka0s Default")
end)

test("popup skin: in every skin the header sits on the band, and a switch lays it again", function()
    -- red under: a header placed once at build, or a title left on a bar at the popup's corner.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local f, bar = popup(mock), F.dragHandle(mock)
    for _, def in ipairs(skinLib(mock):Skins()) do
        -- From another skin first, so the pick below is a real switch that replays the record.
        quietly(NS, function() NS.ApplySkinChoice("ka0s", def.key == OTHER and "ka0s" or OTHER) end)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
        f.title:ClearAllPoints()
        f.title:SetPoint("TOPLEFT", bar, "TOPLEFT", 3, 3)
        quietly(NS, function() NS.ApplySkinChoice("ka0s", def.key) end)
        assertHeaderOnBand(NS, mock, def.key)
    end
end)

test("popup skin: no line under the title, and the content hangs off the bar (R4-SEP)", function()
    -- red under: a 1px rule under the title bar (the owner's "no separator line below header", every
    -- window like the Skin Tester's), or the typed -38 against the window, which a taller
    -- title.height overruns.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local f, bar = popup(mock), F.dragHandle(mock)
    assertTrue(f.divider == nil, "the popup carries no divider for the Shell to tint")
    for _, tex in ipairs(f.__textures) do
        for i = 1, tex:GetNumPoints() do
            local _, relativeTo = tex:GetPoint(i)
            assertFalse(relativeTo == bar, "no texture of the popup hangs off the title bar")
        end
    end
    local content
    for _, kid in ipairs(mock.frames) do
        if #kid.__fontStrings >= 14 then content = kid end
    end
    local point, relativeTo, relativePoint, x, y = content:GetPoint(1)
    assertEqual(point, "TOPLEFT")
    assertTrue(relativeTo == bar, "the content follows the bar")
    assertEqual(relativePoint, "BOTTOMLEFT")
    assertEqual(x, 14)
    assertEqual(y, -8)
end)

test("popup skin: one title band: the bar paints it and the Shell's top bar stays off", function()
    -- red under: S.TitleBar over a plain Shell: title.bg's 0.9 alpha drawn twice, darker than any
    -- other window's band.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local shell = skinLib(mock).painted[popup(mock)]
    assertTrue(shell.calls.Shell[1] ~= nil and shell.calls.Shell[1].noTopBar == true, "the Shell owes noTopBar")
    local top = shell.regions.top
    assertTrue(top == nil or not top:IsShown(), "the Shell's band is not drawn")
    local bar = skinLib(mock).painted[F.dragHandle(mock)]
    assertTrue(bar.regions.fill ~= nil, "the bar's own band is")
    -- A switch replays what was recorded, so the band stays single.
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    top = shell.regions.top
    assertTrue(top == nil or not top:IsShown(), "still one band after a switch")
end)

-- ── the teleport icon's border (cause A1) ─────────────────────────────────────────────────────

--- The icon's Texture, the one region recorded with IconBorder, and the library's record of it.
local function iconEdge(mock)
    for _, tex in ipairs(mock.textures) do
        local rec = skinLib(mock).painted[tex]
        if rec and rec.calls.IconBorder then return tex, rec end
    end
end

test("popup skin: the teleport icon wears the skin's icon border, on its Texture", function()
    -- red under: the bare 24px texture (no IconBorder), a flat 1px edge with no fromSkin, or the
    -- library handed the secure button itself, which a skin switch would write to in combat.
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[2652] = 445269
    NS.addon.pendingInfo = pending({ mapID = 2652 })
    NS.addon:ShowFrame()
    local icon, rec = iconEdge(mock)
    assertTrue(icon ~= nil, "nothing drew the icon's border")
    assertEqual(rec.owner, OWNER)
    assertTrue(rec.calls.IconBorder[1].fromSkin == true, "the skin's family, not a flat 1px")
    assertEqual(icon, teleportBtn(mock).__textures[1], "the icon's own Texture, not the secure button")
    assertTrue(skinLib(mock).painted[teleportBtn(mock)] == nil, "nothing recorded on the secure button")
    local holder = rec.regions.holder
    assertTrue(holder.__parent == teleportBtn(mock), "a child, so it shows and dims with the button")
    -- LibKa0s R3-L3: 1 px in every skin, Ka0s Default included.
    assertEqual(rec.regions.edgeLeft:GetWidth(), 1, "the 1 px outline")
    -- R3-L3's zoom: the library crops the icon's own Texture to 0.08..0.92 (LibKa0s v1.138.0, ICON_CROP), so the art's beveled
    -- edge never shows inside the outline. Red if the edge were hung where no icon is named. The
    -- mock's SetTexCoord is a catch-all, so a spy on the setter reads a repaint's crop.
    local crop
    icon.SetTexCoord = function(self, ...)
        crop = { ... }
        return self
    end
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    assertTrue(crop ~= nil, "the repaint never zoomed the icon")
    assertEqual(table.concat(crop, " "), "0.08 0.92 0.08 0.92", "the icon's art zoomed to 0.08..0.92")
end)

test("popup skin: the teleport icon is a window icon, so its edge is icon.outline, never the HUD's", function()
    -- LibKa0s R4-L4 (SMOKE_ROUND4 R4_ADDENDUM_HUD_ICON_EDGE.md): `opts.hud = true` draws a HUD
    -- icon's edge in `icon.border` (black under Ka0s Default). The popup is a window, so the
    -- teleport icon keeps the outline (#4D4D57 under Ka0s Default). Red if FrameSkin.IconEdge passed
    -- hud, or if the edge came out in icon.border.
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[2652] = 445269
    NS.addon.pendingInfo = pending({ mapID = 2652 })
    NS.addon:ShowFrame()
    local _, rec = iconEdge(mock)
    assertTrue(rec ~= nil, "nothing drew the icon's border")
    assertTrue(rec.calls.IconBorder[1].hud ~= true, "a window icon, not a HUD one")
    -- The mock's SetColorTexture is a catch-all, so a spy on the setter reads a repaint's color.
    local c
    rec.regions.edgeLeft.SetColorTexture = function(self, ...)
        c = { ... }
        return self
    end
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    quietly(NS, function() NS.ApplySkinChoice("ka0s", "ka0s") end)
    assertTrue(type(c) == "table" and type(c[1]) == "number", "the repaint never colored the edge")
    local hex = string.format("%02X%02X%02X", math.floor(c[1] * 255 + 0.5),
        math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
    assertEqual(hex, "4D4D57", "Ka0s Default's window outline, not the HUD's black icon.border")
end)

test("popup skin: a skin switch redraws the icon's border, 1 px in every skin, in combat too", function()
    -- red under: an edge drawn once at build, or a repaint that reaches the secure button in combat.
    -- The edge is 1 px in every skin since LibKa0s R3-L3; a switch still rewrites it. The spy is on the
    -- setter, which the width getter alone could not tell from a stale read.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local _, rec = iconEdge(mock)
    local left, wrote = rec.regions.edgeLeft, {}
    local real = left.SetWidth
    left.SetWidth = function(self, w)
        wrote[#wrote + 1] = w
        return real(self, w)
    end
    mock.combat = true
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    mock.combat = false
    assertEqual(wrote[#wrote], 1, "obsidian's 1px edge drew")
    assertEqual(#mock.blocked, 0, "nothing protected was touched: " .. table.concat(mock.blocked, ", "))
    quietly(NS, function() NS.ApplySkinChoice("ka0s", "ka0s") end)
    assertEqual(wrote[#wrote], 1, "and Ka0s Default's 1 px again (LibKa0s R3-L3: 1 px in every skin)")
end)

-- ── the secure teleport button's anchor (inventory R2) ───────────────────────────────────────

test("popup skin: a skin switch re-anchors the teleport button beside its moved label", function()
    -- A skin with a larger body font moves the Teleport label down; the secure button's TOPLEFT
    -- is computed from the label's rendered top, so it is computed again after the switch.
    -- red under: the anchor computed once at build (the button drifts off its label).
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local s, btn = strings(mock), teleportBtn(mock)
    local _, _, _, _, y0 = btn:GetPoint(1)
    assertEqual(y0, 0, "the mock's label sits at the frame's top at build")
    rawset(s.port, "GetTop", function() return -150 end)
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    assertEqual(btn:GetNumPoints(), 1, "one anchor, replaced rather than stacked")
    local point, _, _, x, y = btn:GetPoint(1)
    assertEqual(point, "TOPLEFT")
    assertEqual(y, -150, "the button follows the label's new top")
    assertEqual(x, 72 + 6, "beside the label, as at build")
end)

test("popup skin: in combat the re-anchor waits for combat end, then lands", function()
    -- SetPoint on a protected frame is refused under lockdown; `/wg set skin.skin` can arrive in
    -- combat (the CLI is not combat-locked like the panel).
    -- red under: an unguarded SetPoint in combat, or a deferred anchor that is never replayed.
    local NS, _, mock = T.bootAddon()
    NS.addon:ShowFrame()
    local s, btn = strings(mock), teleportBtn(mock)
    rawset(s.port, "GetTop", function() return -150 end)
    mock.combat = true
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    local _, _, _, _, y = btn:GetPoint(1)
    assertEqual(y, 0, "the protected anchor must not move in combat")
    mock.combat = false
    NS.FrameDrainCombatEnd()
    _, _, _, _, y = btn:GetPoint(1)
    assertEqual(y, -150, "the queued anchor lands at combat end")
end)

test("popup skin: a switch while stood down queues no anchor; the stand-up re-anchors", function()
    -- A disabled addon has no PLAYER_REGEN_ENABLED drain, so an anchor queued after
    -- NS.FrameStandDown wiped the queue would sit there until re-enable. Another Ka0s addon's
    -- "Copy to every Ka0s addon" or an EllesmereUI repaint can move this skin while it is off.
    -- red under: an AnchorTeleport with no stand-down gate (combatQueue holds "teleportAnchor"),
    -- or a stand-up that does not re-anchor (the button stays beside the label's old top).
    local NS, _, mock = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    NS.addon:ShowFrame()
    local s, btn = strings(mock), teleportBtn(mock)
    quietly(NS, function() H.Set("enabled", false) end)
    assertTrue(NS.IsStoodDown(), "the switch stood the addon down")
    rawset(s.port, "GetTop", function() return -150 end)
    mock.combat = true
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    assertEqual(#NS.FrameSnapshot().combatQueue, 0, "a stood-down skin switch queued protected work")
    mock.combat = false
    quietly(NS, function() NS.ApplySkinChoice("ka0s", "ka0s") end)
    local _, _, _, _, y = btn:GetPoint(1)
    assertEqual(y, 0, "a stood-down skin switch moved the protected button")
    quietly(NS, function() H.Set("enabled", true) end)
    assertFalse(NS.IsStoodDown(), "and the switch stood it back up")
    _, _, _, _, y = btn:GetPoint(1)
    assertEqual(y, -150, "the stand-up re-anchors the button beside its label")
end)

test("popup skin: a switch before the popup exists builds nothing", function()
    -- The look is lazy like the popup: OnLooksChanged before the first show must not build it.
    local NS, _, mock = T.bootAddon()
    quietly(NS, function() NS.ApplySkinChoice("ka0s", OTHER) end)
    assertTrue(popup(mock) == nil, "a skin switch built the popup")
end)

-- ── the degraded facade ───────────────────────────────────────────────────────────────────────

test("popup skin: the degraded popup keeps its 30px bar and centered title, with no edge", function()
    -- Without the library S.TitleBar colors the text and S.IconBorder is a no-op, so the bar's
    -- own build is what a degraded install draws.
    -- red under: a bar whose height or title anchor only the skin's `place` writes.
    local NS, _, mock = T.bootAddon{ skip = T.loadAddon.libFiles }
    NS.addon:ShowFrame()
    local f, bar = popup(mock), F.dragHandle(mock)
    assertEqual(bar:GetHeight(), 30)
    local point, _, _, x, y = f.title:GetPoint(1)
    assertEqual(point, "CENTER")
    assertEqual(x, 0)
    assertEqual(y, 0, "the host's S.TitleBar never places the text, so the build anchor is what draws")
    assertEqual(colorOf(f.title), rgb(1, 0.82, 0), "title.text from the host copy")
end)

test("popup skin: the degraded popup's edge draws the host copy's win.bg and win.border", function()
    -- core/CoreSetup.lua's degraded NS.ApplySkin reads NS.SKIN_FALLBACK, the one host copy of the Ka0s
    -- Default tokens (core/SkinSetup.lua, held to the live library by tests/test_skinsetup.lua).
    -- red under: a degraded arm that sets no color and leaves the backdrop white, or reads another
    -- token. A second hand-typed { r, g, b, a } there is the kit's test_skin_values to catch (revision 58).
    local NS = T.bootAddon{ skip = T.loadAddon.libFiles }
    local got = {}
    local f = { SetBackdrop = function(_, t) got.backdrop = t end,
                SetBackdropColor = function(_, ...) got.bg = { ... } end,
                SetBackdropBorderColor = function(_, ...) got.border = { ... } end }
    NS.ApplySkin(f, nil, "WhatGroup")
    assertTrue(got.backdrop ~= nil, "the degraded edge set no backdrop")
    local want = { bg = NS.SKIN_FALLBACK["win.bg"], border = NS.SKIN_FALLBACK["win.border"] }
    for part, c in pairs(want) do
        assertTrue(got[part] ~= nil, part .. " was never set")
        for i = 1, 4 do assertEqual(got[part][i], c[i], part .. " channel " .. i) end
    end
end)

-- A string that records the three calls S.HudFont owes it.
local function recordingString()
    local fs = {}
    function fs.SetFont(_, face, size, flags) fs.font = { face, size, flags } end
    function fs.SetShadowColor(_, _, _, _, a) fs.shadowAlpha = a end
    function fs.SetShadowOffset(_, x, y) fs.shadowOffset = { x, y } end
    return fs
end

test("popup skin: the degraded S.HudFont draws: a face, a size and the From skin flags", function()
    -- The Options document's Moving-to, step 7: the one member that must draw, or a string has no face.
    -- red under: a no-op stub, or opts.flags handed to SetFont without S.FontFlags ("@skin" as flags).
    local degraded, env = T.newAddon{ skip = T.loadAddon.libFiles }
    local fs = recordingString()
    degraded.Skin.HudFont(fs, { flags = degraded.Skin.FROM_SKIN, shadow = true })
    assertTrue(fs.font ~= nil, "S.HudFont set no font")
    assertEqual(fs.font[1], env.STANDARD_TEXT_FONT)
    assertEqual(fs.font[2], 12)
    assertEqual(fs.font[3], "OUTLINE")
    assertEqual(fs.shadowAlpha, 1)
    assertEqual(fs.shadowOffset[1], 1)
    assertEqual(fs.shadowOffset[2], -1)
end)

test("popup skin: the degraded S.BarBorder answers its stored three, and S.HoverArt draws nothing", function()
    -- red under: a no-op BarBorder, which would lose a future bar's border with the library absent.
    local degraded = T.newAddon{ skip = T.loadAddon.libFiles }
    local style, show, size = degraded.Skin.BarBorder("Solid", true, 2, true)
    assertEqual(style, "Solid")
    assertEqual(show, true)
    assertEqual(size, 2)
    assertEqual(degraded.Skin.HoverArt({}), nil)
end)

test("popup skin: the degraded S.HudFont clears the shadow on its off arm", function()
    -- red under: a stub that writes the on arm only, which leaves a reused string's shadow standing.
    local degraded = T.newAddon{ skip = T.loadAddon.libFiles }
    local fs = recordingString()
    degraded.Skin.HudFont(fs, {})
    assertEqual(fs.shadowAlpha, 0)
    assertEqual(fs.shadowOffset[1], 0)
    assertEqual(fs.shadowOffset[2], 0)
end)

test("popup skin: the degraded S.MarkText answers a string a caller can concatenate", function()
    -- red under: a stub answering nil, which a caller's `..` raises on.
    local degraded = T.newAddon{ skip = T.loadAddon.libFiles }
    assertEqual(degraded.Skin.MarkText("x\\y", 16), "|Tx\\y:16:16|t")
    assertEqual(degraded.Skin.MarkText("x\\y"), "|Tx\\y:14:14|t")
end)

test("popup skin: the degraded facade paints a token name with that token's color", function()
    -- Without the library S.Text is core/SkinSetup.lua's: a role maps to text.<role>, and a token
    -- name (wg.label, text.highlight) is read as itself, from the host copy of Ka0s Default.
    local degraded = T.newAddon{ skip = T.loadAddon.libFiles }
    local seen = {}
    local fs = { SetTextColor = function(_, r, g, b) seen[1] = rgb(r, g, b) end }
    degraded.Skin.Text(fs, "wg.label")
    assertEqual(seen[1], rgb(1, 215 / 255, 0))
    degraded.Skin.Text(fs, "text.highlight")
    assertEqual(seen[1], rgb(1, 1, 1))
    degraded.Skin.Text(fs, "wg.placeholder")
    assertEqual(seen[1], rgb(136 / 255, 136 / 255, 136 / 255))
end)
