-- A list of the missing recipes docked beside the profession window, for when Inline.lua
-- can't find its way into it (as after an update of Daylight UI). It is the panel Daylight UI promises plugins (me.AttachCraftPane).

local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo = R.Yo

local Pane = {}
R.Pane = Pane

local WIDTH = 320

local duiView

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

function Pane.Apply()
    local on = R.Enabled()
    if duiView then
        duiView.frame:SetShown(on)
        if on then duiView.Soon(0) end
    end
end

function Pane.ToTop()
    if duiView then duiView.ToTop() end
end

function Pane.Changed()
    if duiView and duiView.frame:IsVisible() then duiView.Soon(0.3) end
end
