local _, NS = ...

-- core/TestPreview.lua -- the sample captures and the one-shot notify + popup preview, peeled out of
-- core/WhatGroup.lua (WHATGROUP-R-14). Four samples: the default, a full Mythic+ capture; `sparse`
-- (`/wg test sparse`, TS-2 of docs/test-sim/2026-12-09/), every row a live capture can leave empty;
-- `long` (TS-3), the longest title and instance path; and `raid` (TS3-2 of
-- docs/test-sim/2026-12-30/). All are deterministic, with no PRNG, and none is ever stored.

local WhatGroup = NS.addon

-- ---------------------------------------------------------------------------
-- Preview / test injection
-- ---------------------------------------------------------------------------
--
-- The slash surface itself lives in settings/Slash.lua: the COMMANDS table, the
-- host verbs, and the LibKa0s-Slash-1.0 descriptor that owns the dispatcher, the
-- help renderer, the value parser and the list/get/set/reset schema verbs. What
-- stays here is the one thing two callers share — `/wg test notify` and the
-- settings panel's Test notification button both need this body, and neither should go
-- through the other's entry point.

-- The sample group's leader (preview-mode, *Sample characters*; LibKa0s#87): one of the
-- collection's shared sample characters, never a real-looking Name-Realm pair (the old
-- `Testadin-Silvermoon` named a real realm). It is the tank of LibKa0s-Sim-1.0's retail set (this
-- addon ships Retail only), read at call time and found by role rather than by row number. Every
-- name comes from the library (v2.120.0, LibKa0s#104): this file keeps no copy, so a load without
-- the Sim major shows "Unknown", what a live capture with no leader shows.
local function sampleLeader()
    local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
    local rows = Sim and type(Sim.Sample) == "function" and Sim.Sample("retail")
    for _, row in ipairs(rows or {}) do
        if row.role == "TANK" and type(row.fullName) == "string" then return row.fullName end
    end
    return NS.L["Unknown"]
end

-- THE SPARSE SAMPLE, the held state word `sparse`: what a capture looks like when the listing left
-- its optional fields empty. An empty fullName reads `Unknown`, an empty shortName the label derived
-- from size (Dungeon), no role and no playstyle the dim dash (and absent rows in the chat summary),
-- and no mapID with the synthetic activityID 990001, which TeleportSpells does not key, so no
-- teleport resolves and the button hides. The leader reads `Unknown`, which is what buildCapture
-- stores when the listing names none (TS3-1). A leader-assigned role in a real group still wins.
local function sparseSample()
    return {
        title             = "Test Group — sparse listing",
        leaderName        = NS.L["Unknown"],
        numMembers        = 2,
        voiceChat         = "",
        age               = 0,
        activityIDs       = {990001},
        activityID        = 990001,
        fullName          = "",
        activityName      = "",
        maxNumPlayers     = 5,
        isMythicPlus      = false,
        isCurrentRaid     = false,
        isHeroicRaid      = false,
        playstyleString   = "",
        shortName         = "",
    }
end

-- THE LONG SAMPLE, the held state word `long` (TS-3 of docs/test-sim/2026-12-09/, unblocked by
-- LibKa0s#135 TS-SF-1): the default sample with the longest group title and instance path a player
-- is likely to see, so the popup's truncation at its narrowest width (320) can be checked. Same
-- mapID, so the teleport row still resolves; deterministic, never stored. It also carries the
-- server's own playstyle text (TS3-3), which wins over the enum label the default sample shows.
local function longSample(base)
    base.title    = "Test Group — Windrunner Spire +12, weekly vault run, chill but timed, all roles welcome"
    base.fullName = "Dungeons > Mythic Keystone > Windrunner Spire (Mythic Keystone) > Season 1 Rotation"
    base.playstyleString = "Beat the timer"
    return base
end

-- THE RAID SAMPLE, the held state word `raid` (TS3-2 of docs/test-sim/2026-12-30/): a current raid
-- whose activity has no short name, so Type is the label worked out from the raid flag. 3004 is The
-- Venomous Abyss, a Midnight raid in the client's own Group Finder table
-- (docs/seed-research/2026-12-30-retail/); TeleportSpells has no row for it, so no teleport shows,
-- as in a real raid with none. The role is the healer's, which no other sample draws.
local function raidSample()
    return {
        title             = "Test Group — The Venomous Abyss Heroic",
        leaderName        = sampleLeader(),
        numMembers        = 14,
        voiceChat         = "",
        age               = 300,
        activityIDs       = {990001},
        activityID        = 990001,
        fullName          = "Raids > Midnight > The Venomous Abyss (Heroic)",
        activityName      = "The Venomous Abyss",
        maxNumPlayers     = 30,
        isMythicPlus      = false,
        isCurrentRaid     = true,
        isHeroicRaid      = true,
        categoryID        = 3,
        mapID             = 3004,
        generalPlaystyle  = Enum.LFGEntryGeneralPlaystyle.Learning,
        playstyle         = Enum.LFGEntryGeneralPlaystyle.Learning,
        playstyleString   = "",
        shortName         = "",
        role              = "HEALER",
    }
end

-- The sample capture: a fresh table on every call, so no caller hands another one it then mutates.
-- Neither `/wg test notify` (RunTest, below) nor test mode (modules/Frame.lua, bare `/wg test`)
-- ever makes it the pending capture: both show it WITHOUT touching pendingInfo. `variant` is the
-- held state word: "sparse" answers the sparse sample, "long" the long one, "raid" the raid
-- one, anything else the default.
local function defaultSample()
    -- mapID 2805 is Windrunner Spire — exercises the mapID-keyed teleport
    -- lookup (1254400, Path of the Windrunners). generalPlaystyle exercises
    -- the enum-based label path; leave playstyleString empty so the lookup
    -- falls through to WhatGroup.Labels.PLAYSTYLE instead of using the
    -- pre-rendered string.
    --
    -- activityID is synthetic and deliberately NOT a key in TeleportSpells:
    -- the resolver checks mapID first, so a fixture whose activityID also
    -- named a real row would still pass with the mapID path broken.
    return {
        title             = "Test Group — Windrunner Spire +12",
        leaderName        = sampleLeader(),
        numMembers        = 3,
        voiceChat         = "",
        age               = 127,
        activityIDs       = {990001},
        activityID        = 990001,
        fullName          = "Dungeons > Mythic+ > Windrunner Spire",
        activityName      = "Windrunner Spire",
        maxNumPlayers     = 5,
        isMythicPlus      = true,
        isCurrentRaid     = false,
        isHeroicRaid      = false,
        categoryID        = 1,
        mapID             = 2805,
        generalPlaystyle  = Enum.LFGEntryGeneralPlaystyle.FunSerious,
        playstyle         = Enum.LFGEntryGeneralPlaystyle.FunSerious,
        playstyleString   = "",
        shortName         = "Mythic+",
        -- The application's role, so test mode exercises the Role row (WhatGroup#1). A role the
        -- leader assigned in a real group still wins, as it does for a live capture.
        role              = "DAMAGER",
    }
end

function WhatGroup:SampleInfo(variant)
    if variant == "sparse" then return sparseSample() end
    if variant == "long" then return longSample(defaultSample()) end
    if variant == "raid" then return raidSample() end
    return defaultSample()
end

-- Public method so the Settings panel's Test notification button can invoke the
-- same code path as /wg test notify without going through the slash dispatch. `variant` is
-- `/wg test notify sparse|long|raid`'s word (SampleInfo, above); the button passes none.
-- One-shot: the full notify + popup flow runs once ON THE SAMPLE, which is passed to both halves
-- and never written to pendingInfo, so a real capture the player is holding is what `/wg show`, the
-- details link and the launcher's Show window open afterwards (WG-R-03). The popup renders it as a
-- one-shot preview that ends when the popup is closed. Its ShowFrame ends test mode if it is on,
-- so the two never overlap.
--
-- STOOD DOWN, IT IS THE CHAT PREVIEW ONLY. The panel's Test notification button still reaches here with the
-- addon off, and a popup built then would add the secure teleport button and the UISpecialFrames
-- proxy to a disabled addon's session, be withheld by the gate, and come back unasked on the
-- re-enable (WG-R-04). So no frame is built, shown or withheld.
function WhatGroup:RunTest(variant)
    local sample = self:SampleInfo(variant)
    NS.Debug("Test", 'synthetic capture previewed "%s"', sample.title)
    self:ShowNotification(sample)
    if NS.IsStoodDown() then
        NS.Debug("Test", "popup skipped: addon stood down (chat preview only)")
        return
    end
    self:ShowFrame(sample)
end
