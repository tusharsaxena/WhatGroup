-- defaults/Profile.lua
-- Profile default VALUES (savedvariables-§2): the single place any profile
-- default is hardcoded. Each schema row in settings/Schema.lua references its
-- value here via `default = NS.C.<path>`, so the schema stays the single source
-- of STRUCTURE (widgets, /wg list|get|set, reset) while the values live here —
-- reconciling savedvariables-§2 (values in defaults/Profile.lua) with
-- architecture-§5 (schema-driven settings). Settings.BuildDefaults deep-copies
-- these into the AceDB `profile` table.
--
-- Loaded before settings/Schema.lua (see the .toc Defaults section). Adding a
-- setting is still one schema row — with its default value declared here.
--
-- IT IS ALSO THE BASE Settings.BuildDefaults COPIES FIRST. The Master controls block is composed
-- by LibKa0s-Options-1.0 rather than declared here (options-ui-§15), so with the library absent
-- that composed block is not in the schema at all -- and a schema-only BuildDefaults would then hand
-- AceDB a profile with no `enabled` key, which reads as false and turns the addon off for the one
-- install that is already missing a library. Seeding from this table first makes the stored
-- profile the same shape either way, and keeps this file what savedvariables-§2 says it is.

local _, NS = ...

NS.C = {
    -- Master controls (options-ui-§15). Every one of these is stored at the profile ROOT, which
    -- is the path the composer's own prefix-less form produces -- the same keys, spelled the same
    -- way, in every Ka0s addon.
    enabled    = true,              -- master switch
    visibility = "always",          -- always | inCombat | outOfCombat | never
    scale      = 1,                 -- popup scale   (0.5 .. 2)
    alpha      = 1,                 -- popup opacity (0 .. 1)
    locked     = false,             -- popup drag disabled
    frame = {
        autoShow = true,            -- open the popup automatically on join
        -- The popup's own size, promoted out of modules/Frame.lua's FRAME_WIDTH /
        -- FRAME_HEIGHT file-locals. The width is the number it replaced; the height was 260
        -- until the Role row (WhatGroup#1) added one 18px row, rounded up to the slider's step.
        -- AceDB stores no value equal to its default, so a profile on the default follows.
        -- modules/Frame.lua clamps both on read, because a value hand-edited into
        -- SavedVariables reaches SetSize with nothing else between it and the frame.
        width    = 420,             -- popup width  in pixels (clamped 320..700)
        height   = 280,             -- popup height in pixels (clamped 200..520)
    },
    notify = {
        enabled      = true,        -- print the chat summary on join
        delay        = 0,           -- seconds to wait before notify + popup
        showGroup    = true,        -- the Group line, the listing's title (docs/settings/2026-12-30/, D-1)
        showInstance = true,
        showType     = true,
        showLeader   = true,
        showPlaystyle = true,
        showClickLink = true,
        showTeleport = true,
        showRole     = true,        -- the Role line (WhatGroup#1); the popup row is always drawn
    },
    -- The window fade (General > Window, LibKa0s#98): the popup fades in on show (it parents the
    -- secure teleport button, so it hides at once and never fades out), and the library's own
    -- windows (the debug console, its copy window, the skin picker) fade in and out. 0 s is no fade.
    -- The library's FADE_DEFAULTS. New keys with defaults: AceDB merges them into every existing
    -- profile, so no migration is owed. `toolScale` (Tool window scale, LibKa0s#167) is the scale of
    -- the library's own windows, on the same terms.
    window = { fade = true, fadeIn = 0.2, fadeOut = 0.2, toolScale = 1 },
    -- The skin this addon wears (skinning-§2, per addon and per profile), applied through
    -- core/SkinSetup.lua: where it comes from ("ka0s", the Ka0s skins, or "eui", EllesmereUI's)
    -- and which Ka0s skin; "ka0s"/"ka0s" is Ka0s Default. `skin` is the client's default skin
    -- (NS.DEFAULT_SKIN, Skin:DefaultSkin(), skinning-§2): Ka0s Default on Retail; core/SkinSetup.lua
    -- loads before this file and sets it. The Skin tab's Scope (LibKa0s-Skin-1.0
    -- minor 5): leave the settings panel the client's (true, the leg-1 owner call, 2026-10-27),
    -- leave every font the client's (false). Its Font and texture overrides (minor 6): an LSM key
    -- each, "" for the skin's own. `outline` (LibKa0s v1.82.0, Skin minor 9, ruling D-06): the Font
    -- outline, "all" text, "hud" text only or "off", "hud" by default since LibKa0s v1.83.0; the popup
    -- is window text, so "hud" takes its outline. `pickerSeen`: the first-run skin picker was closed on this
    -- profile; false on every profile, old and new, so each shows it once (owner ruling O3). New
    -- keys with defaults, so AceDB merges them into every existing profile and no migration is owed.
    skin = {
        source      = "ka0s",
        skin        = NS.DEFAULT_SKIN or "ka0s",
        ignorePanel = true,
        ignoreFonts = false,
        font        = "",
        texture     = "",
        outline     = "hud",
        pickerSeen  = false,
    },
}
