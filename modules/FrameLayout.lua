local addonName, NS = ...

-- modules/FrameLayout.lua -- the group-info popup's regions: the title bar, the field rows, the
-- secure teleport button with its icon, swipe and note, and the Close button. Peeled out of
-- modules/Frame.lua's buildFrame (WHATGROUP-R-14). modules/Frame.lua creates the window, sets its
-- OnHide and OnShow, and owns every state; this file only lays out what goes in it.
--
-- NOTHING HERE RUNS AT LOAD. Build is called from buildFrame, on the first show, for the taint
-- reason modules/Frame.lua's header gives: a secure button created during boot is what broke the
-- GameMenu's Logout.
--
-- The returns are the title bar and the Close button, two of the plain controls the combat soft hide
-- makes mouse-dead, `fields`, the table PopulateFields and the teleport configure write to, and
-- `marks`, the title bar's header marks (lock, settings, close), the rest of that mouse-dead set.
-- Test mode's amber strip, `f.testStrip` (buildStrip, below), is built by FrameLayout.MarkTest on
-- test mode's first start, and the one-shot preview's, `f.previewStrip`, by FrameLayout.MarkPreview
-- on the first preview; modules/Frame.lua shows and hides each through its Mark call.

local WhatGroup = NS.addon
local L         = NS.L

local LABEL_WIDTH  = 72
local yGap         = -18
local Look         = NS.FrameSkin     -- the popup's look (modules/FrameSkin.lua, loaded above)

local FrameLayout = {}
NS.FrameLayout = FrameLayout

