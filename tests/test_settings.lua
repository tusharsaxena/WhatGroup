-- tests/test_settings.lua — schema defaults, validation, Get/Set, reset.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertNil, assertTrue = T.test, T.assertEqual, T.assertNil, T.assertTrue

test("settings: BuildDefaults threads profile + global defaults", function()
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(d.profile.enabled, true)
    assertEqual(d.profile.notify.delay, 0)
    assertEqual(d.profile.notify.enabled, true)
    assertEqual(d.profile.frame.autoShow, true)
    assertEqual(d.global.schemaVersion, 0)
end)

test("settings: defaults source from NS.C (defaults/Profile.lua, WG-24)", function()
    local NS = T.newAddon()
    assertEqual(type(NS.C), "table")
    assertEqual(NS.C.enabled, true)
    assertEqual(NS.C.notify.delay, 0)
    -- BuildDefaults threads the NS.C values through unchanged.
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(d.profile.enabled, NS.C.enabled)
    assertEqual(d.profile.notify.delay, NS.C.notify.delay)
end)

test("settings: BuildDefaults seeds an empty global.windows table (WG-26)", function()
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(type(d.global.windows), "table")
end)

test("settings: debug is not a persisted schema row (WG-12)", function()
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertNil(d.profile.debug)
    assertNil(NS.addon.Settings.Helpers.FindSchema("debug"))
end)

test("settings: ValidateSchema reports zero errors", function()
    local NS = T.newAddon()
    assertEqual(NS.addon.Settings.Helpers.ValidateSchema(), 0)
end)

test("settings: Get/Set round-trips through db.profile", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    H.Set("notify.delay", 3.0)
    assertEqual(H.Get("notify.delay"), 3.0)
end)

test("settings: RestoreAllDefaults resets a changed value", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    H.Set("notify.delay", 7.0)
    H.RestoreAllDefaults()
    assertEqual(H.Get("notify.delay"), 0)
end)

test("settings: RestoreAllDefaults prunes orphaned profile keys (F1)", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    -- Simulate a key left behind by a removed/renamed schema row or a
    -- hand-edited SavedVariables file, both at the top level and nested.
    NS.addon.db.profile.legacyOrphan = "stale"
    NS.addon.db.profile.notify.oldKey = 42
    H.RestoreAllDefaults()
    assertNil(NS.addon.db.profile.legacyOrphan)
    assertNil(NS.addon.db.profile.notify.oldKey)
    -- Known keys are still restored to their defaults.
    assertEqual(H.Get("notify.delay"), 0)
    assertEqual(H.Get("enabled"), true)
end)

test("settings: RestoreAllDefaults deep-copies table defaults (F2)", function()
    -- The row has to exist BEFORE the db does: a reset is `db:ResetProfile()` now
    -- (options-ui-§12), so what it restores is AceDB's defaults table, and that is built from the
    -- schema at AceDB:New time. Appending a row afterwards -- which is what this case used to do --
    -- describes nothing the client can produce, because every real row is declared at load.
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    S[#S + 1] = { section = "x", group = "X", path = "tableRow",
                  type = "bool", label = "t", default = { nested = { a = 1 } } }
    -- The db is built HERE, after the row exists, because BuildDefaults reads the schema.
    NS.addon:OnInitialize()
    local H = NS.addon.Settings.Helpers

    local template
    for _, def in ipairs(S) do if def.path == "tableRow" then template = def.default end end
    assertTrue(type(template) == "table", "the fixture row is missing")

    H.RestoreAllDefaults()
    -- Mutating the profile copy must not reach back into the schema default.
    H.Get("tableRow").nested.a = 999
    assertEqual(template.nested.a, 1)
end)

test("settings: RestoreAllDefaults skips per-row onChange (F3)", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    local S = NS.addon.Settings.Schema
    local calls = 0
    S[#S + 1] = { section = "x", group = "X", path = "probe",
                  type = "bool", label = "p", default = true,
                  onChange = function() calls = calls + 1 end }
    H.RestoreAllDefaults()
    assertEqual(calls, 0)
end)

test("settings: enabled=false onChange wipes capture", function()
    local NS = T.bootAddon()
    NS.addon.pendingInfo = { title = "x" }
    NS.addon.Settings.Helpers.Set("enabled", false)
    assertNil(NS.addon.pendingInfo)
end)

-- ---------------------------------------------------------------------------
-- Schema shape
-- ---------------------------------------------------------------------------

-- assertTrue is already bound at the head of the file; only assertFalse is new here.
local assertFalse = T.assertFalse

-- Source-text cases below read the seam files themselves: a declaration that must NOT be present
-- is invisible in the loaded schema, because a hand-written copy of a composed row looks exactly
-- like the composed one once it is in the array.
local function readFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local body = f:read("*a")
    f:close()
    return body
end

-- The string rows with no value set (see the case below): the skin's Font and Texture overrides.
local FREE_TEXT = { ["skin.font"] = true, ["skin.texture"] = true }

