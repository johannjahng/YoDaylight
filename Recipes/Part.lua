local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo, Inline, Mogul, Pane = R.Yo, R.Inline, R.Mogul, R.Pane
local L, YL = ns.L, R.Yo.L

local FILTERS = { source = true, learnableOnly = true, showUnknown = true, otherFaction = true }

local duiOpen = false

local function place()
    if duiOpen then
        if Inline.Installed() then return end
        Pane.ShowOnDaylight()
        return
    end
    local mogul = Mogul.Window()
    if mogul then
        if Mogul.Install() then return Pane.HideOnMogul() end
        return Pane.ShowOnMogul(mogul)
    end
end

local function placeSoon()
    for _, wait in ipairs({ 0.1, 0.4, 1 }) do C_Timer.After(wait, place) end
end

local function changed()
    Inline.Changed()
    Mogul.Changed()
    Pane.Changed()
end

local function apply()
    Inline.Apply()
    Mogul.Apply()
    Pane.Apply()
end

local function toggle()
    if Mogul.Window() and not duiOpen and Mogul.Toggle() then return end
    R.Toggle()
    ns.Say(R.Enabled() and L["Missing recipes shown."] or L["Missing recipes hidden."])
end

local function enable()
    Yo.OnSettingChanged(function(key)
        if FILTERS[key] then
            Mogul.ToTop()
            Pane.ToTop()
        end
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
    events:SetScript("OnEvent", function(_, event)
        if event == "TRADE_SKILL_SHOW" then placeSoon() end
        changed()
    end)
end

ns.parts[#ns.parts + 1] = { key = "recipes", Enable = enable }
