-- Daylight UI's profession window: the missing recipes in its own recipe list, greyed out at the
-- end of their category (a category with no learned recipe yet gets its heading too), a
-- "Missing recipes" chip after the list's chips to show or hide them, and while they show, a
-- "Learnable now" chip to keep to those the skill can learn now. Both work YoMissingRecipes's own
-- settings. Its search finds them; its Skill-ups, Have materials and Slot chips leave them out, as
-- they're about what you can make.
--
-- Daylight UI promises no call to add rows to that list, so this wraps its list's functions,
-- each checked first (without them Pane.lua docks a list beside the window instead):
--   DaylightUI.Craft.List.Render / Patch     the list read gets our rows before it's drawn
--   DaylightUI.Craft.List.Line               our rows drawn our way: greyed, our tooltip, a map pin
--   DaylightUI.Craft.List.First / ReportRows never pick ours, never hand ours to plugins as recipes
--   DaylightUI.Craft.List.LayoutChips        our chips after the others
--   DaylightUI.Craft.List.Matches            the search finds ours as YoMissingRecipes does
--   DaylightUI.Craft.Profit.Of               no profit for ours
-- reading DaylightUI.Craft.List.data / .order / .lines / .pane and DaylightUI.Craft.Data.

local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo = R.Yo
local L, YL = ns.L, R.Yo.L

local Inline = {}
R.Inline = Inline

local me = ns.me
local Craft = ns.DUI and type(ns.DUI.Craft) == "table" and ns.DUI.Craft or nil
local List = Craft and type(Craft.List) == "table" and Craft.List or nil
local NEEDS = { "Render", "Patch", "Line", "First", "ReportRows", "LayoutChips" }
local FILTERS = { "source", "learnableOnly", "showUnknown", "otherFaction" }
local TRIES = 6
local GAP, CHIP_H = 6, 24

local installed = false
local chip, nowChip
local prof
local drawnSkill
local tries = 0
local retrying = false

function Inline.Usable()
    if not (List and me and type(me.Wrap) == "function") then return false end
    for _, k in ipairs(NEEDS) do
        if type(List[k]) ~= "function" then return false end
    end
    return true
end

local function wanted() return R.Enabled() end
local function ours(r) return type(r) == "table" and r.yoMissing == true end