test("settings: every schema row declares the fields the panel and CLI need", function()
    local NS = T.newAddon()
    for i, def in ipairs(NS.addon.Settings.Schema) do
        local where = "row #" .. i .. " (" .. tostring(def.path) .. ")"
        assertEqual(type(def.path), "string", where .. " path")
        assertEqual(type(def.section), "string", where .. " section")
        assertEqual(type(def.group), "string", where .. " group")
        assertEqual(type(def.label), "string", where .. " label")
        assertTrue(def.type == "bool" or def.type == "number" or def.type == "string",
            where .. " type")
        assertTrue(def.default ~= nil, where .. " default")
        -- An enum row is only usable if the panel and the CLI can both enumerate it. A map of
        -- values needs `sorting` for an order; a list of { value, text } (the skin rows) is ordered
        -- by itself. The two free-text rows are the skin overrides: LibSharedMedia keys, which a
        -- media pack may register after this file loads, so no value set can be declared.
        if def.type == "string" and def.values == nil then
            assertTrue(FREE_TEXT[def.path] == true, where .. " a string row with no values")
        elseif def.type == "string" then
            assertEqual(type(def.values), "table", where .. " values")
            local list = type(def.values[1]) == "table" and def.values[1].value ~= nil
            if not list then assertEqual(type(def.sorting), "table", where .. " sorting") end
        end
    end
end)

test("settings: schema paths are unique", function()
    local NS = T.newAddon()
    local seen = {}
    for _, def in ipairs(NS.addon.Settings.Schema) do
        assertNil(seen[def.path], "duplicate schema path: " .. tostring(def.path))
        seen[def.path] = true
    end
end)

