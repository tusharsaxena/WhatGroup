-- tests/loader.lua
--
-- The instance factory: builds one fully ISOLATED WhatGroup in a fresh mock environment and hands
-- back `(NS, env, mock)` — where `env` and `mock` are the same table, because tests/wow_mock.lua
-- points `_G` back at itself (testing-§1).
--
-- Everything about the environment comes from the shared kit — `Loader.makeEnv` builds the sandbox
-- and `Loader.tocFiles` derives the addon's own file list from WhatGroup.toc (testing-§9). What
-- stays here is ISOLATION, which the kit has no mode for and this repo needs: nearly every case
-- calls `newAddon()`/`bootAddon()`/`enableAddon()` for a fresh addon, because file-local state
-- (captureQueue, pendingApplications, notifiedFor, the popup frame) would otherwise leak between
-- cases and a broken wipe would look like a working one.
--
-- Chunks are COMPILED ONCE and re-run per instance: `loadfile` over every library and addon file,
-- for nearly every case, dominates the run otherwise, and re-executing a cached chunk against a fresh
-- environment is exactly as faithful — the client compiles each file once too.

local Loader = dofile("tests/_kit/loader.lua")

-- Every file of libs/LibKa0s/LibKa0s.xml, in XML order. Spelled out because a vendored library is
-- pulled in through its own .xml, which `tocFiles` cannot see, and because a module whose sibling
-- is missing returns before LibStub:NewLibrary and leaves the host measuring its own fallback stub
-- (testing-§9, anti-patterns #48).
local LIBKA0S = {
    "libs/LibKa0s/Core.lua",
    -- New in LibKa0s v1.91.0: the pixel edges peeled out of Core.lua (CorePixel minor 1). Internal;
    -- nothing here adopts it.
    "libs/LibKa0s/CorePixel.lua",
    -- New in LibKa0s v1.138.0: the icon crop (CoreIcon minor 1). Adopted in this run's IR-R items.
    "libs/LibKa0s/CoreIcon.lua",
    -- New in LibKa0s v1.105.0: the tooltip placement major (Tooltip minor 1, LibKa0s#92).
    -- modules/Frame.lua places the teleport button's tooltip through it (PlaceBeside).
    "libs/LibKa0s/Tooltip.lua",
    -- New in LibKa0s v1.123.0: the tooltip block major (TooltipBlock minor 1). Nothing here adopts it.
    "libs/LibKa0s/TooltipBlock.lua",
    -- New in LibKa0s v1.138.0: the tooltip roles (TooltipBlockRoles minor 1). Nothing here adopts it.
    "libs/LibKa0s/TooltipBlockRoles.lua",
    "libs/LibKa0s/Env.lua",
    -- New in LibKa0s v1.55.0: three majors. Compat is looked up by core/Compat.lua; Bus and Schema
    -- are not adopted. The client loads every file of the XML, so this list carries all three in
    -- XML order.
    "libs/LibKa0s/Compat.lua",
    -- New in LibKa0s v1.95.0: the Role major (Role minor 1). Nothing here adopts it.
    "libs/LibKa0s/Role.lua",
    "libs/LibKa0s/Lifecycle.lua",
    -- New in LibKa0s v1.137.0: the Stepper major (Stepper minor 1). Adopted, where it is, in PL-R-WhatGroup.
    "libs/LibKa0s/Stepper.lua",
    -- LibKa0s v1.148.0: the shared token index (StepperIndex minor 1).
    "libs/LibKa0s/StepperIndex.lua",
    "libs/LibKa0s/Bus.lua",
    "libs/LibKa0s/Schema.lua",
    "libs/LibKa0s/Pool.lua",
    "libs/LibKa0s/Item.lua",
    -- v1.114.0-v1.137.0 listed the ForeverDB and Recipes majors and GatherNodes here. From v1.138.0
    -- they load from the opt-in LibKa0sForever.xml (LibKa0s#153); this addon declares
    -- `LibKa0s forever: no.`, so the re-vendor prunes them and this list no longer names them.
    -- New in LibKa0s v1.119.0: the Verdict major with its ten peeled files. Nothing here adopts it.
    "libs/LibKa0s/Verdict.lua",
    "libs/LibKa0s/VerdictConstants.lua",
    "libs/LibKa0s/VerdictClassData.lua",
    "libs/LibKa0s/VerdictTierTokens.lua",
    "libs/LibKa0s/VerdictEvaluate.lua",
    "libs/LibKa0s/VerdictReads.lua",
    "libs/LibKa0s/VerdictCollect.lua",
    "libs/LibKa0s/VerdictFacts.lua",
    "libs/LibKa0s/VerdictScore.lua",
    "libs/LibKa0s/VerdictGear.lua",
    "libs/LibKa0s/VerdictSettings.lua",
    -- New in LibKa0s v1.75.0: the stateless LibCustomGlow-1.0 driver (Glow minor 1). Nothing here adopts it.
    "libs/LibKa0s/Glow.lua",
    -- New in LibKa0s v1.79.0: the Toast major (Toast minor 1). Nothing here adopts it.
    "libs/LibKa0s/Toast.lua",
    -- New in LibKa0s v1.121.0: the Feed major and its peeled files (FeedRowFit and FeedPreview in v1.124.0). Nothing here adopts it.
    "libs/LibKa0s/Feed.lua",
    "libs/LibKa0s/FeedModel.lua",
    "libs/LibKa0s/FeedRow.lua",
    "libs/LibKa0s/FeedRowFit.lua",
    "libs/LibKa0s/FeedInput.lua",
    "libs/LibKa0s/FeedPreview.lua",
    -- New in LibKa0s v1.96.0: the Callout major and its settings rows (Callout, CalloutSettings), and in
    -- v1.99.0 the WaypointArrow major and its rows (WaypointArrow, WaypointArrowSettings). Nothing here
    -- adopts either; the client loads every file of the XML.
    "libs/LibKa0s/Callout.lua",
    -- New in LibKa0s v1.109.0: Callout's write route and its sound, peeled out of Callout.lua
    -- (Callout minor 6). Internal; loaded in XML order.
    "libs/LibKa0s/CalloutRoute.lua",
    "libs/LibKa0s/CalloutSound.lua",
    "libs/LibKa0s/CalloutSettings.lua",
    "libs/LibKa0s/WaypointArrow.lua",
    "libs/LibKa0s/WaypointArrowSettings.lua",
    -- New in LibKa0s v1.138.0: the shared waypoint provider list (WaypointArrowProvider minor 1).
    "libs/LibKa0s/WaypointArrowProvider.lua",
    -- New in LibKa0s v1.84.0: the Charts major (Charts minor 1, ChartsRender minor 1). Nothing here adopts it.
    "libs/LibKa0s/Charts.lua",
    "libs/LibKa0s/ChartsRender.lua",
    -- LibKa0s v1.148.0: the heatmap (LibKa0s#169).
    "libs/LibKa0s/ChartsHeatmap.lua",
    "libs/LibKa0s/Media.lua",
    -- New in LibKa0s v1.74.0: the icon catalog's packed name lists (MediaIcons minor 1), a second
    -- file of the Media major. Nothing here adopts it; Media.Icon reads it.
    "libs/LibKa0s/MediaIcons.lua",
    -- New in LibKa0s v1.78.0: the skin engine, LibKa0s-Skin-1.0 (as of v1.84.0, key 11.1.19.1.13.7.11.2.6),
    -- nine files after the Media major they read. core/SkinSetup.lua registers this addon's owner.
    "libs/LibKa0s/Skin.lua",
    -- New in LibKa0s v1.84.0: the owner-token block peeled out of Skin.lua (SkinOwnerTokens minor 1).
    "libs/LibKa0s/SkinOwnerTokens.lua",
    "libs/LibKa0s/SkinDefs.lua",
    -- New in LibKa0s v1.84.0: the eight other skins peeled out of SkinDefs.lua (SkinDefsOthers minor 1).
    "libs/LibKa0s/SkinDefsOthers.lua",
    "libs/LibKa0s/SkinPaint.lua",
    "libs/LibKa0s/SkinPaintExtras.lua",
    -- New in LibKa0s v1.138.0: the bounded header title (SkinPaintTitle minor 1).
    "libs/LibKa0s/SkinPaintTitle.lua",
    -- New in LibKa0s v1.91.0: the HUD's shared looks and AceConfigDialog's confirmation box peeled
    -- out of SkinPaintExtras.lua (SkinPaintHud minor 1, SkinAceConfirm minor 1).
    "libs/LibKa0s/SkinPaintHud.lua",
    "libs/LibKa0s/SkinAceConfirm.lua",
    "libs/LibKa0s/SkinPaintControls.lua",
    -- New in LibKa0s v1.109.0: the tab and navigation painters, peeled out of SkinPaintControls.lua (SkinPaintControls
    -- minor 20). Internal.
    "libs/LibKa0s/SkinPaintNav.lua",
    "libs/LibKa0s/SkinEUI.lua",
    "libs/LibKa0s/SkinAce.lua",
    "libs/LibKa0s/Widgets.lua",
    -- New in LibKa0s v1.91.0: the dropdown and its shared menu peeled out of Widgets.lua
    -- (WidgetsDropdown minor 1). Nothing here adopts it.
    "libs/LibKa0s/WidgetsDropdown.lua",
    -- New in LibKa0s v1.66.0: ReorderList peeled out of Widgets.lua (WidgetsReorder minor 1),
    -- loaded right after it and before the drag handle, as the XML has it. Nothing here adopts it.
    "libs/LibKa0s/WidgetsReorder.lua",
    -- New in LibKa0s v1.48.0: the drag handle peeled out of Widgets.lua into its own file and
    -- its own LibStub minor. This addon adopts nothing from it, but the client loads every
    -- file of the XML, so this list carries it or the XML-order check fails.
    "libs/LibKa0s/WidgetsDragHandle.lua",
    -- New in LibKa0s v1.105.0: the drag handle's tooltip peeled out of WidgetsDragHandle.lua
    -- (WidgetsDragHandleTip minor 1).
    "libs/LibKa0s/WidgetsDragHandleTip.lua",
    "libs/LibKa0s/WidgetsLineChart.lua",
    -- New in LibKa0s v1.70.0: the Autocomplete widget, one file per widget like the chart above. Nothing here adopts it.
    "libs/LibKa0s/WidgetsAutocomplete.lua",
    -- New in LibKa0s v1.78.0: the shared copy window (WidgetsCopyWindow minor 1). The debug console uses it.
    "libs/LibKa0s/WidgetsCopyWindow.lua",
    -- New in LibKa0s v1.105.0: the title-bar button strip and the data bar (WidgetsHeader minor 1,
    -- W.HeaderButtons, LibKa0s#86; WidgetsBar minor 1, W.Bar, LibKa0s#80). The popup's title-bar marks
    -- are W.HeaderButtons' (modules/FrameLayout.lua, AD-86-WG); nothing here adopts W.Bar.
    "libs/LibKa0s/WidgetsHeader.lua",
    "libs/LibKa0s/WidgetsBar.lua",
    -- New in LibKa0s v1.123.0: the DragHandle place spec (WidgetsDragPlace minor 1, LibKa0s#120).
    -- The popup is a title-bar-dragged window, not a DragHandle anchor; nothing here adopts it.
    "libs/LibKa0s/WidgetsDragPlace.lua",
    -- New in LibKa0s v1.132.0: the frame picker (WidgetsFramePick minor 1, W.FramePick and its
    -- helpers). The popup anchors to the screen, not to another frame; nothing here adopts it.
    "libs/LibKa0s/WidgetsFramePick.lua",
    -- New in LibKa0s v1.134.0: the window fade (WidgetsFade minor 1, LibKa0s#98). The popup shows
    -- and hides through it (modules/Frame.lua), and the library's own windows fade with it.
    "libs/LibKa0s/WidgetsFade.lua",
    -- New in LibKa0s v1.137.0: the search box peeled out of Widgets.lua (WidgetsSearchBox minor 1), the
    -- loading line (WidgetsLoading minor 1) and the virtual list (WidgetsVirtualList minor 1).
    "libs/LibKa0s/WidgetsSearchBox.lua",
    "libs/LibKa0s/WidgetsLoading.lua",
    "libs/LibKa0s/WidgetsVirtualList.lua",
    -- New in LibKa0s v1.138.0: the pooled reorder list and the virtual band (WidgetsReorderPool,
    -- WidgetsVirtualBand, minor 1 each). Nothing here adopts either.
    "libs/LibKa0s/WidgetsReorderPool.lua",
    "libs/LibKa0s/WidgetsVirtualBand.lua",
    -- LibKa0s v1.148.0: the title marker (LibKa0s#171),
    "libs/LibKa0s/WidgetsMarker.lua",
    -- and the Tool window scale (LibKa0s#167).
    "libs/LibKa0s/WidgetsToolScale.lua",
    -- LibKa0s v1.151.0: the save box (WidgetsSaveBox minor 1). Nothing here draws one.
    "libs/LibKa0s/WidgetsSaveBox.lua",
    -- New in LibKa0s v1.129.0: the Export major (Export, ExportWindow, LibKa0s#122). Nothing here
    -- adopts it.
    "libs/LibKa0s/Export.lua",
    "libs/LibKa0s/ExportWindow.lua",
    -- New in LibKa0s v1.139.0: the export window's chat send (ExportChat minor 1), loaded after
    -- the window as the XML has it. Nothing here adopts it.
    "libs/LibKa0s/ExportChat.lua",
    "libs/LibKa0s/DebugLog.lua",
    -- New in LibKa0s v1.60.0: DebugLog's second file, the diagnostics report (debug-logging-§14).
    -- It attaches to the DebugLog shell, so it loads right after it, as the XML has it.
    "libs/LibKa0s/DebugLogDiagnostics.lua",
    -- New in LibKa0s v1.65.0: DebugLog's third file, the change gates and the at-enable queue
    -- (DebugLogGates minor 1). It attaches to the DebugLog shell after the diagnostics file.
    "libs/LibKa0s/DebugLogGates.lua",
    -- New in LibKa0s v1.78.0: the console window peeled out of DebugLog.lua (DebugLogWindow minor 1).
    "libs/LibKa0s/DebugLogWindow.lua",
    -- New in LibKa0s v1.137.0: the open timer and long-frame watch (DebugLogTiming minor 1).
    "libs/LibKa0s/DebugLogTiming.lua",
    "libs/LibKa0s/Slash.lua",
    -- New in LibKa0s v1.66.0: the value parsers peeled out of Slash.lua (SlashParse minor 1).
    -- settings/Slash.lua's parse adapter calls lib.ParseValue, which now lives here.
    "libs/LibKa0s/SlashParse.lua",
    "libs/LibKa0s/Launcher.lua",
    "libs/LibKa0s/Options.lua",
    -- New in LibKa0s v1.62.0: four files peeled out of the Options major (OptionsRegistry out of
    -- Options.lua, OptionsIds and OptionsIdList out of OptionsWidgets.lua, OptionsCombat out of
    -- OptionsTabs.lua). Each attaches to the file before it, so they load where the XML has them.
    "libs/LibKa0s/OptionsRegistry.lua",
    "libs/LibKa0s/OptionsWidgets.lua",
    -- New in LibKa0s v1.84.0: the flow engine peeled out of OptionsWidgets.lua (OptionsFlow minor 2).
    "libs/LibKa0s/OptionsFlow.lua",
    "libs/LibKa0s/OptionsIds.lua",
    -- New in LibKa0s v1.84.0: the suggestion half peeled out of OptionsIds.lua (OptionsIdSuggest minor 1).
    "libs/LibKa0s/OptionsIdSuggest.lua",
    "libs/LibKa0s/OptionsIdList.lua",
    "libs/LibKa0s/OptionsTabs.lua",
    -- New in LibKa0s v1.84.0: the tabbed page peeled out of OptionsTabs.lua (OptionsTabbed minor 2).
    "libs/LibKa0s/OptionsTabbed.lua",
    -- New in LibKa0s v1.93.0: the page header block peeled out of OptionsTabs.lua (OptionsHeader minor 1).
    "libs/LibKa0s/OptionsHeader.lua",
    "libs/LibKa0s/OptionsCombat.lua",
    "libs/LibKa0s/OptionsCompose.lua",
    -- New in LibKa0s v1.109.0: the Master controls composer, peeled out of OptionsCompose.lua
    -- (OptionsCompose minor 21). Internal.
    "libs/LibKa0s/OptionsComposeMaster.lua",
    "libs/LibKa0s/OptionsScroll.lua",
    "libs/LibKa0s/OptionsNav.lua",
    -- New in LibKa0s v1.73.0: the slide-out drawer (OptionsDrawer minor 1, O.Drawer). Nothing here adopts it.
    "libs/LibKa0s/OptionsDrawer.lua",
    -- New in LibKa0s v1.77.0: the settings-panel Keybindings tab (OptionsKeybinds minor 4,
    -- O.KeybindingsTab / O.KeybindRows). The twelfth Options file.
    "libs/LibKa0s/OptionsKeybinds.lua",
    -- New in LibKa0s v1.78.0: the Appearance tab (OptionsAppearance, O.AppearanceTab / O.AppearanceRows),
    -- and in v1.79.0 the first-run skin picker (OptionsSkinPicker minor 1, O.SkinPicker / O.HideSkinPicker).
    "libs/LibKa0s/OptionsAppearance.lua",
    "libs/LibKa0s/OptionsSkinPicker.lua",
    -- New in LibKa0s v1.105.0: the skin picker's owner queue peeled out of OptionsSkinPicker.lua
    -- (OptionsSkinPickerQueue minor 1).
    "libs/LibKa0s/OptionsSkinPickerQueue.lua",
    -- New in LibKa0s v1.84.0: the Skin tab's rows peeled out of OptionsSkinPicker.lua (OptionsSkinPickerRows minor 1).
    "libs/LibKa0s/OptionsSkinPickerRows.lua",
    -- New in LibKa0s v1.82.0: the switched sections peeled out of OptionsWidgets.lua (OptionsSwitch
    -- minor 1, shownWhen). After OptionsSkinPicker in LibKa0s.xml; nothing here adopts it.
    "libs/LibKa0s/OptionsSwitch.lua",
    -- New in LibKa0s v1.83.0: the Ka0sMedia_* picker widgets.
    "libs/LibKa0s/OptionsMedia.lua",
    -- New in LibKa0s v1.123.0: the icon chooser row (OptionsIconChooser minor 1). This addon has no
    -- icon choice and adopts nothing from it.
    "libs/LibKa0s/OptionsIconChooser.lua",
    -- LibKa0s v1.148.0: the default sentence (LibKa0s#168),
    "libs/LibKa0s/OptionsDefaultLine.lua",
    -- and the Window tab's rows (LibKa0s#167).
    "libs/LibKa0s/OptionsWindowTab.lua",
    -- LibKa0s v1.151.0: the save box on a settings page (OptionsSaveBox minor 1). reloadProfile
    -- (core/WhatGroup.lua) calls its O.DropSaveDrafts.
    "libs/LibKa0s/OptionsSaveBox.lua",
    -- New in LibKa0s v1.86.0: the new major LibKa0s-IconBrowser-1.0 (IconBrowserSources,
    -- IconBrowserWindow and IconBrowser, minor 1 each), after OptionsMedia in LibKa0s.xml. This addon
    -- has no icon chooser and adopts nothing from it; the client loads every file of the XML.
    "libs/LibKa0s/IconBrowserSources.lua",
    "libs/LibKa0s/IconBrowserWindow.lua",
    "libs/LibKa0s/IconBrowser.lua",
    -- New in LibKa0s v1.129.0: the stored pick and the lease peeled out of IconBrowser.lua
    -- (IconBrowserLease minor 1, LibKa0s#128).
    "libs/LibKa0s/IconBrowserLease.lua",
    "libs/LibKa0s/Perf.lua",
    -- New in LibKa0s v1.66.0: Perf's capture and its command surface peeled to two files of their
    -- own (PerfSampler minor 1, PerfCommands minor 1). Perf is declined here; the client loads
    -- every file of the XML, so the list carries both in XML order.
    "libs/LibKa0s/PerfSampler.lua",
    "libs/LibKa0s/PerfCommands.lua",
    "libs/LibKa0s/PerfPanel.lua",
    -- New in LibKa0s v1.75.0: the new major LibKa0s-Sim-1.0 (as of v1.77.0, Sim minor 2,
    -- SimTimeline minor 3, SimPanel minor 6). Nothing here adopts it.
    "libs/LibKa0s/Sim.lua",
    "libs/LibKa0s/SimTimeline.lua",
    "libs/LibKa0s/SimPanel.lua",
    -- New in LibKa0s v1.84.0: the step panel's renderer peeled out of SimPanel.lua (SimPanelRender minor 1).
    "libs/LibKa0s/SimPanelRender.lua",
}

-- Returns a loader closure bound to the repo root + the mock builder.
return function(root, mockBuilder)
    local function abs(rel) return root .. "/" .. rel end

    -- The addon's own files, in TOC order, derived rather than restated.
    local tocFiles = Loader.tocFiles(abs("WhatGroup.toc"))

    local sources = {}
    for _, rel in ipairs(LIBKA0S) do sources[#sources + 1] = { path = rel, lib = true } end
    for _, rel in ipairs(tocFiles) do sources[#sources + 1] = { path = rel, lib = false } end

    local compiled = {}
    local function chunkFor(rel)
        local c = compiled[rel]
        if c == nil then
            local err
            c, err = loadfile(abs(rel))
            if not c then
                error(("loadfile(%s) failed: %s"):format(rel, tostring(err)))
            end
            compiled[rel] = c
        end
        return c
    end

    --- Build one instance.
    ---
    --- opts.skip = { "<relative path>", ... } omits those files, which is how the degraded-install
    --- cases load the addon with the library genuinely ABSENT rather than by hand-stubbing the
    --- namespace member under test (testing-§8).
    ---
    --- opts.mock = function(mock) end runs against the fresh environment BEFORE any source is
    --- loaded, for the client-shape scenarios a post-hoc assignment cannot reach.
    ---
    --- opts.addonName = "<folder>" changes the FIRST VARARG the addon's own files are handed, which
    --- in the client is the folder the addon was installed into. It defaults to "WhatGroup" because
    --- that is what the folder is called; a case overrides it to prove a file reads the vararg
    --- rather than a literal it typed out, which is the only way that distinction is observable.
    ---
    --- opts.skin = "<skin key>" makes that skin this instance's client default skin
    --- (LibKa0s-Skin-1.0's DefaultSkin, so NS.DEFAULT_SKIN and skin.skin's default), set after the
    --- library loads and before the addon's first file. A case proving the defaults READ
    --- Skin:DefaultSkin() rather than a literal "ka0s" names a skin other than Ka0s Default
    --- (AD-DS-WG, skinning-§2): on Retail the two answers are otherwise the same string.
    local function build(opts)
        opts = opts or {}
        local skipSet = {}
        for _, rel in ipairs(opts.skip or {}) do skipSet[rel] = true end

        local mock = mockBuilder()
        if type(opts.mock) == "function" then opts.mock(mock) end
        local env = Loader.makeEnv(mock)
        local NS  = {}

        -- The kit's AceDB fake resolves a SavedVariables NAME against the REAL _G, so a previous
        -- instance's saved table would otherwise be adopted by this one.
        _G.WhatGroupDB = nil

        local skinChosen = opts.skin == nil
        for _, src in ipairs(sources) do
            if not skinChosen and not src.lib then
                skinChosen = true
                local Skin = mock.LibStub and mock.LibStub("LibKa0s-Skin-1.0", true)
                if Skin then
                    local key = opts.skin
                    Skin.DefaultSkin = function() return key end
                end
            end
            if not skipSet[src.path] then
                local chunk = chunkFor(src.path)
                setfenv(chunk, env)
                if src.lib then chunk() else chunk(opts.addonName or "WhatGroup", NS) end
            end
        end

        return NS, mock, mock
    end

    -- A callable table, so what the factory actually fed the loader is published beside it and
    -- tests/test_harness.lua can pin the derivation against a fresh read of the TOC (testing-§9).
    return setmetatable({
        sources  = sources,
        tocFiles = tocFiles,
        libFiles = LIBKA0S,
        root     = root,
    }, { __call = function(_, opts) return build(opts) end })
end