local function signature()
    local out = {}
    for _, key in ipairs(FILTERS) do out[#out + 1] = tostring(Yo.GetSetting(key)) end
    return table.concat(out, "|")
end

local function shownPane()
    local pane = List and List.pane
    if ns.IsFrame(pane) and pane:IsVisible() then return pane end
end

local function redraw()
    local pane = shownPane()
    if pane then List.Render(pane, true) end
end

-- The game hands the recipe list over a moment after the window opens: ask again then.
function Inline.Retry()
    if retrying or tries >= TRIES then return end
    tries = tries + 1
    retrying = true
    C_Timer.After(0.5, function()
        retrying = false
        redraw()
    end)
end

local function strip(data)
    if not data.yoAdded then return end
    local sections = data.sections
    for i = #sections, 1, -1 do
        local s = sections[i]
        if s.yoOnly then
            table.remove(sections, i)
        elseif s.yoFrom then
            for j = #s.recipes, s.yoFrom + 1, -1 do s.recipes[j] = nil end
            s.yoFrom = nil
        end
    end
    data.yoAdded = nil
end

local function before(a, b)
    if a.order ~= b.order then return a.order < b.order end
    return a.name < b.name
end

-- One of ours, shaped like Daylight UI's own recipes where its list reads them: no count, never
-- a skill-up, never made, so its chips for what you can make leave it out.
local function pseudo(info)
    local mats = {}
    for _, name in ipairs(Yo.Materials(info)) do mats[#mats + 1] = { name = name } end
    local data = type(Craft.Data) == "table" and Craft.Data or nil
    return {
        id = info.id, name = Yo.Name(info), icon = Yo.Icon(info),
        yoMissing = true, yo = info, sub = (Yo.Summary(info)),
        count = 0, free = false, favorite = false, disabled = false, enchant = false,
        canSkillUp = false, skillUps = 0, difficulty = data and data.TRIVIAL,
        mats = mats,
    }
end

local function inject(data)
    if type(data) ~= "table" or type(data.sections) ~= "table" then return end
    local sig = (wanted() and data.prof) and signature() or false
    if data.yoKey == sig then return end
    strip(data)
    data.yoKey = sig
    if not sig then return end
    local read, _, _, again = Yo.Read()
    if not read then
        data.yoKey = nil
        if again then Inline.Retry() end
        return
    end
    tries = 0
    prof = read.prof
    local now, later = Yo.Pick(read)

    local fav = type(Craft.Data) == "table" and Craft.Data.FAVORITES
    local favID = type(fav) == "table" and fav.id or nil
    local byKey = {}
    for _, s in ipairs(data.sections) do
        if s.id ~= nil and s.id ~= favID then byKey[s.id] = s end
    end
    local other = rawget(_G, "OTHER") or YL["Other"]
    local added = 0
    local function add(info)
        local key, name, order = 0, nil, nil
        if info.category then name, order = Yo.Category(info.category) end
        if name then
            key = info.category
        else
            name, order = other, 1e6
        end
        local s = byKey[key]
        if not s then
            s = { id = key, name = name, order = order, recipes = {}, yoOnly = true }
            local at = #data.sections + 1
            for i, o in ipairs(data.sections) do
                if o.id ~= favID and before(s, o) then
                    at = i
                    break
                end
            end
            table.insert(data.sections, at, s)
            byKey[key] = s
        elseif not s.yoOnly and not s.yoFrom then
            s.yoFrom = #s.recipes
        end
        s.recipes[#s.recipes + 1] = pseudo(info)
        added = added + 1
    end
    for _, info in ipairs(now) do add(info) end
    for _, info in ipairs(later) do add(info) end
    data.yoAdded = added > 0
end

local function infoOf(b)
    local r = b and b.lineSpec and b.lineSpec.recipe
    return ours(r) and r.yo or nil
end

local function tip(b) Yo.ShowTooltip(b, infoOf(b), prof, "right") end
local function click(b) Yo.Click(b, infoOf(b), "LeftButton") end
local function rightClick(b) Yo.Click(b, infoOf(b), "RightButton") end

-- A row frame is reused for any recipe: ours greys its icon and hides the corner (skill-up
-- chance, profit) Daylight UI may have drawn on it; one of Daylight UI's own gets its icon back.
local function mark(b, on)
    if on then
        b.yoMark = true
        if b.icon and b.icon.SetDesaturated then b.icon:SetDesaturated(true) end
        if b.chance then b.chance:Hide() end
        if b.profit then b.profit:Hide() end
    elseif b.yoMark then
        b.yoMark = nil
        if b.icon and b.icon.SetDesaturated then b.icon:SetDesaturated(false) end
    end
end

local function line(s, r)
    local C = ns.Colors()
    local info = r.yo
    local skill = prof and prof.skill or 0
    local short = info.learn > skill
    drawnSkill = skill
    local b = s:Line({
        recipe = r, icon = r.icon, text = r.name,
        color = short and C.OFF or C.LABEL,
        sub = r.sub, subColor = info.otherOnly and C.BAD or C.OFF,
        value = string.format(L["Skill %d"], info.learn), valueColor = short and C.BAD or C.LABEL,
        onClick = click, onRightClick = rightClick, tooltip = tip,
        id = "yo:" .. tostring(r.id),
    })
    if type(b) == "table" then mark(b, true) end
    return b
end

-- List.order without ours, for the calls that only know Daylight UI's own rows.
local function withOwnOrder(fn, ...)
    local order, lines = List.order, List.lines
    if type(order) ~= "table" or type(lines) ~= "table" then return fn(...) end
    local own = {}
    for _, id in ipairs(order) do
        local b = lines[id]
        if not (type(b) == "table" and b.yoMark) then own[#own + 1] = id end
    end
    if #own == #order then return fn(...) end
    List.order = own
    local ok, a = pcall(fn, ...)
    List.order = order
    if not ok then error(a, 0) end
    return a
end

local function learnableOnly() return Yo.GetSetting("learnableOnly") == true end

-- "Learnable now" only means something while the missing recipes show, so it hides with them.
local function paintChip()
    if chip then chip.SetOn(wanted()) end
    if nowChip then
        nowChip.SetOn(learnableOnly())
        nowChip:SetShown(wanted())
    end
end

local function makeChip(pane)
    chip = ns.Chip(pane, YL["Missing recipes"])
    chip.FitWidth()
    chip:SetScript("OnClick", R.Toggle)
    chip:HookScript("OnEnter", function(self)
        ns.Tooltip(self, YL["Missing recipes"], L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."])
    end)
    chip:HookScript("OnLeave", function() GameTooltip:Hide() end)

    nowChip = ns.Chip(pane, YL["Learnable now"])
    nowChip.FitWidth()
    nowChip:SetScript("OnClick", function() Yo.SetSetting("learnableOnly", not learnableOnly()) end)
    nowChip:HookScript("OnEnter", function(self)
        ns.Tooltip(self, YL["Learnable now"], YL["Only recipes your skill is high enough to learn."])
    end)
    nowChip:HookScript("OnLeave", function() GameTooltip:Hide() end)
    paintChip()
end

-- Our chips after the last of Daylight UI's, each first on a row of its own when it doesn't fit;
-- the list then starts under the last row.
local function placeChip(pane)
    if not ns.IsFrame(pane) then return end
    if not chip then makeChip(pane) end
    paintChip()
    local W = ns.DUI.Widgets
    local gap = type(W) == "table" and tonumber(W.CHIP_GAP) or GAP
    local h = type(W) == "table" and tonumber(W.CHIP_HEIGHT) or CHIP_H
    local last
    for _, b in ipairs({ pane.skill, pane.mats, pane.profit, pane.slot }) do
        if ns.IsFrame(b) and b:IsShown() then last = b end
    end
    if not last then return end
    local _, _, _, x, y = last:GetPoint(1)
    if type(x) ~= "number" or type(y) ~= "number" then return end
    local w = pane:GetWidth()
    if type(w) ~= "number" or w <= 0 then w = tonumber(List.W) or 300 end
    local edge = tonumber(List.EDGE) or 12
    local cx, cy, rows = x + last:GetWidth() + gap, y, 0
    for _, c in ipairs({ chip, nowChip }) do
        if c:IsShown() then
            c.FitWidth()
            if cx + c:GetWidth() > w - edge then
                cx, cy, rows = edge, cy - (h + gap), rows + 1
            end
            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", pane, "TOPLEFT", cx, cy)
            cx = cx + c:GetWidth() + gap
        end
    end
    if rows == 0 then return end
    local sf = type(pane.stack) == "table" and pane.stack.scroll
    if ns.IsFrame(sf) and type(sf.GetNumPoints) == "function" then
        for i = 1, sf:GetNumPoints() do
            local p, rel, rp, px, py = sf:GetPoint(i)
            if p == "TOPLEFT" and type(py) == "number" then
                sf:SetPoint(p, rel, rp, px, py - rows * (h + gap))
                break
            end
        end
    end
end

function Inline.Install()
    if installed or not Inline.Usable() then return installed end
    installed = true

    me.Wrap(List, "Render", function(original, pane, keepScroll)
        inject(List.data)
        return original(pane, keepScroll)
    end)

    me.Wrap(List, "Patch", function(original, pane)
        inject(List.data)
        local data = List.data
        if type(data) == "table" and data.yoAdded and prof and drawnSkill and drawnSkill ~= prof.skill then
            return false
        end
        return withOwnOrder(original, pane)
    end)

    me.Wrap(List, "Line", function(original, s, r, picked)
        if ours(r) then return line(s, r) end
        local b = original(s, r, picked)
        if type(b) == "table" and b.yoMark then mark(b, false) end
        return b
    end)

    me.Wrap(List, "ReportRows", function(original)
        return withOwnOrder(original)
    end)

    me.Wrap(List, "First", function(original)
        local data = List.data
        if not (type(data) == "table" and data.yoAdded) then return original() end
        local saved = {}
        for _, s in ipairs(data.sections) do
            if s.yoOnly then
                saved[s] = s.recipes
                s.recipes = {}
            elseif s.yoFrom then
                saved[s] = s.recipes
                local own = {}
                for i = 1, s.yoFrom do own[i] = s.recipes[i] end
                s.recipes = own
            end
        end
        local ok, id = pcall(original)
        for s, list in pairs(saved) do s.recipes = list end
        if not ok then error(id, 0) end
        return id
    end)

    me.Wrap(List, "LayoutChips", function(original, pane)
        original(pane)
        placeChip(pane)
    end)

    if type(List.Matches) == "function" then
        me.Wrap(List, "Matches", function(original, recipe, want)
            if ours(recipe) then
                return type(want) == "table" and type(want.word) == "string" and Yo.Matches(recipe.yo, want.word)
            end
            return original(recipe, want)
        end)
    end

    local Profit = Craft.Profit
    if type(Profit) == "table" and type(Profit.Of) == "function" then
        me.Wrap(Profit, "Of", function(original, r)
            if ours(r) then return nil end
            return original(r)
        end)
    end

    if ns.IsFrame(List.pane) then
        List.LayoutChips(List.pane)
        redraw()
    end
    return true
end

function Inline.Installed() return installed end

function Inline.Apply()
    if not installed then return end
    paintChip()
    if ns.IsFrame(List.pane) then List.LayoutChips(List.pane) end
    redraw()
end

-- Daylight UI reads its list again when the profession changes, and ours with it: only the
-- retries start over.
function Inline.Changed()
    tries = 0
end

function Inline.Toggle()
    if not installed then return false end
    R.Toggle()
    return true
end
