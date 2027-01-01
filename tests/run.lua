#!/usr/bin/env lua
-- tests/run.lua
--
-- Headless test runner for Ka0s WhatGroup, on the shared LibKa0s test kit (testing-§1).
-- Everything generic — the case registry, the assertions, the runner, the `--list` inventory
-- renderer, the sandboxed source loader and the TOC reader — comes from tests/_kit/ and is never
-- edited here. What stays is what is genuinely this addon's: the instance factory
-- (tests/loader.lua), the mock extender (tests/wow_mock.lua), the three lifecycle factories below,
-- the surface source tests/test_surface_parity.lua resolves its live half through, and the ordered
-- suite list.
--
-- Run from the repo root:
--   lua tests/run.lua          -- run all suites (non-zero exit on failure)
--   lua tests/run.lua --list   -- print docs/test-cases.md's body; run nothing

local Kit  = dofile("tests/_kit/framework.lua")
local mock = dofile("tests/wow_mock.lua")

local root      = "."
local loadAddon = dofile("tests/loader.lua")(root, mock)

-- Build a fresh addon (fresh env + mock + NS) for a single test. Returns (NS, env, mock) — `env`
-- and `mock` are the same table. Fresh per call so file-local state (captureQueue,
-- pendingApplications, notifiedFor, the lazily-built popup) never leaks across cases.
local function newAddon(opts)
    return loadAddon(opts)
end

-- Fresh addon that has also run OnInitialize (db built, migrations run).
local function bootAddon(opts)
    local NS, env, m = newAddon(opts)
    NS.addon:OnInitialize()
    return NS, env, m
end

-- Fresh addon that has run the FULL in-game lifecycle: OnInitialize (ADDON_LOADED) then OnEnable
-- (PLAYER_LOGIN). OnEnable is what registers the events and the Settings canvas category, so suites
-- that exercise the panel or the event wiring start here rather than calling Settings.Register by
-- hand — that way the test drives the same entry point the client does.
local function enableAddon(opts)
    local NS, env, m = bootAddon(opts)
    NS.addon:OnEnable()
    return NS, env, m
end

-- A profile event shows the first-run picker on a profile that has not closed it, and since R6-PV
-- the picker shown over a hidden popup enters test mode: a [Set] line, a panel refresh and a chat
-- line of its own, which tests/test_skin_picker.lua pins. A case that counts a profile event's OWN
-- lines or refreshes takes the picker out with this, so it counts the event and nothing it shows.
local function quietPicker(NS)
    NS.MaybeShowSkinPicker = function() end
    return NS
end

