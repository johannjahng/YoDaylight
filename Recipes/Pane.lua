-- A list of the missing recipes docked beside the profession window, for when Inline.lua or
-- Mogul.lua can't find their way into it (as after an update of Daylight UI or DaylightMogul).
-- On Daylight UI's window it is the panel Daylight UI promises plugins (me.AttachCraftPane).

local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo = R.Yo

local Pane = {}
R.Pane = Pane

local WIDTH = 320
local GAP = 2
local BACKDROP = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
}

local duiView, mogulFrame, mogulView

function Pane.ShowOnDaylight()
    local me = ns.me
    if not (me and type(me.AttachCraftPane) == "function") then return false end
    local ok, f = pcall(me.AttachCraftPane, WIDTH)
    if not (ok and ns.IsFrame(f)) then return false end
    if not duiView then
        duiView = Yo.NewListView(f, {})
        duiView.frame:SetAllPoints(f)
    end
    Pane.Apply()
    return true
end

function Pane.ShowOnMogul(win)
    if not mogulFrame then
        mogulFrame = CreateFrame("Frame", "YoDaylightRecipesPane", win, "BackdropTemplate")
        mogulFrame:EnableMouse(true)
        if mogulFrame.SetBackdrop then mogulFrame:SetBackdrop(BACKDROP) end
        mogulView = Yo.NewListView(mogulFrame, {})
        mogulView.frame:SetAllPoints(mogulFrame)
    elseif mogulFrame:GetParent() ~= win then
        mogulFrame:SetParent(win)
    end
    mogulFrame:ClearAllPoints()
    mogulFrame:SetPoint("TOPLEFT", win, "TOPRIGHT", GAP, 0)
    mogulFrame:SetPoint("BOTTOMLEFT", win, "BOTTOMRIGHT", GAP, 0)
    mogulFrame:SetWidth(WIDTH)
    mogulFrame.on = true
    Pane.Apply()
end

function Pane.HideOnMogul()
    if mogulFrame then
        mogulFrame.on = false
        mogulFrame:Hide()
    end
end

function Pane.Apply()
    local on = R.Enabled()
    if duiView then
        duiView.frame:SetShown(on)
        if on then duiView.Soon(0) end
    end
    if mogulFrame then
        mogulFrame:SetShown(on and mogulFrame.on)
        if on and mogulFrame.on then mogulView.Soon(0) end
    end
end

function Pane.ToTop()
    if duiView then duiView.ToTop() end
    if mogulView then mogulView.ToTop() end
end

function Pane.Changed()
    if duiView and duiView.frame:IsVisible() then duiView.Soon(0.3) end
    if mogulFrame and mogulFrame:IsVisible() then mogulView.Soon(0.3) end
end
