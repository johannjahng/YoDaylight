-- DaylightMogul's profession window: a "Missing recipes" chip beside its search box. On, the
-- recipe list's place shows the open profession's missing recipes instead (Mogul's search box
-- searches them too); off, Mogul's own list is back as it was. A page the player opens on
-- purpose, so it works whatever YoMissingRecipes's "Show missing recipes" says.
--
-- DaylightMogul promises plugins nothing for its profession window, so this reaches for its
-- frames, each checked first (without them Pane.lua docks a list beside the window instead):
--   DaylightMogulCraft.pages.recipes.list            the list pane (left of the window)
--     .search (an EditBox), .rarity, .chips, .slot    its search box and chips
--     the child with .icons and .unlearn              the profession spells row under the list
-- Mogul's own rows are only made see-through and covered while the chip is on, never changed.

local _, ns = ...
local R = ns.Recipes
if not R then return end
local Yo = R.Yo
local L, YL = ns.L, R.Yo.L

local Mogul = {}
R.Mogul = Mogul

local TOP = 76
local FOOT = 52
local GAP = 6

local pane
local chip, holder, view
local hidden = {}
local alphaHooked = {}
local guard = false
Mogul.on = false

local isFrame = ns.IsFrame

local function listPane()
    local win = rawget(_G, "DaylightMogulCraft")
    local pages = isFrame(win) and type(win.pages) == "table" and win.pages
    local page = pages and type(pages.recipes) == "table" and pages.recipes
    local p = page and page.list
    if not (isFrame(p) and isFrame(p.search) and isFrame(p.rarity) and type(p.chips) == "table") then return nil end
    if type(p.search.GetText) ~= "function" or type(p.search.HookScript) ~= "function" then return nil end
    return p
end

function Mogul.Window()
    local win = rawget(_G, "DaylightMogulCraft")
    if isFrame(win) and win:IsShown() then return win end
end

local function spellsRow(p)
    for _, c in ipairs({ p:GetChildren() }) do
        if type(c.icons) == "table" and c.unlearn ~= nil then return c end
    end
end

-- Measured: the list's top under the lowest chip, its bottom over the spells row.
local function place()
    local top, bottom = TOP, FOOT
    local pt, pb = pane:GetTop(), pane:GetBottom()
    if pt and pb then
        local lowest
        for _, c in pairs(pane.chips) do
            if isFrame(c) and c:IsShown() and c:GetBottom() and (not lowest or c:GetBottom() < lowest) then lowest = c:GetBottom() end
        end
        if isFrame(pane.slot) and pane.slot:IsShown() and pane.slot:GetBottom()
                and (not lowest or pane.slot:GetBottom() < lowest) then
            lowest = pane.slot:GetBottom()
        end
        if lowest then top = math.max(TOP - 10, pt - lowest + 8) end
        local row = spellsRow(pane)
        if row and row:GetTop() then bottom = row:GetTop() - pb + 14 end
    end
    holder:ClearAllPoints()
    holder:SetPoint("TOPLEFT", pane, "TOPLEFT", 0, -top)
    holder:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", 0, bottom)
end

-- Mogul fades its own rows in: held at none while ours show.
local function keepHidden(self)
    if guard or not (Mogul.on and hidden[self]) then return end
    if self:GetAlpha() ~= 0 then
        guard = true
        self:SetAlpha(0)
        guard = false
    end
end

local function hideList()
    local keep = { [pane.search] = true, [pane.rarity] = true, [chip] = true, [holder] = true }
    if isFrame(pane.slot) then keep[pane.slot] = true end
    for _, c in pairs(pane.chips) do keep[c] = true end
    local row = spellsRow(pane)
    if row then keep[row] = true end
    local list = { pane:GetChildren() }
    for _, fs in ipairs({ pane.empty, pane.note }) do list[#list + 1] = fs end
    for _, f in ipairs(list) do
        if isFrame(f) and not keep[f] then
            hidden[f] = true
            if not alphaHooked[f] then
                alphaHooked[f] = true
                hooksecurefunc(f, "SetAlpha", keepHidden)
            end
            guard = true
            f:SetAlpha(0)
            guard = false
        end
    end
end

local function showList()
    guard = true
    for f in pairs(hidden) do f:SetAlpha(1) end
    guard = false
    wipe(hidden)
end

local function paintChip()
    if chip then chip.SetOn(Mogul.on) end
end

function Mogul.Set(on)
    Mogul.on = on == true
    paintChip()
    if not (pane and holder) then return end
    if Mogul.on then
        place()
        hideList()
        holder:Show()
        view.ToTop()
        view.Soon(0)
    else
        holder:Hide()
        showList()
    end
end

local function build(p)
    pane = p
    chip = ns.Chip(pane, YL["Missing recipes"])
    chip.FitWidth()
    chip:SetPoint("RIGHT", pane.rarity, "LEFT", -GAP, 0)
    pane.search:SetPoint("RIGHT", chip, "LEFT", -GAP, 0)
    chip:SetScript("OnClick", function() Mogul.Set(not Mogul.on) end)
    chip:HookScript("OnEnter", function(self)
        ns.Tooltip(self, YL["Missing recipes"], L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."])
    end)
    chip:HookScript("OnLeave", function() GameTooltip:Hide() end)

    holder = CreateFrame("Frame", nil, pane)
    holder:SetFrameLevel(pane:GetFrameLevel() + 30)
    holder:EnableMouse(true)
    holder:Hide()
    view = Yo.NewListView(holder, { compact = true, searchText = function() return pane.search:GetText() end })
    view.frame:SetAllPoints(holder)
    pane.search:HookScript("OnTextChanged", function()
        if Mogul.on and holder:IsShown() then
            view.ToTop()
            view.Render()
        end
    end)
    if isFrame(pane.slot) then
        local function again() if Mogul.on and holder:IsShown() then place() end end
        pane.slot:HookScript("OnShow", again)
        pane.slot:HookScript("OnHide", again)
    end
    paintChip()
end

function Mogul.Install()
    if pane then return true end
    local p = listPane()
    if not p then return false end
    build(p)
    Mogul.Apply()
    return true
end

function Mogul.Installed() return pane ~= nil end

function Mogul.Apply()
    if pane then Mogul.Set(Mogul.on) end
end

function Mogul.ToTop() if view then view.ToTop() end end

function Mogul.Changed()
    if view and holder and holder:IsShown() then
        place()
        hideList()
        view.Soon(0.3)
    end
end

function Mogul.Toggle()
    if not pane then return false end
    Mogul.Set(not Mogul.on)
    return true
end