-- Where Kit.assertSurfaceParity's by-name form looks the LIVE half up (kit 15, vendored by M4-01).
--
-- Registered explicitly, and the explicitness is doing two jobs at once. `Kit.expose` auto-wires a
-- LibStub off the exposed table for a repo whose stubs mirror LIBRARY TABLES; this runner exposes
-- factories rather than a built addon, so nothing is auto-wired and every by-name case in
-- tests/test_surface_parity.lua fails outright with "no surface source is registered" — which is
-- the kit's deliberate bargain, an unresolvable name reddens rather than silently passing. And even
-- if a LibStub were reachable it would be the wrong answer: five of this addon's
-- library-backed stubs mirror an INSTANCE — what `lib:New(descriptor)` returned — and
-- "LibKa0s-Options-1.0" resolves to the four-member library table (LAYOUT, New,
-- PatchAlwaysShowScrollbar, STRINGS), not to the surface settings/Panel.lua calls.
--
-- ONE extra addon load, at runner start, used for nothing but reading member names off. It is not
-- handed to any case and no case mutates it, so the per-case isolation the factories above exist
-- for is untouched — and it is why this file's live half carries no test seams stamped on by a
-- suite that ran earlier.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
--
-- LibKa0s-Compat-1.0 is one of the two rows that ARE a library table: core/Compat.lua wires the library's
-- own members onto NS.Compat rather than building an instance, so its live half is what the live
-- load's LibStub answers for the name (LibKa0s docs/api/Compat/version-1-docs.md, "How a host wires
-- it" -- a runner with a table map has to add the row, or the by-name call cannot resolve it).
local surfaceNS, surfaceMock = loadAddon()
Kit.setSurfaceSource{
    ["LibKa0s-DebugLog-1.0"] = surfaceNS.DebugLog,
    ["LibKa0s-Slash-1.0"]    = surfaceNS.SlashCommands,
    ["LibKa0s-Options-1.0"]  = surfaceNS.addon.Settings.Helpers,
    ["LibKa0s-Compat-1.0"]   = surfaceMock.LibStub("LibKa0s-Compat-1.0", true),
    -- Two more INSTANCES, for the same reason as the first three: core/LauncherSetup.lua and
    -- core/LifecycleSetup.lua each publish what `lib:New(descriptor)` returned, and their stubs
    -- mirror that instance, not the library table.
    ["LibKa0s-Launcher-1.0"]  = surfaceNS.Launcher,
    ["LibKa0s-Lifecycle-1.0"] = surfaceNS.Lifecycle,
    -- The owner's FACADE (core/SkinSetup.lua's NS.Skin, `Skin:For("WhatGroup")`), not the library
    -- table: the degraded facade mirrors what a call site paints through.
    ["LibKa0s-Skin-1.0"]      = surfaceNS.Skin,
    -- A library table too, for the same reason: settings/SchemaSetup.lua's HostSchemaStub stands in
    -- for the LIBRARY (its SplitPath / Read / Write / SameValue / New), so the by-name parity case
    -- compares it against what LibStub answers. The instance-vs-stub pair is the kit's two-table
    -- form and needs no row here (LibKa0s docs/api/Schema/version-2-docs.md, "Pinning it").
    ["LibKa0s-Schema-1.0"]   = surfaceMock.LibStub("LibKa0s-Schema-1.0", true),
}

-- The shared table every suite reaches through `_G.WHATGROUP_TEST`. Kit.expose merges `test` and
-- the kit assertions in beside this repo's own keys, so no suite file changed when the harness
-- moved onto the kit.
--
-- `LibStub` is the surface load's, handed over so Kit.expose records it as
-- `assertLibraryConstant`'s fallback. The surface map above answers INSTANCES, and a lib-level
-- constant such as LibKa0s-Slash-1.0's DISABLED_LINE_FORMAT is not on an instance; without the
-- fallback the by-name read reddens with "carries no member". The source map is already set, so
-- expose leaves it alone.
_G.WHATGROUP_TEST = Kit.expose{
    newAddon    = newAddon,
    bootAddon   = bootAddon,
    enableAddon = enableAddon,
    loadAddon   = loadAddon,
    quietPicker = quietPicker,
    root        = root,
    LibStub     = surfaceMock.LibStub,
    -- No secret-simulator keys: since kit revision 73 Kit.expose publishes `installSecretValue`,
    -- `isSecret`, `secret` and the rest itself (WG-01's secret cooldown reads, TS-5's secret title).
}

-- The diagnostics-dump contract's consumer facts (debug-logging-§14, kit revision 27). The kit case
-- runs its seven cases through THIS addon's own dispatcher, so every case gets a fresh, fully enabled
-- instance from `reset` and the other facts close over whichever instance is current. The stand-down
-- goes through the same write seam the Master controls checkbox and `/wg disable` use, so
-- "disabled" here is the real latch, not a flag the dispatcher never reads.
local diagNS
Kit.diagnostics = {
    brand       = "Ka0s WhatGroup",
    dispatch    = function(line) diagNS.addon:OnSlashCommand(line) end,
    console     = function() return diagNS.DebugLog end,
    setDebug    = function(on) diagNS.State.debug = on and true or false end,
    setDisabled = function(off) diagNS.addon.Settings.Helpers.Set("enabled", not off) end,
    reset       = function() diagNS = enableAddon() end,
}