test("settings: every schema row carries a tooltip", function()
    -- A row the library emits whole (the Window tab's O.FadeRows, LibKa0s v1.134.0) carries its
    -- words as `desc`, which the library's widgets read when there is no `tooltip`; the host leaves
    -- them as they are rather than restamping them (XC-04), so either name counts here.
    local NS = T.newAddon()
    for _, def in ipairs(NS.addon.Settings.Schema) do
        local tip = def.tooltip or def.desc
        assertEqual(type(tip), "string", "no tooltip for " .. def.path)
        assertTrue(#tip > 0, "empty tooltip for " .. def.path)
    end
end)

test("settings: every number row declares min, max and step", function()
    local NS = T.newAddon()
    for _, def in ipairs(NS.addon.Settings.Schema) do
        if def.type == "number" then
            assertEqual(type(def.min), "number", def.path .. " min")
            assertEqual(type(def.max), "number", def.path .. " max")
            assertEqual(type(def.step), "number", def.path .. " step")
            assertTrue(def.min <= def.default and def.default <= def.max,
                def.path .. " default sits outside its own bounds")
        end
    end
end)

test("settings: ValidateSchema counts each defect on a broken row", function()
    local NS, _, mock = T.newAddon()
    local S = NS.addon.Settings.Schema
    S[#S + 1] = { type = "color", label = 42 }   -- no path, bad type/section/group/label
    local mark = #mock.prints
    assertEqual(NS.addon.Settings.Helpers.ValidateSchema(), 5,
        "path, type, section, group and label are each reported")
    assertTrue(#mock.prints > mark, "and each defect is printed for the author")
end)

test("settings: ValidateSchema reports a non-table row", function()
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    S[#S + 1] = "not a row"
    assertEqual(NS.addon.Settings.Helpers.ValidateSchema(), 1)
end)

test("settings: a broken row does not stop the panel registering", function()
    local NS, _, mock = T.bootAddon()
    local S = NS.addon.Settings.Schema
    S[#S + 1] = { type = "color", label = 42 }
    NS.addon.Settings.Register()
    assertEqual(#mock.categories, 2,
        "a bad row is an author bug: report it, but still ship the panel")
end)

-- ---------------------------------------------------------------------------
-- BuildDefaults
-- ---------------------------------------------------------------------------

test("settings: BuildDefaults nests dotted paths into real subtables", function()
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(type(d.profile.notify), "table")
    assertEqual(type(d.profile.frame), "table")
    assertNil(d.profile["notify.delay"], "the dotted key itself must not be stored flat")
end)

test("settings: BuildDefaults covers every schema row", function()
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    local function dig(path)
        local node = d.profile
        for part in path:gmatch("[^.]+") do
            if type(node) ~= "table" then return nil end
            node = node[part]
        end
        return node
    end
    for _, def in ipairs(NS.addon.Settings.Schema) do
        if def.sessionOnly then
            -- A session-only row's storage is its own set(), not the db. Threading a default for
            -- it would materialize the very db.profile branch WG-12 exists to keep empty.
            assertNil(dig(def.path), "BuildDefaults must not persist " .. def.path)
        elseif def.path:match("^global%.") then
            -- The minimap row is stored GLOBALLY (launcher-§3), so its default is seeded in the
            -- `global` half and threading it through the profile walk would write a
            -- `profile.global.…` branch nothing reads. SHOWN by default, which is `hide = false`.
            assertNil(dig(def.path), "a global row must not reach db.profile: " .. def.path)
            assertEqual(d.global.minimap.hide, false, "the table LibDBIcon keeps is materialized")
        else
            assertTrue(dig(def.path) ~= nil, "BuildDefaults skipped " .. def.path)
        end
    end
end)

test("settings: BuildDefaults deep-copies table defaults", function()
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    local template = { list = { 1, 2, 3 } }
    S[#S + 1] = { section = "x", group = "X", path = "tbl", type = "bool",
                  label = "t", default = template }
    local d = NS.addon.Settings.BuildDefaults()
    d.profile.tbl.list[1] = 99
    assertEqual(template.list[1], 1, "the canonical default must not be aliased")
end)

test("settings: BuildDefaults is a fresh table each call", function()
    local NS = T.newAddon()
    local a = NS.addon.Settings.BuildDefaults()
    local b = NS.addon.Settings.BuildDefaults()
    a.profile.enabled = false
    assertEqual(b.profile.enabled, true)
end)

-- ---------------------------------------------------------------------------
-- Get / Set
--
-- The seam is LibKa0s-Schema-1.0's since WhatGroup#22. The cases below marked RE-PINNED AT ADOPTION
-- pin the behavior that changed on purpose, each naming the bullet of LibKa0s docs/api/Schema/version-2-docs.md, Adoption notes
-- that sanctions it; before the adoption each asserted the host seam's old answer.
-- ---------------------------------------------------------------------------

test("settings: Get returns nil before the db exists", function()
    local NS = T.newAddon()   -- no OnInitialize
    assertNil(NS.addon.Settings.Helpers.Get("enabled"))
end)

test("settings: Set before the db exists is a harmless no-op", function()
    local NS = T.newAddon()
    local ok = pcall(function() NS.addon.Settings.Helpers.Set("enabled", false) end)
    assertTrue(ok)
end)

-- RE-PINNED AT ADOPTION (Adoption notes, "Behavior that changes for some hosts": an unknown path is
-- refused rather than stored). The write still materializes the intermediates of a path a row
-- declares; a path no row declares is refused and creates nothing.
test("settings: a write creates the intermediate tables it walks through", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    NS.addon.db.profile.notify = nil
    assertTrue(H.Set("notify.delay", 7))
    assertEqual(NS.addon.db.profile.notify.delay, 7, "the missing parent was created")
    local ok, err = H.Set("deep.nested.value", 7)
    assertFalse(ok, "a path no row declares is refused")
    assertEqual(err, "Setting not found: deep.nested.value")
    assertNil(NS.addon.db.profile.deep, "and nothing was materialized for it")
end)

-- savedvariables-§2 — A READ DOES NOT WRITE. The write path above still
-- materializes, and must; this pins that the read path does not. A Get that
-- grows db.profile one empty table per segment turns every typo'd path into a
-- permanent empty branch in SavedVariables, and leaves the next read unable to
-- tell that typo from real-but-empty data.
test("settings: Get on an unknown deep path returns nil and creates no table", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    assertNil(H.Get("brandnew.deep.leaf"), "an unknown path reads as nil")
    assertNil(NS.addon.db.profile.brandnew, "the read materialized a parent table")
end)

test("settings: Resolve replaces a non-table intermediate", function()
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    NS.addon.db.profile.notify = "corrupted"   -- e.g. a hand-edited SavedVariables
    H.Set("notify.delay", 2)
    assertEqual(NS.addon.db.profile.notify.delay, 2)
end)

-- RE-PINNED AT ADOPTION (Adoption notes: every single-consumer write semantic stays in the host
-- that has it, in front of the seam; this host had no caller left for its side-effect-free write).
-- There is no RawSet: every write is the seam's, and runs the row's onChange.
test("settings: there is no RawSet; a write to `enabled` always runs its onChange", function()
    local NS = T.bootAddon()
    NS.addon:OnEnable()
    assertNil(NS.addon.Settings.Helpers.RawSet, "the side-effect-free writer is gone")
    NS.addon.Settings.Helpers.Set("enabled", false)
    assertEqual(NS.addon.db.profile.enabled, false)
    assertTrue(NS.IsStoodDown(), "the master switch's onChange took the disabled hold")
end)

-- RE-PINNED AT ADOPTION (Adoption notes: skip flags stay in the host, and this host's are gone).
-- The seam's third argument is an instance id, so an options table there suppresses nothing.
test("settings: Set takes no skipOnChange option", function()
    local NS = T.bootAddon()
    NS.addon:OnEnable()
    NS.addon.Settings.Helpers.Set("enabled", false, { skipOnChange = true })
    assertTrue(NS.IsStoodDown(), "the onChange ran anyway")
end)

-- RE-PINNED AT ADOPTION (Adoption notes, "Behavior that changes for some hosts": a raising onChange
-- propagates rather than being caught). The value is stored before the reaction runs, so the
-- error never claims less than happened.
test("settings: a throwing onChange propagates, after the value landed", function()
    local NS = T.bootAddon()
    NS.SchemaRuntime.AddRows({ { section = "x", group = "X", path = "boom", type = "bool",
                                 label = "b", default = false,
                                 onChange = function() error("onChange exploded", 0) end } })
    local ok, err = pcall(NS.addon.Settings.Helpers.Set, "boom", true)
    assertFalse(ok, "the onChange's error reaches the caller")
    assertEqual(err, "onChange exploded")
    assertEqual(NS.addon.Settings.Helpers.Get("boom"), true, "the value still landed")
end)

-- RE-PINNED AT ADOPTION (Adoption notes, "Behavior that changes for some hosts": an unknown path is
-- refused rather than stored; JC-2).
test("settings: Set on a path with no schema row is refused and stores nothing", function()
    local NS = T.bootAddon()
    local ok, err = NS.addon.Settings.Helpers.Set("adhoc", 5)
    assertFalse(ok)
    assertEqual(err, "Setting not found: adhoc")
    assertNil(NS.addon.db.profile.adhoc, "nothing stored")
end)

test("settings: FindSchema matches on the exact path", function()
    local NS = T.newAddon()
    local H = NS.addon.Settings.Helpers
    assertEqual(H.FindSchema("notify.delay").type, "number")
    assertNil(H.FindSchema("notify"), "a path prefix is not a row")
    assertNil(H.FindSchema("notify.delay.extra"))
end)

-- ---------------------------------------------------------------------------
-- RestoreDefaults / RefreshAll
-- ---------------------------------------------------------------------------

test("settings: RestoreAllDefaults restores every schema row", function()
    -- The reset's own writes, not the picker it re-offers after the sweep (its preview is test mode).
    local NS = T.quietPicker(T.bootAddon())
    local H = NS.addon.Settings.Helpers
    for _, def in ipairs(NS.addon.Settings.Schema) do
        H.Set(def.path, def.type == "bool" and not def.default or 9)
    end
    H.RestoreAllDefaults()
    for _, def in ipairs(NS.addon.Settings.Schema) do
        assertEqual(H.Get(def.path), def.default, def.path .. " was not restored")
    end
end)

test("settings: RestoreAllDefaults leaves db.global untouched", function()
    local NS = T.bootAddon()
    NS.addon.db.global.windows.popup = { point = "CENTER", relPoint = "CENTER", x = 1, y = 2 }
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(NS.addon.db.global.schemaVersion, 2)
    assertTrue(NS.addon.db.global.windows.popup ~= nil,
        "window geometry is account-wide and survives a profile reset")
end)

-- The refresher registry is LibKa0s-Options-1.0's now, and PER-CTX rather than per-addon: every
-- widget maker appends its updater closure to the ctx it drew into, and a re-render reassigns the
-- list so a released widget's closure cannot outlive it (options-ui-§11). A probe pushed onto a
-- live ctx.refreshers is therefore exactly what a rendered widget looks like to RefreshScalars.
--
-- The page has to be SHOWN. The library refuses to refresh an off-screen page and flags it dirty
-- instead, which is the whole point of the two-tier split — so `panel:Show()` (which fires OnShow
-- the way the client does) is part of the setup rather than an incidental detail.
local function probedPanel()
    local NS, _, mock = T.enableAddon()
    T.quietPicker(NS)   -- the reset's own refreshes, not the picker's test mode (R6-PV)
    local panel = mock.frames["WhatGroupGeneralPanel"]
    panel:Show()
    mock.fireCTimers()
    local ctx = NS.addon.Settings.Helpers.__panelFor("general")
    local runs = { n = 0 }
    ctx.refreshers[#ctx.refreshers + 1] = function() runs.n = runs.n + 1 end
    return NS, ctx, mock, runs
end

test("settings: RefreshAll runs every refresher on the open page, in registration order", function()
    local NS, ctx, _, runs = probedPanel()
    local order = {}
    for _, key in ipairs({ "a", "b", "c" }) do
        ctx.refreshers[#ctx.refreshers + 1] = function() order[#order + 1] = key end
    end
    NS.addon.Settings.Helpers.RefreshAll()
    assertEqual(table.concat(order, ","), "a,b,c")
    assertEqual(runs.n, 1)
end)

test("settings: a throwing refresher does not abort the sweep", function()
    -- Each refresher is pcall'd individually, so one dead widget cannot take the rest of the UI
    -- down with it.
    local NS, ctx = probedPanel()
    local ran = false
    ctx.refreshers[#ctx.refreshers + 1] = function() error("refresher exploded") end
    ctx.refreshers[#ctx.refreshers + 1] = function() ran = true end
    NS.addon.Settings.Helpers.RefreshAll()
    assertTrue(ran, "a broken refresher must not abort the sweep")
end)

test("settings: a hidden page is not refreshed — it is flagged dirty (options-ui-§11)", function()
    -- The other half of the two-tier split, and the reason RefreshAll is cheap: refreshing pages
    -- nobody is looking at is what anti-patterns #39 is about.
    local NS, ctx, _, runs = probedPanel()
    ctx.panel:Hide()
    NS.addon.Settings.Helpers.RefreshAll()
    assertEqual(runs.n, 0, "an off-screen page runs no refreshers")
    assertTrue(ctx._dirty, "it is marked dirty instead, to re-render on its next show")
end)

-- RE-PINNED AT ADOPTION (Adoption notes: skip flags stay in the host, and this host's are gone).
-- Every write through the seam announces, and the announce is the refresh.
test("settings: every Set re-syncs the widgets once; there is no skipRefresh", function()
    local NS, _, _, runs = probedPanel()
    NS.addon.Settings.Helpers.Set("notify.delay", 1, { skipRefresh = true })
    assertEqual(runs.n, 1, "the option is not read")
    NS.addon.Settings.Helpers.Set("notify.delay", 2)
    assertEqual(runs.n, 2)
end)

-- RE-PINNED AT ADOPTION (Adoption notes: skip flags stay in the host, and this host's are gone).
-- The profile rows are still reset wholesale and reconciled ONCE by the OnProfileReset handler, not
-- once per row. The sessionOnly sweep after it writes through the seam, whose announce refreshes
-- once per session row: two extra refreshes, bounded by the session rows, not the schema.
test("settings: RestoreAllDefaults refreshes once, plus once per session-only row", function()
    local NS, _, _, runs = probedPanel()
    local session = 0
    for _, def in ipairs(NS.addon.Settings.Schema) do
        if def.sessionOnly then session = session + 1 end
    end
    assertEqual(session, 2, "the console and test mode")
    NS.addon.Settings.Helpers.RestoreAllDefaults()
    assertEqual(runs.n, 1 + session, "one reconcile for the profile, one per session row")
end)

-- ---------------------------------------------------------------------------
-- The reset confirmation popup
-- ---------------------------------------------------------------------------

test("settings: EnsureResetPopup is idempotent", function()
    local NS, env = T.bootAddon()
    NS.addon.Settings.EnsureResetPopup()
    local first = env.StaticPopupDialogs["WHATGROUP_RESET_ALL"]
    NS.addon.Settings.EnsureResetPopup()
    assertEqual(env.StaticPopupDialogs["WHATGROUP_RESET_ALL"], first)
end)

test("settings: the reset dialog is a blocking, escapable confirmation", function()
    local NS, env = T.bootAddon()
    NS.addon.Settings.EnsureResetPopup()
    local d = env.StaticPopupDialogs["WHATGROUP_RESET_ALL"]
    assertEqual(d.timeout, 0, "an irreversible action must not time out into a default")
    assertTrue(d.hideOnEscape)
    assertTrue(d.whileDead)
    assertEqual(d.button1, "Yes")
    assertEqual(d.button2, "No")
    assertEqual(type(d.OnAccept), "function")
end)

test("settings: accepting the reset dialog acknowledges in chat", function()
    local NS, env, mock = T.bootAddon()
    NS.addon.Settings.EnsureResetPopup()
    env.StaticPopupDialogs["WHATGROUP_RESET_ALL"].OnAccept()
    assertTrue(mock.prints[#mock.prints]:find("reset to defaults", 1, true) ~= nil)
end)

-- ---------------------------------------------------------------------------
-- The page/tab partition (options-ui-§13)
-- ---------------------------------------------------------------------------

--- The page's tabs, in the order the strip draws them, and how many controls each holds.
--- STATED HERE rather than derived from the schema the assertion reads, so a row that drifts
--- into another tab is a NAMED failure rather than a shorter list that still agrees with itself.
---
--- One page, so one entry. WhatGroup registers a single settings sub-page ("general"); every row
--- carries `section` for `/wg list` and `group` for the tab, and no row is hidden.
local PARTITION = {
    -- Appearance: the eight skip-render skin rows the library's Skin tab draws (skinning-§3);
    -- the eighth, skin.outline, is LibKa0s v1.82.0's Font outline (WG-01 of the skin fonts run).
    -- Window: the library's three fade rows and Tool window scale (LibKa0s#98, #167, O.FadeRows), after the addon's own tab and
    -- before Skin (standard v2.133.0).
    general = { { "Master controls", 8 }, { "Notifications", 13 }, { "Window", 4 }, { "Appearance", 8 } },
}

test("settings: the page's tabs are the designed ones, in order, at the designed size",
function()
    -- red under: moving a row to another tab, reordering a group, splitting a group's run (which
    -- RenderTabbedSchema would draw as a second tab of the same name), or adding a row without
    -- deciding which tab it belongs on.
    local NS = T.newAddon()
    for _, expected in pairs(PARTITION) do
        local order, counts, seen = {}, {}, {}
        for _, row in ipairs(NS.addon.Settings.Schema) do
            local g = row.group or "?"
            if not seen[g] then
                seen[g] = true
                order[#order + 1] = g
            end
            counts[g] = (counts[g] or 0) + 1
        end

        local wantNames = {}
        for i, pair in ipairs(expected) do wantNames[i] = pair[1] end
        assertEqual(table.concat(order, " | "), table.concat(wantNames, " | "), "tab order")
        for _, pair in ipairs(expected) do
            assertEqual(counts[pair[1]], pair[2], pair[1] .. ": control count")
        end
    end
end)

test("settings: no tab holds fewer than two controls", function()
    -- A tab over one control is a click that reveals a single checkbox. Nothing is exempt here:
    -- every tab on this page is schema rows all the way down, and the one bespoke control the page
    -- still draws (the Test button) sits on Chat, which carries nine rows of its own.
    -- red under: a tab losing rows until one is left, or a new one-row group.
    local NS = T.newAddon()
    local counts = {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        counts[row.group] = (counts[row.group] or 0) + 1
    end
    for group, n in pairs(counts) do
        assertTrue(n >= 2, group .. " holds only " .. n)
    end
end)

test("settings: every row's group is one of the designed tabs", function()
    -- The partition case above pins the counts; this one pins the NAMES, so a typo'd group on a
    -- new row reads as "Notificatons is not a tab" rather than as a count that happens to still add up.
    local NS = T.newAddon()
    local known = { ["Master controls"] = true, Notifications = true, Window = true, Appearance = true }
    for _, row in ipairs(NS.addon.Settings.Schema) do
        assertTrue(known[row.group] == true, row.path .. " is filed under " .. tostring(row.group))
    end
end)

-- ---------------------------------------------------------------------------
-- The popup's promoted size (frame.width / frame.height)
-- ---------------------------------------------------------------------------

test("settings: the popup size defaults are the literals they replaced", function()
    -- modules/Frame.lua's FRAME_WIDTH / FRAME_HEIGHT were 420 and 260. A default that is not the
    -- number it replaced would silently resize every existing install's popup. The one move made on
    -- purpose: the height is 280 since the Role row (WhatGroup#1) added one 18px row, rounded up to
    -- the slider's step of 10 so the default stays a value the slider can reach.
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(d.profile.frame.width, 420)
    assertEqual(d.profile.frame.height, 280)
    assertEqual(NS.C.frame.width, 420, "and the value itself lives in defaults/Profile.lua")
    assertEqual(NS.C.frame.height, 280)
end)

test("settings: the size sliders cannot travel outside the frame's own clamp", function()
    -- The clamp lives in modules/Frame.lua because SavedVariables and `/wg set` both bypass the
    -- slider. The slider's bounds must agree with it, or dragging to either end would produce a
    -- value the popup then silently corrects.
    local NS = T.newAddon()
    local H = NS.addon.Settings.Helpers
    local w, h = H.FindSchema("frame.width"), H.FindSchema("frame.height")
    assertEqual(w.min, 320); assertEqual(w.max, 700); assertEqual(w.step, 10)
    assertEqual(h.min, 200); assertEqual(h.max, 520); assertEqual(h.step, 10)
end)

test("settings: the size tooltips name no number but the row's own default", function()
    -- The Height tooltip once said "The default 260" after the default had moved to 280, so for a while
    -- neither named a figure. options-ui-§32 asks for the default (D-3 of docs/settings/2026-12-30/),
    -- so the one figure allowed is read back from the row and cannot drift again.
    -- red under: a default moved without its tooltip, or a second figure in the prose.
    local NS = T.newAddon()
    local H = NS.addon.Settings.Helpers
    for _, path in ipairs({ "frame.width", "frame.height" }) do
        local row = H.FindSchema(path)
        local rest, n = row.tooltip:gsub(" Default: " .. row.default .. " px%.", "")
        assertEqual(n, 1, path .. " tooltip states its default once: " .. row.tooltip)
        assertTrue(not rest:find("%d"), path .. " tooltip states another number: " .. rest)
    end
end)

-- ---------------------------------------------------------------------------
-- The Master controls tab (options-ui-§15)
-- ---------------------------------------------------------------------------

--- The canonical block, in canonical order, as it applies to THIS addon. WhatGroup is not
--- frameless — modules/Frame.lua's popup is SetMovable(true) — so it is entitled to every row,
--- and the two resets are the closing button pair rather than schema rows.
-- The canonical set gained an EIGHTH row at LibKa0s v1.39.0 (compose minor 7): `Minimap button`,
-- which opens the fourth line with Test mode beside it (options-ui-§15, launcher-§3). It is the
-- one row of the block stored OUTSIDE db.profile.
local MASTER = { "enabled", "visibility", "scale", "alpha", "locked", "state.debugConsole",
                 "global.minimap.shown", "state.testMode" }

test("settings: the Master controls block is the FIRST group, in canonical order", function()
    -- The whole point of the composer is that eleven addons cannot drift into eleven orders, so the
    -- assertion is the LIST, not a count.
    -- red under: splicing the block anywhere but the head, reordering a row, adding a row the
    -- addon is not entitled to, or renaming the group (which also detaches the afterGroup hook).
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    for i, path in ipairs(MASTER) do
        assertEqual(S[i].path, path, "row #" .. i)
        assertEqual(S[i].group, "Master controls", path .. " group")
    end
    assertTrue(S[#MASTER + 1].group ~= "Master controls",
        "and the block ends there — nothing else is filed under it")
end)

test("settings: the Master controls rows are the COMPOSER's, not hand-written", function()
    -- options-ui-§15 makes this the library's row set. A hand-written copy would pass the order
    -- case above and still drift the moment the canonical set changes, so the source file is what
    -- is asserted: settings/Schema.lua must not declare one of these paths itself.
    -- red under: pasting the block back into settings/Schema.lua as `add{}` calls.
    local src = readFile("settings/Schema.lua")
    for _, path in ipairs(MASTER) do
        assertNil(src:match('path%s*=%s*"' .. path:gsub("%.", "%%.") .. '"'),
            path .. " is declared by hand in settings/Schema.lua")
    end
    assertTrue(readFile("settings/Panel.lua"):find("MasterControls", 1, true) ~= nil,
        "the composer is what emits them")
end)

test("settings: Enable names the addon, and visibility is a four-value dropdown", function()
    -- The two rows options-ui-§15 is most specific about: the label carries the addon's name, and
    -- visibility is an enum because a boolean can only ever answer two of the four.
    local NS = T.newAddon()
    local H = NS.addon.Settings.Helpers
    assertEqual(H.FindSchema("enabled").label, "Enable WhatGroup")
    local v = H.FindSchema("visibility")
    assertEqual(v.type, "string")
    assertEqual(v.default, "always")
    local n = 0
    for _ in pairs(v.values) do n = n + 1 end
    assertEqual(n, 4, "always / inCombat / outOfCombat / never")
    assertEqual(table.concat(v.sorting, ","), "always,inCombat,outOfCombat,never")
end)

test("settings: Enable names the FOLDER this addon loaded from, not a hand-typed copy of it",
function()
    -- options-ui-§15 gives the composer the addon's name so the label can carry it, and the only
    -- string in the process that is actually the addon's name is `addonName` — the first vararg
    -- every TOC-loaded file gets, which is the FOLDER and therefore tracks a rename or a second
    -- copy dropped in beside the first. settings/Panel.lua binds it at :14 like every other file
    -- in the repo and used to hand the composer a literal instead, which reads correctly right up
    -- until the folder is not called WhatGroup and then quietly names the wrong addon on a control
    -- whose whole job is to say which addon you are turning off. Same class of bug as the inline
    -- C_AddOns ladders core/EnvSetup.lua was extracted to end (tests/test_envsetup.lua).
    --
    -- red under: settings/Panel.lua passing "WhatGroup" rather than its own :14 upvalue.
    local NS = T.newAddon{ addonName = "WhatGroup_PTR" }
    assertEqual(NS.addon.Settings.Helpers.FindSchema("enabled").label, "Enable WhatGroup_PTR")
end)

test("settings: the master rows keep this addon's own shipped defaults", function()
    -- `defaults` is passed to the composer precisely so the composer does not decide what is
    -- stored. defaults/Profile.lua is still the one place any of them is written down.
    -- red under: dropping the `defaults` table from the MasterControls call.
    local NS = T.newAddon()
    local d = NS.addon.Settings.BuildDefaults()
    assertEqual(d.profile.enabled,    NS.C.enabled)
    assertEqual(d.profile.visibility, NS.C.visibility)
    assertEqual(d.profile.scale,      NS.C.scale)
    assertEqual(d.profile.alpha,      NS.C.alpha)
    assertEqual(d.profile.locked,     NS.C.locked)
end)

test("settings: the debug console is a SESSION-ONLY row that never reaches db.profile (WG-12)",
function()
    -- It is a schema row now (options-ui-§15) instead of a bespoke SessionCheckbox, and the
    -- invariant it had as a hand-drawn control is unchanged: writing it moves a WINDOW, not a
    -- saved setting.
    -- red under: dropping `sessionOnly` from the row, or the SESSION intercept in
    -- settings/Schema.lua falling through to Resolve.
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    local row = H.FindSchema("state.debugConsole")
    assertTrue(row ~= nil, "the console is declared")
    assertTrue(row.sessionOnly, "and declared session-only")

    H.Set("state.debugConsole", true)
    assertTrue(NS.DebugLog:IsShown(), "the window opened")
    assertEqual(H.Get("state.debugConsole"), true, "and reads back through the window")
    assertNil(NS.addon.db.profile.state, "nothing was written to the profile")
    assertFalse(NS.State.debug, "and logging itself is untouched")

    H.Set("state.debugConsole", false)
    assertFalse(NS.DebugLog:IsShown())
end)

test("settings: a global reset closes the console a profile reset cannot reach (options-ui-§12)",
function()
    -- A session-only row's storage is its own set(), so db:ResetProfile() cannot touch it and it
    -- would otherwise outlive a reset that took everything around it.
    -- red under: dropping the sessionOnly sweep from RestoreAllDefaults.
    local NS = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    H.Set("state.debugConsole", true)
    H.RestoreAllDefaults()
    assertFalse(NS.DebugLog:IsShown(), "the console was swept back to its default")
end)

-- ---------------------------------------------------------------------------
-- The rules that hold for every row on every page (options-ui-§13, options-ui-§17)
-- ---------------------------------------------------------------------------

test("settings: every row on every page carries a `group`", function()
    -- A page whose rows declare none cannot draw a strip: the library reports it and renders the
    -- page untabbed (anti-pattern #69). Walked through the descriptor's own `allRows`, which is
    -- what the library reads, rather than through Settings.Schema directly.
    -- red under: adding a row without deciding which tab it belongs on.
    local NS = T.newAddon()
    local rows = NS.addon.Settings.Helpers.allRows and NS.addon.Settings.Helpers.allRows()
        or NS.addon.Settings.Schema
    assertTrue(#rows > 0, "there are rows to check")
    for _, row in ipairs(rows) do
        assertEqual(type(row.group), "string", tostring(row.path) .. " carries no group")
        assertTrue(#row.group > 0, tostring(row.path) .. " carries an empty group")
    end
end)

test("settings: every color row is followed by its class-color companion, and none is disabled",
function()
    -- WhatGroup declares no color row today — the schema is bool, number and one enum — so this
    -- is a GUARD rather than a measurement, and it is the loop that will catch the first one added
    -- without its companion (options-ui-§17). `disabledIf` on a swatch is forbidden outright: the
    -- swatch is still read for its ALPHA under class color, so graying it would say something
    -- untrue.
    -- red under: adding a `type = "color"` row with no `useClassColor*` bool after it, or putting
    -- `disabledIf` on one.
    local NS = T.newAddon()
    local S = NS.addon.Settings.Schema
    for i, row in ipairs(S) do
        if row.type == "color" then
            assertNil(row.disabledIf, row.path .. " must never carry disabledIf")
            assertTrue(row.startsLine == true,
                row.path .. " must start its line so the pair cannot be split")
            local next_ = S[i + 1]
            assertTrue(next_ ~= nil and next_.type == "bool"
                and next_.path:find("useClassColor") ~= nil,
                row.path .. " has no class-color companion beside it")
            assertTrue(next_.classColorSource == "player" or next_.classColorSource == "unit",
                row.path .. "'s companion does not declare whose class it means")
        end
    end
end)

-- ---------------------------------------------------------------------------
-- notify.showRole (WhatGroup#1)
-- ---------------------------------------------------------------------------

test("settings: notify.showRole is a Notifications > Chat summary bool row, default on", function()
    local NS = T.newAddon()
    local row = NS.addon.Settings.Helpers.FindSchema("notify.showRole")
    assertTrue(row ~= nil, "the row exists")
    assertEqual(row.type, "bool")
    assertEqual(row.group, "Notifications")
    assertEqual(row.subgroup, "Chat summary")
    assertEqual(row.label, "Role")
    assertEqual(row.default, true)
    assertEqual(NS.C.notify.showRole, true, "the value lives in defaults/Profile.lua")
    assertEqual(NS.addon.Settings.BuildDefaults().profile.notify.showRole, true)
end)

-- D-1 of docs/settings/2026-12-30/. The value reaching the chat line is tests/test_notify.lua's.
-- red under: the row or its default missing, a default other than on, or no `/wg set` for it.
test("settings: notify.showGroup is a Chat summary bool row, default on, and /wg set reaches it", function()
    local NS = T.newAddon()
    local H = NS.addon.Settings.Helpers
    local row = H.FindSchema("notify.showGroup")
    assertTrue(row ~= nil, "the row exists")
    assertEqual(row.type, "bool")
    assertEqual(row.group, "Notifications")
    assertEqual(row.subgroup, "Chat summary")
    assertEqual(row.label, "Group")
    assertEqual(row.default, true)
    assertEqual(NS.addon.Settings.BuildDefaults().profile.notify.showGroup, true)
    local on = T.enableAddon()
    on.addon:OnSlashCommand("set notify.showGroup off")
    assertEqual(on.addon.db.profile.notify.showGroup, false, "the verb stores it")
    on.addon:OnSlashCommand("set notify.showGroup maybe")
    assertEqual(on.addon.db.profile.notify.showGroup, false, "and a word that is no boolean does not")
end)

test("settings: the Role label string is in the locale", function()
    local NS = T.newAddon()
    assertEqual(rawget(NS.L, "Role:"), "Role:")
end)

-- ---------------------------------------------------------------------------
-- The settings-layout guard (item 020, WG-LY)
-- ---------------------------------------------------------------------------

--- Every stored setting the schema declares, as path -> "type|default|min|max|step|section",
--- PINNED from the schema as it stood before item 020's layout pass (move, regroup and relabel
--- only). A layout change may move a row to another tab, subsection or line and may reword its
--- label or tooltip; it may not touch what is stored, its default, its range or `/wg list`'s
--- grouping. Sorted by path, so a reordered declaration still agrees and a changed key does not.
local STORED_SETTINGS = {
    "alpha = number|1|0|1|0.05|general|false",
    "enabled = bool|true|nil|nil|nil|general|false",
    "frame.autoShow = bool|true|nil|nil|nil|frame|false",
    "frame.height = number|280|200|520|10|frame|false",
    "frame.width = number|420|320|700|10|frame|false",
    "global.minimap.shown = bool|true|nil|nil|nil|general|false",
    "locked = bool|false|nil|nil|nil|general|false",
    "notify.delay = number|0|0|10|0.5|notify|false",
    "notify.enabled = bool|true|nil|nil|nil|notify|false",
    "notify.showClickLink = bool|true|nil|nil|nil|notify|false",
    -- D-1 of docs/settings/2026-12-30/: the Group line's checkbox, added after item 020's pass.
    "notify.showGroup = bool|true|nil|nil|nil|notify|false",
    "notify.showInstance = bool|true|nil|nil|nil|notify|false",
    "notify.showLeader = bool|true|nil|nil|nil|notify|false",
    "notify.showPlaystyle = bool|true|nil|nil|nil|notify|false",
    "notify.showRole = bool|true|nil|nil|nil|notify|false",
    "notify.showTeleport = bool|true|nil|nil|nil|notify|false",
    "notify.showType = bool|true|nil|nil|nil|notify|false",
    "scale = number|1|0.5|2|0.05|general|false",
    -- WG-01 (the skinning rollout): the seven skin keys, added after item 020's pass, and
    -- skin.outline (WG-01 of the skin fonts run, LibKa0s v1.82.0).
    "skin.font = string||nil|nil|nil|skin|false",
    "skin.ignoreFonts = bool|false|nil|nil|nil|skin|false",
    "skin.ignorePanel = bool|true|nil|nil|nil|skin|false",
    "skin.outline = string|hud|nil|nil|nil|skin|false",
    "skin.pickerSeen = bool|false|nil|nil|nil|skin|false",
    "skin.skin = string|ka0s|nil|nil|nil|skin|false",
    "skin.source = string|ka0s|nil|nil|nil|skin|false",
    "skin.texture = string||nil|nil|nil|skin|false",
    "state.debugConsole = bool|false|nil|nil|nil|general|true",
    "state.testMode = bool|false|nil|nil|nil|general|true",
    "visibility = string|always|nil|nil|nil|general|false",
    -- The window fade (LibKa0s#98, FF-2 of the 2026-12-15 fade run): General > Window.
    "window.fade = bool|true|nil|nil|nil|window|false",
    "window.fadeIn = number|0.2|0|1|0.05|window|false",
    "window.fadeOut = number|0.2|0|1|0.05|window|false",
    -- Tool window scale (LibKa0s#167, RV-WG of the 2026-12-28 issue batch), the same tab.
    "window.toolScale = number|1|0.5|2|0.05|window|false",
}

local function storedSettings(NS)
    local out = {}
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.path then
            out[#out + 1] = row.path .. " = " .. table.concat({
                tostring(row.type), tostring(row.default), tostring(row.min), tostring(row.max),
                tostring(row.step), tostring(row.section), tostring(row.sessionOnly and true or false),
            }, "|")
        end
    end
    table.sort(out)
    return out
end

test("settings: the layout pass moved no key, default, range or section (item 020)", function()
    -- red under: renaming a stored path, changing a default or a slider's range, moving a row to
    -- another `/wg list` section, or adding or dropping a setting.
    local NS = T.newAddon()
    local got = storedSettings(NS)
    assertEqual(table.concat(got, "\n"), table.concat(STORED_SETTINGS, "\n"),
        "the set of stored settings and their defaults")
end)