-- THE TITLE BAR'S MARKS (LibKa0s#86, AD-86-WG; standalone-windows, *Title-bar controls*): settings ·
-- close, right-aligned, through LibKa0s-Widgets-1.0's W.HeaderButtons, one size, pitch and paint path
-- with every Ka0s window. `owner` is the folder, which is the launcher descriptor's `name`
-- (core/LauncherSetup.lua), so `settings` left nil opens WhatGroup's settings through the opener the
-- launcher registered (Core.OpenSettings). The close mark runs dismissPopup, the body the footer Close
-- and Escape run, never the strip's default bare f:Hide(): f parents a secure button, so a Hide in
-- combat is refused and blamed on the addon. Built through NS.MakeCloseButton, the one close wrapper.
-- NO hideOnSettings, ON PURPOSE (the popup does cover the top of the panel): it is the DIALOG-tier
-- notice made to sit above the Settings panel it is previewed from (docs/frame.md's Strata row), and
-- the gear is the way to that panel's Width/Height sliders and Test mode, which preview the popup
-- live and only work while it stays up. Hiding it would also not be a combat matter: the opener
-- refuses in combat on its own (settings/Slash.lua's OpenSettings). Confirmed or reversed by the
-- owner at POPUP-13; the reversal is `settings = function() dismissPopup(); open() end`.
-- A library-less install has no Widgets, so it draws no marks; the footer Close still closes.
--
-- THE LOCK MARK (AF-HDR-WG; standalone-windows, *Which marks a window owes*, v2.115.0): the popup is
-- this addon's primary window, so its header carries a lock beside settings and close, as an
-- `extras` entry (HeaderButtons has no lock of its own). Its click is WhatGroup:SlashToggleLock,
-- the one seam the launcher's Locked entry runs and `/wg lock` / `/wg unlock` write through (the
-- `locked` row's schema write), looked up at click time. HeaderButtons reads `icon` and `tip` once,
-- at build, so FrameLayout.PaintLock below re-textures the mark and resets its `__tip` from
-- profile.locked; the row's onChange (settings/Panel.lua) and the profile reload
-- (core/WhatGroup.lua) call it through WhatGroup:RefreshLockMark, so every surface repaints it.
local function isLocked()
    local pr = WhatGroup.db and WhatGroup.db.profile
    return (pr and pr.locked) and true or false
end

-- The mark shows the state (`lock` while locked, `unlock` while not); the tip says what a click does.
local function lockLook(locked)
    if locked then return "lock", L["Unlock the popup so it can be dragged"] end
    return "unlock", L["Lock the popup in place"]
end

local function buildMarks(f, titleBar, dismissPopup)
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    if not (W and type(W.HeaderButtons) == "function") then return nil end
    local icon, tip = lockLook(isLocked())
    return W.HeaderButtons(titleBar, {
        owner     = addonName,
        frame     = f,
        makeClose = NS.MakeCloseButton,
        close     = dismissPopup,
        extras    = {
            { key = "lock", icon = icon, glyph = "L", tip = tip,
              onClick = function() WhatGroup:SlashToggleLock() end },
        },
    })
end

--- Repaint the lock mark on `f` (the popup) from profile.locked: its art through the mark's own
--- SetArt (WidgetsHeader minor 3, which keeps GetArt and the crop in step; RV124A-WG), else through
--- NS.Icon on an older copy's mark, and its `__tip`, which the mark reads on each hover. A popup
--- without marks (no library) is left alone.
function FrameLayout.PaintLock(f)
    local hb = f and rawget(f, "headerButtons")
    local b = hb and hb.extras and hb.extras.lock
    if not b then return end
    local icon, tip = lockLook(isLocked())
    b.__tip = tip
    if not (type(b.SetArt) == "function" and b:SetArt(icon)) then
        local path = b.icon and NS.Icon(icon)
        if path then b.icon:SetTexture(path) end
    end
    -- The library's showTip reads `__tip` on OnEnter only, so a tip already up on the mark (the
    -- pointer still on it after a click) is re-shown with the new words. Not protected: safe in combat.
    local tipFrame = GameTooltip
    if tipFrame and type(tipFrame.IsOwned) == "function" and tipFrame:IsOwned(b) then
        local onEnter = b:GetScript("OnEnter")
        if onEnter then onEnter(b) end
    end
end

-- THE TEST STRIP (preview-mode, *Where the strip sits*; anti-pattern #97; TS-1 of
-- docs/test-sim/2026-12-09/): LibKa0s-Widgets-1.0's amber TestStrip, docked by the library directly
-- under the title bar (dock = "title"), never anchored here. While it shows, the body moves down by
-- strip:BodyOffset(), its height: placeBody re-hangs `content` off the bar, and the secure teleport
-- button follows its label through Look.AnchorTeleport, which queues itself to combat end (the
-- strip comes down at PLAYER_REGEN_DISABLED, when test mode ends). `content` is a plain frame with
-- no secure child, so its own re-anchor is legal in combat. Its right-click runs `endTest`, the same
-- end the checkbox's untick runs. A load with no Widgets library has no strip, so MarkTest puts the
-- mode word in the title instead (*One marker per mode on screen*).
--
-- THE PREVIEW STRIP (preview-mode, *A preview that is not the test mode wears the test strip*,
-- v2.129.0; TS2-1 of docs/test-sim/2026-12-16/): the one-shot preview (`/wg test notify`, the
-- panel's Test notification button) puts the sample on this window too, so it wears a second amber
-- strip, `f.previewStrip`, with its own line and an *End preview* right-click that runs the Close
-- button's body (dismissPopup), which ends the preview. A second strip rather than one re-labeled,
-- because the library fixes a strip's end label and onEnd at birth. Only one ever shows: a preview
-- ends test mode (ShowFrame), and test mode's start takes the strip down (startTestMode). Placed
-- like the test strip, in combat too: the alpha-only re-show of a soft-hidden popup can show it
-- there, and it is a plain frame. With no Widgets library MarkPreview puts a title word up instead.
--
-- EACH IS BUILT ON ITS MODE'S FIRST USE, not with the popup (AT-SF-1): the library's title dock
-- watches the window's OnShow and OnHide and re-anchors the strip on each, shown or not, so a strip
-- built with the popup charged every show and hide (the combat gate's flips included) three anchor
-- calls in a session that never used the mode (tests/perf.lua, combatGateFlipping).
local BODY_TOP = -8   -- content's gap under the title bar

local function stripOffset(s) return s and s:BodyOffset() or 0 end

local function placeBody(f)
    local content, bar = rawget(f, "wgContent"), rawget(f, "wgTitleBar")
    if not (content and bar) then return end
    -- Whichever strip shows; a hidden one answers 0, and both never show at once.
    local offset = math.max(stripOffset(rawget(f, "testStrip")), stripOffset(rawget(f, "previewStrip")))
    content:ClearAllPoints()
    content:SetPoint("TOPLEFT",     bar, "BOTTOMLEFT", 14, BODY_TOP - offset)
    content:SetPoint("BOTTOMRIGHT", f,   "BOTTOMRIGHT", -14, 44)
    Look.AnchorTeleport()
end

-- The two strips: the field on f each is stored at, its line, the f field holding its end, and its
-- right-click row's label. Both amber (kind "test"): a preview is placeholder data, not a sim.
local STRIPS = {
    testStrip    = { text = L["TEST MODE: sample group info, not a real group."],
                     onEnd = "wgEndTest", endLabel = L["End test mode"] },
    previewStrip = { text = L["PREVIEW: sample group info from a test notification, not a real group."],
                     onEnd = "wgEndPreview", endLabel = L["End preview"] },
}

local function buildStrip(f, key)
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    local titleBar = rawget(f, "wgTitleBar")
    if not (W and type(W.TestStrip) == "function" and titleBar) then return nil end
    local spec = STRIPS[key]
    f[key] = W.TestStrip(f, {
        kind = "test", text = spec.text,
        owner = addonName, onEnd = rawget(f, spec.onEnd), L = { END_TEST = spec.endLabel },
        dock = "title", titleBar = titleBar, window = f, onOffset = function() placeBody(f) end,
    })
    return f[key]
end

-- Show or hide one mode's marker on `f`: its strip, or with no Widgets library `word`, the title
-- word. The body is re-placed here as well as on the strip's own show and hide, because a strip on
-- a popup already off screen fires no OnHide.
local function mark(f, key, on, word)
    local s = f and (rawget(f, key) or (on and buildStrip(f, key)))
    if s then
        s:SetShown(on and true or false)
        placeBody(f)
    else
        word(on)
    end
end

--- Show or hide test mode's marker on `f`.
function FrameLayout.MarkTest(f, on) mark(f, "testStrip", on, Look.MarkTest) end

--- Show or hide the one-shot preview's marker on `f` (TS2-1).
function FrameLayout.MarkPreview(f, on) mark(f, "previewStrip", on, Look.MarkPreview) end

--- f is the popup, dismissPopup what the Close button runs, endTest what the test strip's
--- right-click runs.
function FrameLayout.Build(f, dismissPopup, endTest)
    -- The whole look comes from the owner's skin (skinning-§3): the window through NS.ApplySkin
    -- with the owner, which hands it to the skin's Shell, and every string and control through
    -- modules/FrameSkin.lua, which also repaints the title and re-anchors the secure button on a
    -- skin change. `f.title` is assigned first, below, because the Shell tints it, so the call sits
    -- after the header. No line is drawn under the title (R4-SEP of Ka0sAddonsCommonTasks
    -- docs/2026-11-03-SMOKE_ROUND4, the owner's "no separator line below header", every window like
    -- the Skin Tester's), so the popup carries no `f.divider`.

    -- Title bar (drag handle)
    local titleBar = CreateFrame("Frame", nil, f)
    titleBar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    titleBar:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    -- The build geometry is what a degraded install draws; with the library, Look.TitleBar (below)
    -- hands the bar to S.Header, which lays it on the skin's band (Shell's inset, title.height).
    titleBar:SetHeight(30)
    titleBar:EnableMouse(true)
    -- LOCKED IS READ AT DRAG TIME, not wired once: the checkbox is a plain profile value with no
    -- onChange, because there is nothing to apply -- the next mouse-down is where it takes effect.
    -- StopMovingOrSizing and the save still run unconditionally; both are harmless on a frame that
    -- never started moving, and guarding them would leave a drag that began before the lock was
    -- ticked stuck to the cursor.
    --
    -- REFUSED IN COMBAT, as ApplyFrameSize, ApplyFrameScale and ResetFramePosition are: the popup
    -- parents the secure teleport button, so moving it moves a protected child (WHG-1). The release
    -- stays unconditional for the reason above.
    titleBar:SetScript("OnMouseDown", function()
        local pr = WhatGroup.db and WhatGroup.db.profile
        if pr and pr.locked then return end
        if InCombatLockdown() then
            NS.Debug("Frame", "popup drag refused: in combat")
            return
        end
        f:StartMoving()
    end)
    titleBar:SetScript("OnMouseUp",   function()
        f:StopMovingOrSizing()
        NS.Windows.Save("popup", f)   -- persist geometry (WG-26)
    end)

    local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    titleText:SetPoint("CENTER", titleBar, "CENTER", 0, 0)
    Look.Title(titleText)
    f.title = titleText

    -- The marks before the header, which lays them on the band at the offsets they were laid at.
    local hb = buildMarks(f, titleBar, dismissPopup)

    -- Wear the shared skin for this owner (skinning-§1), now that the title it tints exists.
    NS.ApplySkin(f, nil, addonName)
    Look.TitleBar(f, titleBar, titleText, hb and hb.right)

    -- Content frame (plain, no scroll). Hung off the bar, so title.height moves it.
    local content = CreateFrame("Frame", nil, f)
    content:SetPoint("TOPLEFT",     titleBar, "BOTTOMLEFT", 14, BODY_TOP)
    content:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 44)
    -- What each strip's right-click runs: test mode's own end, and for the preview the Close
    -- button's body, which ends the preview with the popup (TS2-1).
    f.wgContent, f.wgTitleBar, f.wgEndTest, f.wgEndPreview = content, titleBar, endTest, dismissPopup

    -- Label builder
    local function MakeLabel(parent, anchor, yOffset, labelText, valueText)
        local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, yOffset)
        label:SetWidth(LABEL_WIDTH)
        label:SetText(labelText)
        Look.Label(label)
        label:SetJustifyH("LEFT")
        label:SetWordWrap(false)

        local value = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        value:SetPoint("TOPLEFT", label, "TOPLEFT", LABEL_WIDTH + 6, 0)
        -- One line that ends at the content frame's right edge, so a long title or instance path
        -- truncates there instead of running past the popup at a narrow width (LibKa0s#135 TS-SF-1).
        value:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
        value:SetWordWrap(false)
        value:SetJustifyH("LEFT")
        Look.Value(value, valueText or "")

        return label, value
    end

    local topAnchor = CreateFrame("Frame", nil, content)
    topAnchor:SetSize(1, 1)
    topAnchor:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -4)

    local lblGroup, valGroup = MakeLabel(content, topAnchor, 0,    L["Group:"],     "—")
    local lblInst,  valInst  = MakeLabel(content, lblGroup,  yGap, L["Instance:"],  "—")
    local lblType,  valType  = MakeLabel(content, lblInst,   yGap, L["Type:"],      "—")
    local lblLead,  valLead  = MakeLabel(content, lblType,   yGap, L["Leader:"],    "—")
    -- The signed-up role (WhatGroup#1). Always drawn: notify.showRole gates the chat row only.
    local lblRole,  valRole  = MakeLabel(content, lblLead,   yGap, L["Role:"],      "—")
    local lblStyle, valStyle = MakeLabel(content, lblRole,   yGap, L["Playstyle:"], "—")

    local lblPort = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lblPort:SetPoint("TOPLEFT", lblStyle, "BOTTOMLEFT", 0, yGap)
    lblPort:SetText(L["Teleport:"])
    Look.Label(lblPort)
    lblPort:SetJustifyH("LEFT")
    lblPort:SetWidth(LABEL_WIDTH)
    lblPort:SetWordWrap(false)

    -- Secure cast button — anonymous (no global name), parented directly to f, and anchored
    -- beside the Teleport label by modules/FrameSkin.lua (Look.Attach, below), which takes the
    -- offset from the label's rendered position and takes it again when a skin's font moves it.
    local teleportBtn = CreateFrame("Button", nil, f, "SecureActionButtonTemplate")
    teleportBtn:SetSize(24, 24)
    -- BOTH edges are required, and this comment is the reason. WG-R-05 offered two resolutions —
    -- "register one click edge" OR "document the PreClick gate as the reason both are needed" —
    -- and this is the second one, taken on measured in-game evidence.
    --
    -- A bare SecureActionButtonTemplate with type="macro" does NOT run its macro on the down
    -- edge. Blizzard's own action buttons cast on down because they opt into it; this button
    -- inherits none of that, so "AnyUp" is the edge that actually executes `/cast`.
    -- Registering "AnyDown" alone is SILENT failure with no Lua error: the button still receives
    -- the down edge — the PreClick trace (modules/Frame.lua) proves it, by printing — and nothing is cast.
    -- That regression shipped once, in [M4-24], on the reasoned-but-never-tested premise that two
    -- registered edges meant two casts per press. In the client it means one cast, on the up edge.
    --
    -- The PreClick trace gates on `down` precisely so that carrying both edges still yields
    -- exactly one debug line per press. That gate is what makes the second edge free.
    teleportBtn:RegisterForClicks("AnyUp", "AnyDown")
    teleportBtn:Hide()
    Look.Attach({ frame = f, title = titleText, label = lblPort, button = teleportBtn,
                  labelWidth = LABEL_WIDTH })

    local teleportIcon = teleportBtn:CreateTexture(nil, "ARTWORK")
    teleportIcon:SetAllPoints()

    -- The icon's edge is the skin's (S.IconBorder), handed the Texture and never the secure button:
    -- a skin switch repaints in combat, so the library draws on a plain child it makes, which shows,
    -- hides and dims with the button and takes no mouse.
    Look.IconEdge(teleportIcon)

    -- The swipe has no Lua-side repeat: the Cooldown widget animates engine-side once armed, so it
    -- costs the addon no OnUpdate and no timer of its own. The note's countdown beside the button
    -- is the one repeating thing in the addon, the ratified cooldown ticker (modules/Frame.lua's stopCooldownTicker;
    -- the reasoning is in docs/performance.md and the performance-§12 register row). The
    -- numbers are hidden because at 24px they are unreadable, and the note carries the figure.
    local teleportSwipe = CreateFrame("Cooldown", nil, teleportBtn, "CooldownFrameTemplate")
    teleportSwipe:SetAllPoints()
    teleportSwipe:SetHideCountdownNumbers(true)

    -- Sits beside the button rather than on it, for the same reason: a readable sentence at the
    -- popup's own font size, where a 24px overlay would be a smear. Anchored to the Teleport label
    -- (a plain frame region) rather than to the secure button, whose anchoring is restricted.
    local teleportNote = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    teleportNote:SetPoint("TOPLEFT", lblPort, "TOPLEFT", LABEL_WIDTH + 6 + 24 + 8, -6)
    teleportNote:SetJustifyH("LEFT")
    Look.Note(teleportNote)
    teleportNote:Hide()

    -- (No content:SetHeight here — content's TOPLEFT and BOTTOMRIGHT
    -- anchors fully determine its size, so a SetHeight call would be a
    -- no-op overridden by the anchors.)

    -- Close button
    local closeBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    closeBtn:SetSize(90, 24)
    closeBtn:SetPoint("BOTTOM", f, "BOTTOM", 0, 12)
    closeBtn:SetText(L["Close"])
    -- Goes through hidePopup for the reason spelled out at ApplyFrameVisibility: f parents a
    -- SecureActionButtonTemplate button, so f:Hide() is refused in combat and calling it anyway
    -- raised ADDON_ACTION_BLOCKED naming this addon. The press is remembered instead and honored
    -- the moment the lockdown lifts, which is the closest thing to "close" the client permits.
    closeBtn:SetScript("OnClick", dismissPopup)
    Look.Button(closeBtn)   -- after the script: the primitive HookScripts its hover pair

    local marks = {}
    if hb then
        marks[#marks + 1] = hb.extras.lock
        marks[#marks + 1] = hb.settings
        marks[#marks + 1] = hb.close
    end

    return titleBar, closeBtn, {
        group        = valGroup,
        instance     = valInst,
        type         = valType,
        leader       = valLead,
        role         = valRole,
        playstyle    = valStyle,
        teleportBtn   = teleportBtn,
        teleportIcon  = teleportIcon,
        teleportSwipe = teleportSwipe,
        teleportNote  = teleportNote,
    }, marks
end