-- The typed-value gate (kit revision 50, anti-pattern #107): no typed color or texture the skin
-- cannot reach. Every category the retired tests/test_skin_literals.lua allow-list named is the
-- kit's now; a row here is what is left of this addon's own, { file, substring, why, cause }.
Kit.skinValues = {
    rows = {
        { file = "core/WhatGroup.lua", substring = "|cff71d5ff",
          why = "the chat summary's spell-link fallback, the client's spell-link blue: chat is not a "
              .. "skinned surface", cause = "L13" },
        { file = "core/WhatGroup.lua", substring = '" |cff888888"',
          why = "the chat summary's teleport tag: chat is not a skinned surface", cause = "L13" },
        { file = "modules/Frame.lua", substring = "local GRAY",
          why = "the test-mode refusal's chat line: chat is not a skinned surface", cause = "L13" },
    },
}

-- The skin-switch test (kit revision 50, skinning-§1): the painted surfaces tests/skin_surfaces.lua
-- declares, on one instance of their own.
Kit.skinSwitch = dofile("tests/skin_surfaces.lua")(enableAddon)

-- Order is load-order-sensitive; keep it stable.
--
-- What holds this list honest is `Kit.assertSuiteInventory` (tests/_kit/framework.lua), which
-- Kit.run calls on `dir` and `suites` BEFORE it loads a single file, in both directions: a name
-- here with no file on disk, and a tests/*.lua on disk with no name here. It is not called from a
-- case anywhere in this repo, and there is no reason to add one — the runner-level call already
-- aborts the run with a non-zero exit, which is strictly earlier and strictly louder than a FAIL
-- line among 545 PASSes. The reason it is worth SAYING is that the pin is invisible: nothing in
-- this file names it, `grep assertSuiteInventory tests/` outside the kit finds nothing, and a
-- reader who concludes the list is unpinned goes and pins it a second time.
--
-- Both directions, seen red (M4-19):
--   delete the "test_util" entry below →
--     `tests/test_util.lua exists but is not declared in the suites list ... it is running zero
--      cases today`
--   rename tests/test_util.lua →
--     `tests/test_util.lua is declared in the suites list (position 6) but is not on disk`
Kit.run{
    dir    = "tests/",
    suites = {
        "test_harness",
        "test_libka0s",
        -- The install with LibKa0s missing, split out of test_libka0s (WG-95).
        "test_libka0s_degraded",
        "test_surface_parity",
        "test_mediasetup",
        "test_envsetup",
        "test_util",
        "test_compat",
        "test_database",
        "test_settings",
        "test_slash",
        "test_labels",
        "test_capture",
        "test_notify",
        "test_frame",
        "test_frame_visibility",
        -- The window fade (LibKa0s#98): the General > Window rows, their registration, and the popup
        -- through the fader (fade in only: it parents the secure teleport button).
        "test_frame_fade",
        "test_frame_secure",
        "test_frame_layers",
        -- The popup's look on the skin (modules/FrameSkin.lua, WG-02): tokens, live repaint, the
        -- secure button's re-anchor.
        "test_frame_skin",
        -- The popup's title-bar marks (LibKa0s#86, AD-86-WG): W.HeaderButtons, settings and close.
        "test_frame_header",
        -- Where the popup's own tooltip opens (LibKa0s#92, AD-92-WG): the teleport button's,
        -- beside the popup through LibKa0s-Tooltip-1.0's PlaceBeside, never the cursor.
        "test_frame_tooltip",
        -- The popup's open timer (performance-§13, PL-R-WhatGroup): one [TIMING] line per open.
        "test_frame_timing",
        "test_panel",
        -- What the General page's tabs draw, split out of test_panel (WG-95).
        "test_panel_rows",
        -- The skin seam (core/SkinSetup.lua, skinning-§1 to §3): the owner, its tokens, the skin
        -- rows, the Skin tab's place, the profile events and the degraded arm.
        "test_skinsetup",
        -- The font outline (LibKa0s v1.82.0, D-06): skin.outline, its write seam and its apply.
        "test_skin_outline",
        -- The first-run skin picker (core/SkinSetup.lua, WG-04): when it shows, the spec, the real
        -- window's preview, Apply, close, gear and eye, and the stand-down.
        "test_skin_picker",
        -- The reserved `/wg skin` verb (LibKa0s v1.82.0's O.SkinVerb, D-16).
        "test_skin_verb",
        -- The addon's own AceGUI acquisitions and the debug console on the skin (WG-04).
        "test_skin_tools",
        "test_profiles",
        "test_testmode",
        -- Test mode never draws the player's real name (LibKa0s#138, kit revision 75).
        "test_real_name",
        "test_snapshot",
        "test_diagnostics",
        "test_launcher",
        "test_launcher_skin_entry",
        "test_keybinds",
        "test_lifecycle",
        "test_debuglog",
        -- The rows ruled in from docs/debug-coverage/, by DC number.
        "test_debug_coverage",
        "test_library_lines",
        "test_docmap",
        "test_lintconfig",
        "test_doc_structure",
        "test_register",
        "test_disabled",
        "test_vendor_sync",
        -- The display-glyph guard (kit revision 45, D-19): no string a skin face cannot draw.
        "test_glyphs",
        -- The kit has shipped one suite of its own since revision 15: the working-tree
        -- line-ending gate, over every path `git ls-files` reports. It lives where the rest
        -- of the kit lives rather than being re-typed into nine repositories, so it is
        -- declared with its own `dir`. Kit.assertSuiteInventory fails the run until it is
        -- declared, so it cannot arrive with a re-vendor and then quietly run nothing.
        { name = "test_eol", dir = "tests/_kit/" },
        -- The US-English prose gate (localization-§5) is the kit's too, since revision 24. It
        -- was declared here as a bare "test_prose", which wired a hand-written copy under
        -- tests/ and left this one loading zero cases; the copy is gone, and the per-file,
        -- per-word waivers it carried live in tests/prose_waivers.lua, which this suite reads.
        { name = "test_prose", dir = "tests/_kit/" },
        -- The layout-§1 cap gate, new in kit revision 25: every authored .lua file against the
        -- 1500-line cap, held to the census under docs/ARCHITECTURE.md's deviations register.
        -- No Kit.layoutCap opts: the census is in the default hub and nothing here is generated.
        { name = "test_layout_cap", dir = "tests/_kit/" },
        -- The diagnostics-dump contract (debug-logging-§14), new in kit revision 27, runs against
        -- this addon's own dispatcher through Kit.diagnostics, set above.
        { name = "test_diagnostics_contract", dir = "tests/_kit/" },
        -- The sighted complexity shadow (automated-tests-§3), new in kit revision 35: pins the
        -- sanitizer the runner's complexity suite measures through, and the parity check.
        { name = "test_lizard_sighted", dir = "tests/_kit/" },
        -- Kit revision 50's skin gates (skinning-§1): the typed-value gate and the probe-skin switch
        -- test, run against Kit.skinValues and Kit.skinSwitch above.
        { name = "test_skin_values", dir = "tests/_kit/" },
        { name = "test_skin_switch", dir = "tests/_kit/" },
        { name = "test_client_globals", dir = "tests/_kit/" },
        -- Kit revision 68's TOC comment-path gate (LibKa0s v1.123.0): every path a WhatGroup.toc
        -- comment names must resolve.
        { name = "test_toc_paths", dir = "tests/_kit/" },
        -- Kit revision 78's ForeverDB load gate (performance-§14, LibKa0s v1.137.0): no addon file
        -- outside libs/ and tests/ loads ForeverDB itself. WhatGroup reads no ForeverDB data.
        { name = "test_foreverdb_loads", dir = "tests/_kit/" },
    },
}
