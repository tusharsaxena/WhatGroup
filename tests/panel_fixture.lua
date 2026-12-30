-- tests/panel_fixture.lua — the settings-panel helpers tests/test_panel.lua and
-- tests/test_panel_rows.lua use: opening a panel in the client's two beats, finding a widget or a tab
-- button, and clicking a tab. Not a suite: each suite `dofile`s it and takes the members it needs as
-- locals, so the cases themselves read exactly as they did before the split.

local T = _G.WHATGROUP_TEST
local assertTrue = T.assertTrue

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

return {
    panels = panels,
    open = open,
    lastWidget = lastWidget,
    openGeneral = openGeneral,
    widget = widget,
    tabButton = tabButton,
    selectTab = selectTab,
}
