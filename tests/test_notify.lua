-- tests/test_notify.lua — the delayed join-notify pipeline
-- (WhatGroup:_TryFireJoinNotify / WipeCapture) and the chat summary
-- ShowNotification renders from it.
--
-- This whole surface was previously invisible to the harness: the AceTimer
-- mock was a no-op, so the delay, the supersede check and CancelTimer all
-- did nothing observable and a broken debounce passed. `mock.__fireTimers()`
-- now advances the timer queue and returns how many callbacks actually ran,
-- which is what makes "the canceled notify did NOT fire" an assertion rather
-- than an assumption.
local T = _G.WHATGROUP_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
    T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

-- A capture shaped like the ones CaptureGroupInfo produces.
local function pending(overrides)
    local i = {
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
    for k, v in pairs(overrides or {}) do i[k] = v end
    return i
end

-- Every chat line printed since `mark`, joined — handy for "did the summary
-- include an Instance row" style assertions.
local function linesSince(mock, mark)
    local out = {}
    for i = mark + 1, #mock.prints do out[#out + 1] = mock.prints[i] end
    return out
end

local function anyLine(lines, fragment)
    for _, l in ipairs(lines) do
        if l:find(fragment, 1, true) then return true end
    end
    return false
end

-- ---------------------------------------------------------------------------
-- _TryFireJoinNotify — scheduling gates
-- ---------------------------------------------------------------------------

test("notify: no pendingInfo schedules no timer", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon:_TryFireJoinNotify("test")
    assertEqual(#mock.__timers, 0)
end)

test("notify: out of a group schedules no timer even with pendingInfo", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = false
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    assertEqual(#mock.__timers, 0)
end)

test("notify: in a group with pendingInfo schedules exactly one timer", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    assertEqual(#mock.__timers, 1)
    assertTrue(NS.addon.notifyTimer ~= nil, "the handle is stashed for cancellation")
end)

test("notify: the scheduled delay comes from notify.delay", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.delay", 4.5)
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    assertEqual(mock.__timers[1].timer.delay, 4.5)
end)

test("notify: firing the timer prints the summary and clears the handle", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:_TryFireJoinNotify("test")
    assertEqual(#mock.prints, mark, "nothing is printed until the timer fires")
    assertEqual(mock.__fireTimers(), 1)
    assertTrue(anyLine(linesSince(mock, mark), "You have joined a group!"),
        "the summary lands once the delay elapses")
    assertNil(NS.addon.notifyTimer, "the handle is released inside the callback")
end)

-- ---------------------------------------------------------------------------
-- Double-fire protection (notifiedFor) — the reason both the ROSTER and the
-- inviteaccepted path can call this without printing the summary twice.
-- ---------------------------------------------------------------------------

test("notify: a second call for the SAME pendingInfo schedules nothing more", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("ROSTER transition")
    NS.addon:_TryFireJoinNotify("inviteaccepted")
    assertEqual(#mock.__timers, 1, "notifiedFor gates the duplicate")
end)

test("notify: both event paths together fire the summary exactly once", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:_TryFireJoinNotify("ROSTER transition")
    NS.addon:_TryFireJoinNotify("inviteaccepted")
    assertEqual(mock.__fireTimers(), 1)
    local joined = 0
    for _, l in ipairs(linesSince(mock, mark)) do
        if l:find("You have joined a group!", 1, true) then joined = joined + 1 end
    end
    assertEqual(joined, 1, "exactly one join summary across both paths")
end)

test("notify: a NEW pendingInfo is eligible to fire again", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("first")
    mock.__fireTimers()
    NS.addon.pendingInfo = pending({ title = "Second Group" })
    NS.addon:_TryFireJoinNotify("second")
    assertEqual(#mock.__timers, 1, "a different capture identity re-arms")
end)

-- ---------------------------------------------------------------------------
-- Supersede + cancellation
-- ---------------------------------------------------------------------------

test("notify: a re-fire cancels the in-flight timer so two can't race", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("first")
    local firstHandle = mock.__timers[1].timer
    -- A fresh capture arrives before the first delay elapsed.
    NS.addon.pendingInfo = pending({ title = "Replacement" })
    NS.addon:_TryFireJoinNotify("second")
    assertTrue(firstHandle.cancelled, "the superseded timer is canceled, not left running")
    assertEqual(mock.__fireTimers(), 1, "only the surviving timer fires")
end)

test("notify: a callback whose pendingInfo was replaced mid-flight prints nothing", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    -- Swap the capture WITHOUT going through _TryFireJoinNotify (i.e. the
    -- timer handle is still live), so only the in-callback identity check can
    -- catch it. This is the guard that stops a stale group's summary printing.
    NS.addon.pendingInfo = pending({ title = "Different Group" })
    local mark = #mock.prints
    mock.__fireTimers()
    assertFalse(anyLine(linesSince(mock, mark), "You have joined a group!"),
        "the superseded callback bails on the identity check")
end)

test("notify: WipeCapture cancels an in-flight notify so it never fires", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    local mark = #mock.prints
    NS.addon:WipeCapture()
    assertEqual(mock.__fireTimers(), 0, "the canceled handle is skipped entirely")
    assertFalse(anyLine(linesSince(mock, mark), "You have joined a group!"))
    assertNil(NS.addon.notifyTimer)
end)

test("notify: WipeCapture clears pendingInfo", function()
    local NS = T.bootAddon()
    NS.addon.pendingInfo = pending()
    NS.addon:WipeCapture()
    assertNil(NS.addon.pendingInfo)
end)

test("notify: WipeCapture re-arms a later capture (notifiedFor is cleared)", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("first")
    mock.__fireTimers()
    NS.addon:WipeCapture()
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("second")
    assertEqual(#mock.__timers, 1)
end)

test("notify: the master-switch off-flip wipes an in-flight capture (Schema onChange)", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    NS.addon.Settings.Helpers.Set("enabled", false)
    assertNil(NS.addon.pendingInfo, "disabling drops the capture")
    assertEqual(mock.__fireTimers(), 0, "and cancels its scheduled notify")
end)

-- ---------------------------------------------------------------------------
-- autoShow — the popup half of the callback
-- ---------------------------------------------------------------------------

test("notify: autoShow on opens the popup when the timer fires", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    mock.__fireTimers()
    assertTrue(mock.frames["WhatGroupFrame"] ~= nil, "the popup was built")
    assertTrue(mock.frames["WhatGroupFrame"]:IsShown(), "and shown")
end)

test("notify: autoShow off prints the summary but never builds the popup", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("frame.autoShow", false)
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:_TryFireJoinNotify("test")
    mock.__fireTimers()
    assertTrue(anyLine(linesSince(mock, mark), "You have joined a group!"),
        "chat summary still prints")
    assertNil(mock.frames["WhatGroupFrame"], "no popup is created")
end)

test("notify: autoShow is read when the timer FIRES, not when it is scheduled", function()
    local NS, _, mock = T.bootAddon()
    mock.inGroup = true
    NS.addon.pendingInfo = pending()
    NS.addon:_TryFireJoinNotify("test")
    -- autoShow is a decision about what to do at fire time, so the value that
    -- counts is the one standing when the callback runs. `delay` is different
    -- and stays at schedule time: it is the timer's own argument, and there is
    -- no later moment at which it could be read.
    NS.addon.Settings.Helpers.Set("frame.autoShow", false)
    mock.__fireTimers()
    assertNil(mock.frames["WhatGroupFrame"],
        "the popup obeys the setting as it stands when the timer fires")
end)

-- ---------------------------------------------------------------------------
-- ShowNotification — per-row gating from db.profile.notify
-- ---------------------------------------------------------------------------

test("notify: notify.enabled off prints nothing at all", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.enabled", false)
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertEqual(#mock.prints, mark)
end)

test("notify: no pendingInfo prints nothing", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = nil
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertEqual(#mock.prints, mark)
end)

test("notify: the default summary carries every row", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    for _, frag in ipairs({ "You have joined a group!", "Group:", "Instance:",
                            "Type:", "Leader:", "Playstyle:", "Teleport:",
                            "[Click here to view details]" }) do
        assertTrue(anyLine(lines, frag), "summary carries " .. frag)
    end
end)

-- The Group line has its own checkbox since D-1 of docs/settings/2026-12-30/; until then it was the one
-- line with none.
-- red under: a default that prints anything but the summary as it was before the checkbox, so the
-- labels are pinned in print order; or the Group line moved below another.
test("notify: the default summary prints its lines in order, Group first", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ role = "HEALER" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    local want = { "You have joined a group!", "Group:", "Instance:", "Type:", "Leader:", "Role:",
                   "Playstyle:", "Teleport:", "[Click here to view details]" }
    assertEqual(#lines, #want, "one print per line")
    for i, frag in ipairs(want) do
        assertTrue(lines[i]:find(frag, 1, true) ~= nil, "line " .. i .. " is " .. frag)
    end
    assertTrue(lines[2]:find("Stonevault Speedrun", 1, true) ~= nil, "the Group line is the title")
end)

test("notify: a listing with no title prints Unknown on the Group line", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    NS.addon.pendingInfo.title = nil
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local group = linesSince(mock, mark)[2]
    assertTrue(group:find("Group:", 1, true) ~= nil and group:find("Unknown", 1, true) ~= nil, group)
end)

-- red under: the Group line printed outside NOTIFY_ROWS again, behind no toggle.
test("notify: with every toggle off only the headline prints", function()
    local NS, _, mock = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    for _, path in ipairs({ "notify.showGroup", "notify.showInstance", "notify.showType",
                            "notify.showLeader", "notify.showRole", "notify.showPlaystyle",
                            "notify.showTeleport", "notify.showClickLink" }) do
        H.Set(path, false)
    end
    NS.addon.pendingInfo = pending({ role = "HEALER" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertEqual(#lines, 1, "only the headline remains")
    assertTrue(anyLine(lines, "You have joined a group!"))
end)

-- One case per toggle: flipping it off removes exactly that row. The Group label is matched with its
-- color code, because the details link's own target spells `WhatGroup:`.
local ROWS = {
    { path = "notify.showGroup",     frag = "Group:", match = "|cffFFD700Group:" },
    { path = "notify.showInstance",  frag = "Instance:" },
    { path = "notify.showType",      frag = "Type:" },
    { path = "notify.showLeader",    frag = "Leader:" },
    { path = "notify.showPlaystyle", frag = "Playstyle:" },
    { path = "notify.showTeleport",  frag = "Teleport:" },
    { path = "notify.showClickLink", frag = "[Click here to view details]" },
}

for _, row in ipairs(ROWS) do
    test("notify: " .. row.path .. " off drops the " .. row.frag .. " row", function()
        local NS, _, mock = T.bootAddon()
        NS.addon.Settings.Helpers.Set(row.path, false)
        NS.addon.pendingInfo = pending()
        local mark = #mock.prints
        NS.addon:ShowNotification()
        assertFalse(anyLine(linesSince(mock, mark), row.match or row.frag))
    end)

    test("notify: " .. row.path .. " on keeps the " .. row.frag .. " row", function()
        local NS, _, mock = T.bootAddon()
        NS.addon.Settings.Helpers.Set(row.path, true)
        NS.addon.pendingInfo = pending()
        local mark = #mock.prints
        NS.addon:ShowNotification()
        assertTrue(anyLine(linesSince(mock, mark), row.match or row.frag))
    end)
end

-- ---------------------------------------------------------------------------
-- ShowNotification — row CONTENT
-- ---------------------------------------------------------------------------

test("notify: the Instance row falls back to Unknown when fullName is empty", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ fullName = "" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "Unknown"))
end)

test("notify: the Type row prefers shortName over the derived label", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ shortName = "M+" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "M+"))
end)

test("notify: the Type row derives the label when shortName is empty", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ shortName = "", isMythicPlus = true })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "Mythic+"))
end)

test("notify: the Playstyle row is skipped when the label resolves empty", function()
    local NS, _, mock = T.bootAddon()
    -- playstyleString empty AND generalPlaystyle = None (0) → no label at all,
    -- so the row must be omitted rather than printed blank.
    NS.addon.pendingInfo = pending({ playstyleString = "", generalPlaystyle = 0 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertFalse(anyLine(linesSince(mock, mark), "Playstyle:"))
end)

test("notify: the Teleport row is skipped when the map has no teleport spell", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ mapID = 999999, activityID = 888888 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertFalse(anyLine(linesSince(mock, mark), "Teleport:"))
end)

test("notify: an unlearned teleport is tagged '(not learned)'", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770001] = 424242    -- never marked known in the mock
    NS.addon.pendingInfo = pending({ mapID = 770001 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "(not learned)"))
end)

test("notify: a learned teleport carries no '(not learned)' tag", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770002] = 424243
    mock.knownSpells[424243] = true
    NS.addon.pendingInfo = pending({ mapID = 770002 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertTrue(anyLine(lines, "Teleport:"))
    assertFalse(anyLine(lines, "(not learned)"))
end)

test("notify: a teleport on cooldown is tagged '(on cooldown)'", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770003] = 424244
    mock.knownSpells[424244] = true
    mock.spellCooldowns[424244] =
        { startTime = mock.now - 60, duration = 28800, isEnabled = true, modRate = 1 }
    NS.addon.pendingInfo = pending({ mapID = 770003 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertTrue(anyLine(lines, "(on cooldown)"))
    assertFalse(anyLine(lines, "(not learned)"), "they own it — only the popup's note differs")
end)

-- The chat line is a one-shot snapshot with no way to refresh itself, so it deliberately carries
-- NO time remaining: a figure printed once would be wrong within a second and stay wrong in the
-- player's scrollback. The popup is where the countdown lives.
test("notify: the cooldown tag carries no countdown to go stale", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770004] = 424245
    mock.knownSpells[424245] = true
    mock.spellCooldowns[424245] =
        { startTime = mock.now - 60, duration = 28800, isEnabled = true, modRate = 1 }
    NS.addon.pendingInfo = pending({ mapID = 770004 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local teleportLine
    for _, l in ipairs(linesSince(mock, mark)) do
        if l:find("Teleport:", 1, true) then teleportLine = l end
    end
    assertTrue(teleportLine ~= nil, "the teleport row printed")
    assertNil(teleportLine:match("%d+h %d+m"),
        "no '7h 58m 12s' in a line that never updates: " .. teleportLine)
end)

-- A secret cooldown (WG-01): a join in combat may read the teleport's startTime and duration as
-- secret values. The row must print in full, tagged from the plain isActive flag, and the popup
-- must still be asked for: a raise here used to abort ShowNotification before ShowFrame.
test("notify: a secret active cooldown still prints the Teleport row tagged '(on cooldown)'", function()
    -- red under: the unguarded compare in GetSpellCooldownRemaining (the notice aborts mid-print)
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local NS, _, mock = T.bootAddon()
        NS.TeleportSpells[770007] = 424248
        mock.knownSpells[424248] = true
        mock.secretCooldown(424248, mock.now - 60, 28800, true)
        NS.addon.pendingInfo = pending({ mapID = 770007 })
        local mark = #mock.prints
        NS.addon:ShowNotification()
        local lines = linesSince(mock, mark)
        assertTrue(anyLine(lines, "Teleport:"))
        assertTrue(anyLine(lines, "(on cooldown)"))
    end)
    restore()
    if not ok then error(err, 0) end
end)

test("notify: a secret inactive cooldown omits the tag", function()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local NS, _, mock = T.bootAddon()
        NS.TeleportSpells[770008] = 424249
        mock.knownSpells[424249] = true
        mock.secretCooldown(424249, 0, 0, false)
        NS.addon.pendingInfo = pending({ mapID = 770008 })
        local mark = #mock.prints
        NS.addon:ShowNotification()
        local lines = linesSince(mock, mark)
        assertTrue(anyLine(lines, "Teleport:"))
        assertFalse(anyLine(lines, "(on cooldown)"))
    end)
    restore()
    if not ok then error(err, 0) end
end)

test("notify: an unlearned teleport outranks a cooldown in chat too", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770005] = 424246    -- never marked known
    mock.spellCooldowns[424246] =
        { startTime = mock.now - 60, duration = 28800, isEnabled = true, modRate = 1 }
    NS.addon.pendingInfo = pending({ mapID = 770005 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertTrue(anyLine(lines, "(not learned)"))
    assertFalse(anyLine(lines, "(on cooldown)"))
end)

test("notify: a ready teleport carries neither tag", function()
    local NS, _, mock = T.bootAddon()
    NS.TeleportSpells[770006] = 424247
    mock.knownSpells[424247] = true
    NS.addon.pendingInfo = pending({ mapID = 770006 })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertTrue(anyLine(lines, "Teleport:"))
    assertFalse(anyLine(lines, "(on cooldown)"))
    assertFalse(anyLine(lines, "(not learned)"))
end)

test("notify: every summary line carries the shared [WG] prefix", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:ShowNotification()
    for _, line in ipairs(linesSince(mock, mark)) do
        assertTrue(line:find(NS.PREFIX, 1, true) ~= nil,
            "line must carry the prefix: " .. line)
    end
end)

-- The same path with the kit's own secret simulator (client-quirks' secret values; TS-5 of
-- docs/test-sim/2026-12-09/). A plain table stands in for a secret only as far as `..`; a Kit.secret
-- wrapper also traps indexing, arithmetic and `==` between wrappers, so the join's chat summary and
-- the popup it opens, with debug logging on, are pinned against every operation a refactor might
-- reach for on the title. A characterization of existing behavior, so it passed on arrival.
-- red under: the Group line built as `.. info.title` at the call site, or the popup's shown-line
-- formatting the title itself (both raise "secret value" here).
test("notify: a Kit.secret title prints <secret> and raises nothing", function()
    local restore = T.installSecretValue()
    local ok, err = pcall(function()
        local NS, _, mock = T.enableAddon()
        NS.State.debug = true
        NS.addon.pendingInfo = pending({ title = T.secret("Stonevault Speedrun") })
        local mark = #mock.prints
        NS.addon:ShowNotification()
        NS.addon:ShowFrame()
        local lines = linesSince(mock, mark)
        assertTrue(anyLine(lines, "<secret>"), "the Group line degrades to the sentinel")
        assertFalse(anyLine(lines, "Stonevault Speedrun"), "the secret's plain text never prints")
        assertTrue(anyLine(lines, "Instance:"), "and the rows after it still print")
    end)
    restore()
    if not ok then error(err, 0) end
end)

test("notify: a secret-like title degrades in place instead of raising", function()
    local NS, _, mock = T.bootAddon()
    -- A table stands in for a combat-protected value: it raises in any naive
    -- `..`/format path, so this proves the summary routes through SafeToString.
    NS.addon.pendingInfo = pending({ title = {} })
    local mark = #mock.prints
    local ok = pcall(function() NS.addon:ShowNotification() end)
    assertTrue(ok, "the notify path must not propagate a concat error")
    assertTrue(anyLine(linesSince(mock, mark), "<secret>"))
end)

-- Behavior pin (CCN split): the Leader row has NO nil guard and never had one. When
-- pendingInfo.leaderName is nil the row still prints, with the value degraded by the
-- NS.SafeToString seam rather than the row being dropped. A refactor that gives every
-- notification row a uniform "value is nil, emit nothing" gate silently deletes this line —
-- an absent row and a row reading "nil" are different chat output.
test("notify: the Leader row still prints when leaderName is nil", function()
    local NS, _, mock = T.bootAddon()
    local info = pending()
    info.leaderName = nil
    NS.addon.pendingInfo = info
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "Leader:"),
        "the Leader row is emitted even with no leader name to put in it")
end)

-- The counterpart: Playstyle and Teleport DO suppress their own row, and that asymmetry is the
-- reason the nil gate has to be opt-in rather than blanket.
test("notify: Playstyle and Teleport drop their rows while Leader keeps its own", function()
    local NS, _, mock = T.bootAddon()
    -- generalPlaystyle 0 with an empty playstyleString => GetPlaystyleLabel is "".
    local info = pending({ generalPlaystyle = 0, playstyleString = "" })
    -- Cleared after the fact, not through the overrides table: `{ mapID = nil }` sets no key at
    -- all in Lua, so pending()'s pairs() merge would never see it and the fixture's real mapID
    -- would survive. With neither key, GetTeleportSpell has nothing to look up.
    info.mapID = nil
    info.activityID = nil
    info.leaderName = nil
    NS.addon.pendingInfo = info
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertFalse(anyLine(lines, "Playstyle:"), "no playstyle label means no row")
    assertFalse(anyLine(lines, "Teleport:"), "no teleport spell means no row")
    assertTrue(anyLine(lines, "Leader:"), "Leader is not subject to the same suppression")
end)

-- ---------------------------------------------------------------------------
-- The Role row (WhatGroup#1), behind notify.showRole
-- ---------------------------------------------------------------------------

test("notify: the Role row prints the role when notify.showRole is on", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.showRole", true)
    NS.addon.pendingInfo = pending({ role = "DAMAGER" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    assertTrue(anyLine(lines, "Role:"), "the row is there")
    assertTrue(anyLine(lines, "Damage"), "carrying Blizzard's role name")
end)

test("notify: notify.showRole defaults on", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ role = "TANK" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertTrue(anyLine(linesSince(mock, mark), "Role:"))
end)

test("notify: notify.showRole off drops the Role row", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.showRole", false)
    NS.addon.pendingInfo = pending({ role = "TANK" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertFalse(anyLine(linesSince(mock, mark), "Role:"))
end)

test("notify: the Role row is omitted when no role is known", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.Settings.Helpers.Set("notify.showRole", true)
    NS.addon.pendingInfo = pending()
    local mark = #mock.prints
    NS.addon:ShowNotification()
    assertFalse(anyLine(linesSince(mock, mark), "Role:"))
end)

test("notify: the Role row follows the Leader row", function()
    local NS, _, mock = T.bootAddon()
    NS.addon.pendingInfo = pending({ role = "HEALER" })
    local mark = #mock.prints
    NS.addon:ShowNotification()
    local lines = linesSince(mock, mark)
    local leaderAt, roleAt
    for i, line in ipairs(lines) do
        if line:find("Leader:", 1, true) then leaderAt = i end
        if line:find("Role:", 1, true) then roleAt = i end
    end
    assertEqual(roleAt, leaderAt + 1)
end)
