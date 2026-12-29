-- settings/Panel.lua
-- The two halves of the settings surface that are genuinely this addon's: the landing page's body,
-- the one action button the flow engine cannot express, and the General page's registration.
--
-- Everything else — the canvas factory, the unified header and breadcrumb, the lazy Defaults
-- button, the always-shown scrollbar, the AceGUI ScrollFrame, the tooltip helper, the section
-- heading, the checkbox and slider makers, the two-column flow engine, the page registry, the
-- panel-open combat gate and the refresh fan-out — is LibKa0s-Options-1.0's, wired up in
-- settings/OptionsSetup.lua, which loads immediately before this file.
--
-- Loads after settings/Schema.lua and settings/OptionsSetup.lua, and takes the instance as a
-- file-scope upvalue (options-ui-§1).

local addonName, NS = ...
local WhatGroup = NS.addon

local Settings = WhatGroup.Settings
local Helpers  = Settings.Helpers
-- Default VALUES, so the composed Master controls block stores this addon's numbers rather than
-- the library's (defaults/Profile.lua is still the one place any of them is written down).
local C        = NS.C

-- Chat-out via WhatGroup._print so the cyan [WG] prefix lives in one place (mirrors
-- settings/Schema.lua's pout).
local function pout(...)
    if WhatGroup._print then return WhatGroup._print(...) end
    print(...)
end

-- ---------------------------------------------------------------------------
-- Inline action button — host-owned, and why
-- ---------------------------------------------------------------------------
--
-- The library's InlineButtonPair lays TWO buttons across one Flow row at BUTTON_PAIR_REL (0.492)
-- each. This addon has exactly one such button — "Test notification", under the Notifications tab — and it is a
-- fixed 160px left-aligned control, which that maker cannot express: passing a single spec renders
-- it at half the panel width. Declining is the smaller change (issue #9,
-- LIBKA0S-09 (issue #9)); converging would be a visible resize of the only button on the page.
--
-- It reads every layout value and every helper off the library instance rather than restating one
-- (options-ui-§8): a host copy of a library constant is the copy that goes stale.
function Helpers.InlineButton(ctx, spec)
    local AceGUI = Helpers.AceGUI
    local scroll = Helpers.EnsureScroll(ctx)
    if not (AceGUI and scroll) then return end

    local row = AceGUI:Create("SimpleGroup")
    row:SetLayout("Flow")
    row:SetFullWidth(true)
    row:SetHeight(28)

    -- Painted for this addon's skin (skinning-§3; core/SkinSetup.lua's NS.SkinPaintAce over the
    -- library's Skin:PaintAce), Ka0s Default included, whichever AceGUI handle this is. The
    -- library chains its restore onto the widget's OnRelease, so the button goes back to AceGUI's
    -- shared pool stock; this file sets no OnRelease of its own. The SimpleGroup row has no art.
    local btn = AceGUI:Create("Button")
    if NS.SkinPaintAce then NS.SkinPaintAce(btn) end
    btn:SetText(spec.text or "")
    btn:SetWidth(spec.width or 160)
    btn:SetCallback("OnClick", function()
        if not spec.onClick then return end
        -- pcall'd and REPORTED, for the reason the library's own maker gives: a raise here would
        -- propagate into AceGUI's dispatch and take the click handling of every widget on the frame
        -- down with it.
        local ok, err = pcall(spec.onClick)
        if not ok then
            -- Chat for the player, and the log once per distinct error (debug-logging-§8), its
            -- site built behind the gate.
            if NS.State.debug then
                NS.DebugErrorOnce("Cfg", "button '" .. tostring(spec.text) .. "' onClick raised", err)
            end
            pout("button onClick failed: " .. tostring(err))
        end
    end)
    row:AddChild(btn)

    Helpers.AttachTooltip(btn, spec.text, spec.tooltip)
    scroll:AddChild(row)
    Helpers.AddSpacer(scroll, Helpers.ROW_VSPACER)
    return btn
end

-- ---------------------------------------------------------------------------
-- Parent (landing) page content
-- ---------------------------------------------------------------------------
--
-- Logo + TOC notes one-liner + Slash Commands heading + per-command Labels, all rendered by
-- LibKa0s-Options' O.BuildLandingPage inside the library's lazy ScrollFrame. The library owns WHEN
-- this draws (first OnShow, against a container that has a width by then) and now HOW; what it
-- draws is the host's half by design (options-ui-§5), because the logo and the command list are the
-- two things about a Ka0s panel that are genuinely per-addon, so they are this file's spec DATA.

-- WG-21 (Blizzard-default-only — accepted deviation): the settings landing page shows the addon's
-- own brand logo, a vendored TGA under media/logos/. It's the only non-Blizzard default texture in
-- the addon — every other texture/border is Blizzard-shipped (WHITE8X8, the
-- Options_HorizontalDivider atlas, spell icons). Branding art, analogous to the TOC IconTexture; no
-- Blizzard asset could substitute. options-ui-§5 mandates a logo here, so this is a deviation from
-- the addon's own Blizzard-default-only baseline, not from the standard.
-- Built from the folder this copy loaded from, as core/LauncherSetup.lua builds the icon, so a copy
-- installed under another folder name still finds its own logo (library-stack-§8).
local MAIN_LOGO_TEXTURE   = ("Interface\\AddOns\\%s\\media\\logos\\%s.logo.tga")
    :format(addonName, addonName:lower())

-- The landing page body, through the library's builder. It replaced a private copy that drew the
-- logo as a texture straight on a pooled AceGUI SimpleGroup frame and never took it off: AceGUI
-- recycles frames, so after a re-render that frame came back as another SimpleGroup (the spacer
-- under the Slash Commands heading) still carrying the logo, and the page showed it twice. The
-- builder keeps one texture per frame, hides it in the group's OnRelease, and owns the ClearScroll
-- that keeps a re-render from stacking a second copy of the page.
--
-- The rows still come from LibKa0s-Slash-1.0's ONE command-row formatter (convergence #2), so the
-- list stays in lockstep with `/wg help`: LandingRows walks WhatGroup.COMMANDS. Both the notes and
-- the rows are functions, read at RENDER time. The heading is routed through NS.L because it is
-- pure chrome the addon authors — it carries no structural role, unlike "General", which is
-- simultaneously this page's id, its schema `group` key and its subcategory label.
--
-- No `logoSize`: the logo's size is the library's `LAYOUT.LANDING_LOGO`, and a host copy of a
-- landing constant is the copy that goes stale (options-ui-§5, options-ui-§8).
function Helpers.BuildMainContent(ctx)
    Helpers.BuildLandingPage(ctx, {
        logo     = MAIN_LOGO_TEXTURE,
        notes    = function() return NS.Meta("Notes") or "" end,
        sections = { {
            heading = NS.L["Slash Commands"],
            rows    = function()
                local Sl = NS.SlashCommands
                return Sl and Sl:LandingRows() or {}
            end,
        } },
    })
end

-- ---------------------------------------------------------------------------
-- The Master controls tab (options-ui-§15)
-- ---------------------------------------------------------------------------
--
-- COMPOSED, NOT WRITTEN. `Helpers.MasterControls` emits the canonical Master controls block —
-- enable, general visibility, master scale, master alpha, lock frame, debug console, minimap
-- button, test mode, and the closing reset pair — from this one declaration, so the tab every
-- player looks at first is the same tab in every Ka0s addon and no addon can drift by editing a
-- row. Composed HERE rather than in settings/Schema.lua because the composer is a member of the
-- LibKa0s instance, and the instance does not exist until settings/OptionsSetup.lua has run —
-- which is the file immediately before this one in the TOC.
--
-- WhatGroup is NOT frameless: modules/Frame.lua's popup is SetMovable(true) and drag-persisted
-- (WG-26), so all four frame rows apply and all four are wired there.
--
-- `defaults` is passed for every stored leaf so the composer stores THIS addon's values, and
-- `debugConsolePath` is the collection's verbatim `state.debugConsole` — a path
-- settings/Schema.lua's SESSION table gives its own get/set, which is what keeps the console
-- session-only now that it is a schema row (WG-12).
local MASTER_ROWS, MASTER_TAIL = Helpers.MasterControls{
    prefix           = "",
    page             = "general",
    -- The :14 upvalue, not the string "WhatGroup". `addonName` is the first vararg every
    -- TOC-loaded file gets, so it is the FOLDER this copy was installed into -- the one string
    -- that survives a rename or a second copy dropped in beside the first. The composer puts it
    -- straight into "Enable <name>", a label whose whole job is to say which addon you are turning
    -- off, and a literal there is the same silent staleness core/EnvSetup.lua's Meta ladder was
    -- extracted to end.
    addonName        = addonName,
    debugConsolePath = "state.debugConsole",
    -- The minimap button (options-ui-§15, launcher-§3, LibKa0s v1.39.0): a STORED bool row on the
    -- line below Lock frame / Debug console, opening it, with Test mode pairing beside it. Verbatim
    -- and unprefixed like the two paths above, and for a sharper reason -- the table it names is
    -- LibDBIcon's own and lives in the GLOBAL store, outside this block's profile prefix entirely.
    -- settings/Schema.lua's GLOBAL table routes it, and inverts it: the path and the row say SHOWN
    -- (launcher-§3, standard v2.65.0), the stored key `db.global.minimap.hide` says hidden.
    minimapPath      = "global.minimap.shown",
    -- The popup's test mode (options-ui-§15, LibKa0s v1.37.0): a session-only `Test mode` row on its
    -- own line below Lock frame / Debug console. Verbatim, like the console path, and bound the same
    -- way -- settings/Schema.lua's SESSION table routes it to modules/Frame.lua.
    testModePath     = "state.testMode",
    defaults         = {
        enabled      = C.enabled,
        visibility   = C.visibility,
        scale        = C.scale,
        alpha        = C.alpha,
        locked       = C.locked,
        -- The console starts closed at every login, and `/wg resetall` closes it again
        -- (options-ui-§12 sweeps the session-only rows a profile reset cannot reach).
        debugConsole = false,
        -- No `testMode` leaf: since OptionsComposeMaster minor 2 (LibKa0s v1.130.0) the composed Test
        -- mode row declares `default = false` itself, so Reset all settings ends test mode in the
        -- same sessionOnly sweep that closes the console (options-ui-§15). This file passed that
        -- default by hand until then.
    },
    -- What the composed words mean HERE (compose minor 9, options-ui-§15, XC-04): one sentence per
    -- leaf, appended after the canonical tooltip by the composer, which stays the only writer of
    -- that text. Every frame row acts on the one window this addon has, so each note names it. The
    -- leaf is the CANONICAL one, `alpha`, though the row reads Master opacity. Test mode's note is
    -- what the host override at this file's old TEST_MODE_TOOLTIP said, moved here, plus the Lock
    -- frame caveat: a locked popup cannot be dragged into place.
    notes            = {
        visibility = "Here, that is the group info popup.",
        scale      = "Scales the group info popup; not changed in combat, applied on the next open.",
        alpha      = "Opacity of the group info popup.",
        locked     = "Stops the group info popup being dragged by its title bar.",
        testMode   = "Here, it shows the group info popup with sample group info, until you untick "
                  .. "this, close the popup, or combat starts. Untick Lock frame first if you want "
                  .. "to move it.",
    },
    onResetPosition  = function() WhatGroup:ResetFramePosition() end,
    -- The SAME body the header Defaults button parks below, and the same one `/wg resetall`
    -- reaches: options-ui-§12 puts all three behind one implementation, and this addon's is
    -- confirmation-gated because the act is irreversible. Settings.ConfirmResetAll refuses in combat
    -- before it opens the popup (options-ui-§2).
    onResetAll       = function() Settings.ConfirmResetAll() end,
}

-- What the composer does not emit, because it cannot know it: `/wg list`'s grouping key, and the
-- side effects three of these rows have on a frame the library has never seen. Stamped onto the
-- composed rows by path rather than declared beside them, so the block above stays one call and
-- the canonical row set stays the library's to change.
--
-- Every one of these is a MOVE or a first wiring, never a second control: `enabled`'s onChange is
-- the off-flip wipe that used to sit on the row in settings/Schema.lua, `visibility`, `scale` and
-- `alpha` are the settings modules/Frame.lua grew for this pass, and `locked`'s repaints the
-- header lock mark (AF-HDR-WG).
local MASTER_HOOKS = {
    -- THE MASTER SWITCH, AND IT IS ONE LINE BECAUSE IT IS ONE LATCH (slash-commands-§7). This row
    -- used to call WipeCapture directly, which was the whole of what "disabled" meant here: the
    -- capture went, the four event registrations stayed, and the client went on dispatching into
    -- an addon the player had switched off. `Set` takes or releases the `disabled` hold and the
    -- latch runs the real teardown (core/WhatGroup.lua's NS.StandDown), which wipes the capture
    -- among everything else -- so there is no second teardown path here to drift from that one.
    --
    -- `Set` rather than a branch: written once, in the library's shape, rather than as an
    -- `if not v then …` each of eleven hosts writes for itself and one of them writes backwards.
    -- The verbs `/wg enable` and `/wg disable` and `/wg set enabled false` all land here too,
    -- because they write this same row through this same seam.
    enabled    = function(v)
        if NS.Lifecycle then NS.Lifecycle:Set(NS.HOLD_DISABLED, not v) end
    end,
    -- A popup already on screen when the gate closes has to go, or the setting reads as ignored
    -- until the next open.
    visibility = function() WhatGroup:ApplyFrameVisibility() end,
    scale      = function() WhatGroup:ApplyFrameScale() end,
    alpha      = function() WhatGroup:ApplyFrameAlpha() end,
    -- The drag reads `locked` at mouse-down (modules/FrameLayout.lua), so there is nothing to apply;
    -- what this repaints is the header's lock mark (AF-HDR-WG), whichever surface wrote the row.
    locked     = function() WhatGroup:RefreshLockMark() end,
}

-- No tooltip is stamped here: what this addon adds to the composed words goes through `notes` in
-- the declaration above, so the canonical sentence always leads (options-ui-§15, XC-04).
for _, row in ipairs(MASTER_ROWS) do
    -- One section for the whole block: `/wg list` groups by section, and the whole composed block is
    -- one subject however they are stored.
    row.section  = "general"
    row.onChange = MASTER_HOOKS[row.path]
end

-- HEAD OF THE ARRAY, because RenderTabbedSchema partitions by `group` in DECLARATION order and
-- options-ui-§15 requires this tab to be the FIRST one. Spliced rather than declared in
-- settings/Schema.lua for the load-order reason above; the rows are ordinary schema rows from the
-- moment they land here. The session and global rows first get their own get/set
-- (Settings.StampClosureRows), and the splice goes through the schema runtime so its path index
-- sees them (LibKa0s-Schema-1.0's AddRows, a head insert at 1).
Settings.StampClosureRows(MASTER_ROWS)
NS.SchemaRuntime.AddRows(MASTER_ROWS, 1)

-- ---------------------------------------------------------------------------
-- The Window tab (LibKa0s#98, standard v2.133.0)
-- ---------------------------------------------------------------------------
--
-- The library's three fade rows (O.FadeRows, OptionsAppearance minor 9): *Fade windows and
-- displays*, *Fade-in duration (s)* and *Fade-out duration (s)*, stored at `window.*` in the profile
-- (defaults/Profile.lua), the two sliders disabled while the fade is off. The library reads them
-- live through the registration in core/WhatGroup.lua's OnInitialize, so no onChange. The fourth row,
-- *Tool window scale* (`window.toolScale`, LibKa0s#167), sizes the library's own windows and carries
-- the library's onChange, which resizes the open ones; the popup keeps Master scale.
--
-- INSERTED BEFORE THE FIRST APPEARANCE ROW, not appended: RenderTabbedSchema draws one tab per
-- group in declaration order, and the Window tab goes after the addon's own General tabs and before
-- Skin and Keybindings (options-ui, standard v2.133.0). So the strip reads Master controls,
-- Notifications, Window, Skin, Keybindings. The rows keep the library's words untouched, as `desc`,
-- which the library's widgets read when a row carries no `tooltip` (no host rewrite, XC-04); the
-- popup's fade-in-only rule is in docs/settings-panel.md rather than in a rewritten tooltip. On a
-- degraded install FadeRows answers {} and nothing is added.
--
-- The scale row's tooltip names what TOOL_SCALE lists (LibKa0s#179): the library windows this addon opens and
-- no others, so one added here one day joins the list. masterScale because Master controls hold a Master
-- scale row.
local TOOL_SCALE = { windows = { "debugConsole", "copy", "skinPicker" }, masterScale = true }
local WINDOW_ROWS = Helpers.FadeRows{ base = "window", page = "general", toolScale = TOOL_SCALE }
for _, row in ipairs(WINDOW_ROWS) do
    row.section = "window"   -- `/wg list`'s grouping key
end
local windowAt
for i, row in ipairs(NS.SchemaRuntime.AllRows()) do
    if row.group == "Appearance" then windowAt = i; break end
end
NS.SchemaRuntime.AddRows(WINDOW_ROWS, windowAt)

-- ---------------------------------------------------------------------------
-- The General page
-- ---------------------------------------------------------------------------
--
-- Hoisted to file scope rather than rebuilt per render: the library keeps its own one-shot
-- bookkeeping for the hook (a call-local set, not the caller's table), so a re-render gets the
-- inline button again instead of silently dropping it.

-- KEYED TO A TAB, not appended to the page. With the page tabbed (options-ui-§13), "after the
-- schema" is no longer "at the bottom of the page" -- RenderTabbedSchema fires this hook after the
-- last row of the NAMED group, so each button belongs to one tab and never appears under another
-- tab's rows.
--
-- The Test notification button follows the tab its group ended up on. It was keyed to "General",
-- then to "Chat"; it closes Notifications now (item 020, WHA-L01), the one tab that holds every row
-- it previews -- the delay, the chat summary's lines and the popup's auto-open and size. It is NOT
-- folded into the Master controls button pair or the composer's `leadButton`: a 160px left-aligned
-- action is not one of that block's two resets, and a chat preview there would sit away from every
-- row it previews. Named for what it runs, so it cannot be mistaken for Test mode (XC-29).
local AFTER_GROUP = {
    -- Full-width action button, below the grid and on a fresh line.
    ["Notifications"] = function(ctx)
        Helpers.InlineButton(ctx, {
            text    = "Test notification",
            tooltip = "Run the join notification once with sample group info: the chat summary, "
                   .. "then the popup. Same as /wg test notify. For a popup that stays up while you "
                   .. "adjust it, use Test mode on General > Master controls.",
            onClick = function()
                if WhatGroup.RunTest then WhatGroup:RunTest() end
            end,
        })
    end,
}

-- The Master controls hook is added SEPARATELY rather than declared above, and both halves of that
-- are deliberate.
--
-- The KEY is Helpers.MASTER_GROUP, the constant libs/LibKa0s/OptionsCompose.lua defines and
-- publishes as O.MASTER_GROUP, rather than a second spelling of it typed out here. The two agree
-- today; that is why the copy lasted. What a copy cannot survive is a library-side rename, which
-- moves `group` on every composed row while leaving this key pointing at a group that no longer
-- exists -- and because RenderTabbedSchema fires afterGroup PER GROUP, the hook would simply never
-- fire. The reset button pair would stop being drawn, with nothing raised, no row missing and a tab
-- that looks perfectly ordinary (options-ui-§8).
--
-- The GUARD is what makes that legal at file load. settings/OptionsSetup.lua's degraded stub
-- carries the composer FUNCTIONS and none of their published data, on purpose, so MASTER_GROUP is
-- nil on a library-less install -- and `[nil] =` inside the constructor above would raise here, at
-- FILE LOAD, taking every row settings/Schema.lua registered down with it. That path composes no
-- master rows and its MASTER_TAIL draws nothing, so there is no group for the hook to key to and
-- omitting it is the correct shape rather than a fallback. It is emphatically NOT a place for an
-- `or`-fallback respelling the group name: that puts the copy back and hides the failure above.
if Helpers.MASTER_GROUP then
    AFTER_GROUP[Helpers.MASTER_GROUP] = MASTER_TAIL
end

-- NO `pairWith` TABLE ANY MORE. It carried exactly one entry — a bespoke SessionCheckbox drawing
-- the debug console beside "Enable" — and options-ui-§15 makes that console a canonical row of the
-- Master controls block instead. The console itself is untouched: same window, same
-- NS.DebugLog:ConsoleCheckbox() get/set, reached now through settings/Schema.lua's SESSION table
-- rather than through a hook. Two controls over one thing is what this pass exists to remove.

-- General's RenderTabbedSchema opts: two library host tabs. The Skin tab (skinning-§3,
-- O.AppearanceTab): the skin source, the nine skins, the Scope, Font and texture and "Copy to every
-- Ka0s addon...", drawn from LibKa0s-Skin-1.0 for the owner core/SkinSetup.lua registered. Its key
-- is "Appearance", the group of the skip-render skin rows (settings/Schema.lua), so it takes that
-- group's place after Notifications; the library labels it "Skin". `get` and `set` are the seam's
-- read and write, so a pick lands through Helpers.Set like every other setting. Then the
-- Keybindings tab, last (options-ui-§20). On the degraded path both entries draw nothing.
--
-- KEPT TABS (LibKa0s#160, OptionsTabbed minor 5). `keep = true`: a tab the player leaves is kept and
-- the click back re-shows it, its rows' refreshers run once, instead of building it again. A skin
-- change is a view switch in the library (OptionsScroll minor 15), and a profile change here only
-- re-reads values (Helpers.RefreshAll is RefreshScalars), so neither lets a kept body go. What this
-- addon vouches for: every row it draws has a refresher, and its two afterGroup hooks (the Test
-- notification button, the composed reset pair) hold no state a second render would rebuild, so no
-- tab takes an O.KeepProbe. A first visit draws the rows above the fold and steps the rest.
local GENERAL_OPTS = { keep = true, tabs = {
    Helpers.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice }),
    Helpers.KeybindingsTab({ bindings = NS.BINDINGS }),
} }

local function buildGeneralPage(parentCategory)
    local ctx = Helpers.CreatePanel("WhatGroupGeneralPanel", "General", {
        pageKey         = "general",
        defaultsButton  = true,
        -- The header Defaults IS the global reset (options-ui-§12), so it carries Reset all
        -- settings' own words, read from the descriptor by the library (U-04), then the keys tail:
        -- the Keybindings tab beside it is the client's store, which no reset reaches (§20).
        defaultsTooltip = Helpers.ResetAllTooltip(Helpers.KEYBINDS_UNCHANGED),
    })

    -- Parked, not wired: the button itself does not exist until the panel's first OnShow. The
    -- library's CreatePanel also forwards Blizzard's own footer Defaults control here, so the two
    -- controls are one implementation (options-ui-§1).
    ctx.panel.defaultsOnClick = function() Settings.ConfirmResetAll() end

    Helpers.SetRenderer(ctx, function(c)
        Helpers.ClearScroll(c)
        -- TABBED (options-ui-§13): one tab per distinct `group` in settings/Schema.lua, in
        -- declaration order -- Master controls, Notifications. The call is otherwise RenderSchema's:
        -- the afterGroup table is passed through unchanged, and there is no pairWith left to pass.
        --
        -- No page banner (options-ui-§14) and none is possible: WhatGroup has no per-window
        -- settings and no active-window state, so there is no instance for a banner to name.
        --
        -- The Keybindings tab (options-ui-§20) is the one HOST tab: the library draws it from
        -- NS.BINDINGS (modules/FrameBinding.lua) and, with no `before`, puts it after every schema tab,
        -- so it is the strip's last. Its rows edit the client's own binding store, never the
        -- profile, so the page's Defaults and Reset all settings never reach a key. On a degraded
        -- install the stub's KeybindingsTab answers nil and the strip has no such tab.
        Helpers.RenderTabbedSchema(c, "general", AFTER_GROUP, nil, GENERAL_OPTS)
    end)

    local sub = _G.Settings.RegisterCanvasLayoutSubcategory(parentCategory, ctx.panel, "General")
    return sub
end

Helpers.RegisterOptionsPage("general", "General", buildGeneralPage)

-- ---------------------------------------------------------------------------
-- Public registration
-- ---------------------------------------------------------------------------
--
-- Called from `OnEnable` (PLAYER_LOGIN) so the panel is in the Settings → AddOns list at login, and
-- again as an idempotent no-op from `runConfig`. Registering a canvas category at login is
-- taint-safe — WhatGroup's real GameMenu-taint sources (the secure teleport button + the
-- UISpecialFrames insert) stay deferred in modules/Frame.lua. See docs/midnight-quirks.md → "Lazy popup
-- and secure button" for the taint reasoning, and anti-patterns #22 for why deferring the CATEGORY
-- behind `/wg config` is the wrong fix.
--
-- Deliberately NOT combat-gated (options-ui-§9): registration never taints, and eager registration
-- at load is a MUST. Only panel *open* is combat-gated, and that gate lives inside the library's
-- `OpenOptionsPanel` so every caller inherits it. The category still registers at login with no
-- user action; in combat the library parks it and lands it at combat end (LibKa0s Options minor
-- 24 replays it on PLAYER_REGEN_ENABLED), so the flag below is set either way and no second call
-- is needed. A guard here only meant that a `/reload` taken in combat left WhatGroup missing from
-- the Settings → AddOns list until the next login.

function Settings.Register()
    if WhatGroup._settingsRegistered or not _G.Settings
       or not _G.Settings.RegisterCanvasLayoutCategory
       or not _G.Settings.RegisterCanvasLayoutSubcategory then
        return
    end

    -- Resolves AceGUI, runs the schema validation, registers the main canvas with its landing-page
    -- renderer, then runs every registered page builder. Idempotent in its own right; the flag
    -- below makes the second (`runConfig`) call a cheap no-op. Under InCombatLockdown() the
    -- library parks this and replays it itself at PLAYER_REGEN_ENABLED.
    Helpers.CreateOptionsPanel()

    WhatGroup._settingsRegistered = true
end
