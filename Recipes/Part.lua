local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo, Inline, Pane = R.Yo, R.Inline, R.Pane
local L = ns.L

local FILTERS = { source = true, learnableOnly = true }

local duiOpen = false

local function place()
    if duiOpen and not Inline.Installed() then Pane.ShowOnDaylight() end
end

local function changed()
    Inline.Changed()
    Pane.Changed()
end

local function apply()
    Inline.Apply()
    Pane.Apply()
end

local function toggle()
    R.Toggle()
    ns.Say(R.Enabled() and L["Missing recipes shown."] or L["Missing recipes hidden."])
end

local function enable()
    Yo.OnSettingChanged(function(key)
        if FILTERS[key] then Pane.ToTop() end
        apply()
        if key == "enabled" then place() end
    end)
    Inline.Install()

    local me = ns.me
    if me and type(me.On) == "function" then
        me.On("CraftShown", function()
            duiOpen = true
            place()
        end)
        me.On("CraftHidden", function() duiOpen = false end)
        me.On("CraftProfessionChanged", changed)
    end
    if me and type(me.RegisterCommand) == "function" then
        me.RegisterCommand("missingrecipes", toggle, L["Show or hide the missing recipes in the open profession window"])
    end

    local events = CreateFrame("Frame")
    for _, event in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED",
                             "NEW_RECIPE_LEARNED", "SKILL_LINES_CHANGED" }) do
        pcall(events.RegisterEvent, events, event)
    end
    events:SetScript("OnEvent", changed)
end

ns.parts[#ns.parts + 1] = { key = "recipes", Enable = enable }
