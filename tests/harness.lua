-- Headless test: stubs the WoW client, loads YoMissingRecipes with the real recipe data and
-- YoMissingSkills, stands in for Daylight UI's profession list and Skills page, DaylightMogul's
-- profession window and the QuestieDB YoMissingSkills reads its trainers from, and exercises
-- YoDaylight. The stand-ins are small models of what YoDaylight
-- reads and wraps, written from what those addons do, not from their code.
--
-- usage, from the repository root:
--   luajit tests/harness.lua <YoMissingRecipes> <YoMissingSkills> [locale] [faction] [mode]
-- mode: dui (default), duifallback, mogul, mogulfallback, nodui (DaylightMogul without Daylight UI),
-- recipesonly and skillsonly (Daylight UI with only that Yo addon), none (Daylight UI with neither)

local USAGE = "usage: luajit tests/harness.lua <YoMissingRecipes> <YoMissingSkills> [locale] [faction] [mode]"
local ymrDir = assert(arg[1], USAGE)
local ymsDir = assert(arg[2], USAGE)
local dataDir = ymrDir .. "/YoMissingRecipes_Data"
LOCALE, FACTION = arg[3] or "zhTW", arg[4] or "Horde"
local MODE = arg[5] or "dui"
local MOGUL_ON = MODE == "mogul" or MODE == "mogulfallback" or MODE == "nodui"
local DUI_ON = MODE ~= "nodui"
local HAVE_YMR = MODE ~= "skillsonly" and MODE ~= "none"
local HAVE_YMS = MODE ~= "recipesonly" and MODE ~= "none"

local function check(cond, ...)
    if not cond then
        local parts = {}
        for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
        error(table.concat(parts, " "), 2)
    end
end

TIMERS = {}
local function runTimers()
    for _ = 1, 30 do
        if #TIMERS == 0 then return end
        local list = TIMERS
        TIMERS = {}
        for _, fn in ipairs(list) do fn() end
    end
end

---------------------------------------------------------------- frames
local registry = {}
local Frame = {}
Frame.__index = function(_, k)
    local v = rawget(Frame, k)
    if v ~= nil then return v end
    if type(k) == "string" and k:match("^%u") then return function() end end
    return nil
end
function Frame:Show()
    local was = self:IsVisible()
    self._shown = true
    local s = self._scripts and self._scripts.OnShow
    if s and not was then s(self) end
end
function Frame:Hide() self._shown = false end
function Frame:SetShown(v) if v then self:Show() else self:Hide() end end
function Frame:IsShown() return self._shown ~= false end
function Frame:IsVisible()
    if self._shown == false then return false end
    local p = self._parent
    if p and p ~= UIParent then return p:IsVisible() end
    return true
end
function Frame:SetParent(p)
    local old = self._parent
    if old and old._children then
        for i, c in ipairs(old._children) do
            if c == self then table.remove(old._children, i) break end
        end
    end
    self._parent = p
    if p then
        p._children = p._children or {}
        table.insert(p._children, self)
    end
end
function Frame:GetParent() return self._parent end
function Frame:GetChildren() return unpack(self._children or {}) end
function Frame:SetWidth(w) self._w = w end
function Frame:SetHeight(h) self._h = h end
function Frame:SetSize(w, h) self._w, self._h = w, h end
function Frame:GetWidth() return self._w or 280 end
function Frame:GetHeight() return self._h or 400 end
function Frame:SetScript(k, fn) self._scripts = self._scripts or {}; self._scripts[k] = fn end
function Frame:GetScript(k) return self._scripts and self._scripts[k] end
function Frame:HookScript(k, fn)
    self._scripts = self._scripts or {}
    local old = self._scripts[k]
    self._scripts[k] = function(...) if old then old(...) end fn(...) end
end
function Frame:SetText(t)
    check(t == nil or type(t) == "string", "SetText with", type(t))
    self._text = t
    local s = self.kind == "EditBox" and self._scripts and self._scripts.OnTextChanged
    if s then s(self, true) end
end
function Frame:GetText() return self._text end
function Frame:GetStringWidth() return 7 * #(self._text or "") end
function Frame:GetStringHeight() return 14 end
function Frame:GetFontString() return self._fs end
function Frame:GetObjectType() return self.kind end
function Frame:CreateTexture() return setmetatable({ kind = "Texture", _parent = self }, Frame) end
function Frame:CreateFontString() return setmetatable({ kind = "FontString", _parent = self }, Frame) end
function Frame:SetTextColor(r, g, b)
    check(type(r) == "number" and type(g) == "number" and type(b) == "number", "bad color")
    self._color = { r, g, b }
end
function Frame:SetChecked(v) self._checked = v end
function Frame:GetChecked() return self._checked end
function Frame:ClearAllPoints() self._points = {} end
function Frame:SetPoint(a, rel, rp, x, y)
    if type(rel) == "number" then rel, rp, x, y = self._parent, a, rel, rp end
    if type(rp) == "number" then rp, x, y = a, rp, x end
    check(rel ~= self, "anchored to itself")
    self._points = self._points or {}
    for i, p in ipairs(self._points) do
        if p[1] == a then table.remove(self._points, i) break end
    end
    table.insert(self._points, { a, rel, rp, x or 0, y or 0 })
end
function Frame:GetNumPoints() return #(self._points or {}) end
function Frame:GetPoint(i)
    local p = (self._points or {})[i or 1]
    if p then return p[1], p[2], p[3], p[4], p[5] end
end
function Frame:SetAllPoints(rel) check(rel ~= self, "anchored to itself"); self._points = { { "ALL", rel } } end
function Frame:RegisterEvent(e) self._events = self._events or {}; self._events[e] = true end
function Frame:Click(button) local s = self._scripts and self._scripts.OnClick; if s then s(self, button or "LeftButton") end end
function Frame:Enter() local s = self._scripts and self._scripts.OnEnter; if s then s(self) end end
function Frame:SetAlpha(a) self._alpha = a end
function Frame:GetAlpha() return self._alpha or 1 end
function Frame:SetFrameLevel(n) self._level = n end
function Frame:GetFrameLevel() return self._level or 1 end
function Frame:LockHighlight() self._lit = true end
function Frame:UnlockHighlight() self._lit = false end
function Frame:SetDesaturated(v) self._desat = v end
function Frame:GetVerticalScroll() return self._vs or 0 end
function Frame:SetVerticalScroll(v) self._vs = v end

local TEMPLATES = {
    SearchBoxTemplate = function(f) f.Instructions = f:CreateFontString() end,
    WowStyle1DropdownTemplate = function() end,
    UICheckButtonTemplate = function() end,
    UIPanelScrollFrameTemplate = function() end,
    UIPanelButtonTemplate = function(f) f._fs = f:CreateFontString(); f.SetText = function(self, t) self._fs:SetText(t) end end,
    InputBoxTemplate = function() end,
    BackdropTemplate = function() end,
}

function CreateFrame(kind, name, parent, template)
    if template then check(TEMPLATES[template], "unknown template", template) end
    local f = setmetatable({ kind = kind, name = name, template = template }, Frame)
    if parent then f:SetParent(parent) end
    if template then TEMPLATES[template](f) end
    registry[#registry + 1] = f
    if name then _G[name] = f end
    return f
end
UIParent = setmetatable({ kind = "Frame" }, Frame)

function hooksecurefunc(t, name, fn)
    local orig = t[name]
    check(type(orig) == "function", "hook of a missing function", name)
    rawset(t, name, function(...) local r = { orig(...) }; fn(...); return unpack(r) end)
end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function geterrorhandler() return function(e) error(e, 0) end end

local tipLines = {}
GameTooltip = setmetatable({ kind = "GameTooltip" }, Frame)
function GameTooltip:SetText(t) check(type(t) == "string", "tooltip title"); tipLines = { t } end
function GameTooltip:AddLine(t) check(type(t) == "string", "tooltip line not a string"); tipLines[#tipLines + 1] = t end
function GameTooltip:AddDoubleLine(a, b) tipLines[#tipLines + 1] = tostring(a) .. "  ||  " .. tostring(b) end
function GameTooltip:SetItemByID(id) tipLines = { "item:" .. id } end

---------------------------------------------------------------- game API
local function color(r, g, b) return { GetRGB = function() return r, g, b end } end
HIGHLIGHT_FONT_COLOR, NORMAL_FONT_COLOR, DISABLED_FONT_COLOR = color(1, 1, 1), color(1, 0.82, 0), color(0.5, 0.5, 0.5)
RED_FONT_COLOR, GREEN_FONT_COLOR = color(1, 0.1, 0.1), color(0.1, 1, 0.1)
GetLocale = function() return LOCALE end
GetTime = function() return 0 end
UnitFactionGroup = function() return FACTION end
UnitLevel = function() return 60 end
IsShiftKeyDown = function() return false end
IsPlayerSpell = function() return false end
strtrim = function(s) return (string.gsub(string.gsub(s, "^%s+", ""), "%s+$", "")) end
C_Timer = { After = function(_, fn) TIMERS[#TIMERS + 1] = fn end,
            NewTimer = function(_, fn) TIMERS[#TIMERS + 1] = fn; return {} end }
C_Spell = { GetSpellName = function(id) return "Spell" .. id end, GetSpellTexture = function() return 1 end,
            GetSpellLink = function(id) return "|Hspell:" .. id .. "|h[x]|h" end }
C_Item = { GetItemNameByID = function(id) return "Item" .. id end, GetItemIconByID = function() return 2 end,
           GetItemInfo = function(id) return "n", "|Hitem:" .. id .. "|h[x]|h" end }
C_Map = {
    GetMapInfo = function(id) return { name = "Map" .. id } end,
    GetBestMapForUnit = function() return 1454 end,
    GetPlayerMapPosition = function() return { GetXY = function() return 0.5, 0.5 end } end,
    GetWorldPosFromMapPos = function(map, v)
        local cont = (map == 1454 or map == 1411 or map == 1413) and 1 or 0
        return cont, { GetXY = function() return v.x * 1000 + map, v.y * 1000 end }
    end,
    CanSetUserWaypointOnMap = function() return true end,
    SetUserWaypoint = function(p) LASTPIN = p end,
}
CreateVector2D = function(x, y) return { x = x, y = y } end

-- QuestieDB, which YoMissingSkills asks who the trainers are and where they stand: a few NPCs,
-- placed by AreaID, and its AreaID-to-uiMapID table as Lua source, as the real one keeps it.
local QDB_NPCS = {
    [11865] = { name = "Buliwyf Stonehand", sides = "A", flags = 19, title = "Weapon Master",
                spawns = { [1537] = { { 61.2, 89.5 } } } },
    [2704] = { name = "Hanashi", sides = "H", flags = 19, title = "Weapon Master", spawns = { [1637] = { { 81.5, 19.6 } } } },
    [11868] = { name = "Sayoc", sides = "H", flags = 19, title = "Weapon Master", spawns = { [1637] = { { 81.7, 19.6 } } } },
    [4732] = { name = "Randal Hunter", sides = "A", flags = 17, title = "Horse Riding Instructor",
               spawns = { [12] = { { 84.3, 64.9 } } } },
    [4752] = { name = "Kildar", sides = "H", flags = 17, title = "Wolf Riding Instructor", spawns = { [1637] = { { 69.4, 13.1 } } } },
    [1001] = { name = "Medic", sides = "AH", flags = 17, title = "First Aid Trainer", spawns = { [1637] = { { 50, 50 } } } },
}
local QDB = { Enum = { npcFlags = { TRAINER = 16 } }, Npc = {}, Support = {} }
function QDB.Npc.Exists(id) return QDB_NPCS[id] ~= nil end
function QDB.Npc.name(id) return QDB_NPCS[id] and QDB_NPCS[id].name end
function QDB.Npc.friendlyToFaction(id) return QDB_NPCS[id] and QDB_NPCS[id].sides end
function QDB.Npc.spawns(id) return QDB_NPCS[id] and QDB_NPCS[id].spawns end
function QDB.Npc.GetAllIds()
    local ids = {}
    for id in pairs(QDB_NPCS) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end
function QDB.Npc.GetRaw(id, key)
    local n = QDB_NPCS[id]
    return n and (key == "npcFlags" and n.flags or key == "subName" and n.title) or nil
end
function QDB.Support.Get(name)
    if name ~= "ZoneDB" then return nil end
    return { private = { areaIdToUiMapId = "return { [12] = 1429, [1537] = 1455, [1637] = 1454 }" } }
end
GetLibQuestieDB = function(contract) return contract == 6 and QDB or nil end
UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { m = m, x = x, y = y } end }
C_SuperTrack = { SetSuperTrackedUserWaypoint = function() end }
C_Reputation = { GetFactionDataByID = function(id) return { name = "Faction" .. id, reaction = 5 } end }
C_QuestLog = { GetTitleForQuestID = function() return nil end, RequestLoadQuestByID = function() end }
C_CurrencyInfo = { GetCoinTextureString = function(c) return c .. "c" end }
C_TooltipInfo = { GetHyperlink = function() return { lines = {} } end }
for i = 1, 8 do _G["FACTION_STANDING_LABEL" .. i] = "Standing" .. i end
CHAT = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) CHAT[#CHAT + 1] = m end }
SlashCmdList = {}

PROF, KNOWN, CATS = nil, {}, {}
C_TradeSkillUI = {
    GetBaseProfessionInfo = function() return PROF end,
    GetChildProfessionInfo = function() return nil end,
    GetAllRecipeIDs = function() local t = {} for id in pairs(KNOWN) do t[#t + 1] = id end table.sort(t) return t end,
    GetRecipeInfo = function(id) return { recipeID = id, learned = KNOWN[id] == true, name = "Spell" .. id,
        categoryID = CATS[id], difficulty = id % 3, maxTrivialLevel = id % 7, itemLevel = 1 } end,
    GetCategoryInfo = function(id)
        if not id or id == 999999 then return nil end
        return { categoryID = id, name = "Cat" .. id, uiOrder = id % 97 }
    end,
    IsTradeSkillLinked = function() return false end,
    IsTradeSkillGuild = function() return false end,
    IsNPCCrafting = function() return false end,
    IsDataSourceChanging = function() return false end,
}

local function readToc(dir, name)
    local files = {}
    for line in io.lines(dir .. "/" .. name .. ".toc") do
        line = line:gsub("\r", "")
        if line ~= "" and not line:match("^#") then files[#files + 1] = (line:gsub("\\", "/")) end
    end
    return files
end
local DIRS = { YoMissingRecipes = ymrDir, YoMissingSkills = ymsDir, YoDaylight = "." }
C_AddOns = {
    GetAddOnMetadata = function(name, key)
        local dir = DIRS[name]
        check(dir, "metadata of", name)
        for line in io.lines(dir .. "/" .. name .. ".toc") do
            local value = line:gsub("\r", ""):match("^## " .. key .. ": (.+)$")
            if value then return value end
        end
    end,
    IsAddOnLoaded = function() return false end,
    LoadAddOn = function(name)
        check(name == "YoMissingRecipes_Data", "unexpected LoadAddOn", name)
        local ns2 = {}
        for _, f in ipairs(readToc(dataDir, "YoMissingRecipes_Data")) do
            assert(loadfile(dataDir .. "/" .. f))("YoMissingRecipes_Data", ns2)
        end
        return true
    end,
}

local function fire(event, ...)
    for _, f in ipairs(registry) do
        if f._events and f._events[event] then f._scripts.OnEvent(f, event, ...) end
    end
end

---------------------------------------------------------------- YoMissingRecipes
local ymr, Yo, YL = {}, nil, nil
if HAVE_YMR then
    for _, f in ipairs(readToc(ymrDir, "YoMissingRecipes")) do
        assert(loadfile(ymrDir .. "/" .. f))("YoMissingRecipes", ymr)
    end
    fire("ADDON_LOADED", "YoMissingRecipes")
    Yo = YoMissingRecipes
    check(type(Yo) == "table" and type(Yo.NewListView) == "function", "YoMissingRecipes has no API: use its API branch")
    YL = Yo.L
end

---------------------------------------------------------------- YoMissingSkills
-- A warrior's skill lines, as the game lists them: a header's skillID is its category, and a
-- collapsed header's lines are left out.
local function line(id, name, cat, rank, max)
    return { skillID = id, name = name, skillLineCategoryID = cat, rank = rank, maxRank = max,
             isHeader = false, isChild = false, description = name .. " text" }
end
local function header(id, name) return { skillID = id, name = name, isHeader = true, isChild = false } end
local function warriorLines(secondary)
    local list = { header(11, "Professions"), line(171, "Alchemy", 11, 50, 75) }
    if secondary then list[#list + 1] = header(9, "Secondary Skills"); list[#list + 1] = line(185, "Cooking", 9, 10, 75) end
    for _, l in ipairs({ header(6, "Weapon Skills"), line(43, "Swords", 6, 20, 100), line(162, "Unarmed", 6, 5, 100),
            line(95, "Defense", 6, 100, 100), header(7, "Class Skills"), line(26, "Arms", 7, 1, 1),
            header(8, "Armor Proficiencies"), line(415, "Cloth", 8, 1, 1), line(414, "Leather", 8, 1, 1),
            line(413, "Mail", 8, 1, 1), line(433, "Shield", 8, 1, 1), header(10, "Languages"),
            line(109, "Orcish", 10, 300, 300) }) do
        list[#list + 1] = l
    end
    return list
end
SKILL_LINES = warriorLines(true)
local function visibleLines()
    local out, skip = {}, false
    for _, l in ipairs(SKILL_LINES) do
        if l.isHeader then
            skip = l.isCollapsed == true
            out[#out + 1] = l
        elseif not skip then
            out[#out + 1] = l
        end
    end
    return out
end
C_SkillInfo = {
    GetNumSkillLines = function() return #visibleLines() end,
    GetSkillLineInfo = function(i)
        local l = visibleLines()[i]
        if not l then return nil end
        local c = {}
        for k, v in pairs(l) do c[k] = v end
        c.isCollapsed = l.isCollapsed == true
        return c
    end,
    GetSkillLineInfoByID = function(id)
        for _, l in ipairs(SKILL_LINES) do
            if l.skillID == id and not l.isHeader then return l end
        end
    end,
    CollapseSkillHeader = function(i) visibleLines()[i].isCollapsed = true end,
    ExpandSkillHeader = function(i) visibleLines()[i].isCollapsed = false end,
}
UnitClass = function() return "Warrior", "WARRIOR" end
UnitRace = function() if FACTION == "Horde" then return "Orc", "Orc" end return "Human", "Human" end
InCombatLockdown = function() return false end

local Skill
if HAVE_YMS then
    local yms = {}
    for _, f in ipairs(readToc(ymsDir, "YoMissingSkills")) do
        assert(loadfile(ymsDir .. "/" .. f))("YoMissingSkills", yms)
    end
    fire("ADDON_LOADED", "YoMissingSkills")
    Skill = YoMissingSkills
    check(type(Skill) == "table" and type(Skill.GetMissing) == "function", "YoMissingSkills has no API")
end

---------------------------------------------------------------- Daylight UI's recipe list
local List = { W = 300, EDGE = 12, CHIPS_Y = 40, TOP = 70, chipOn = { skill = false, mats = false } }
local Profit = { Of = function() return { profit = 100 } end }
local pool, used = {}, {}
RENDERS, PROFITS, REPORTED = 0, {}, {}

local DUI_WINDOW = CreateFrame("Frame", nil, UIParent)
DUI_WINDOW:Hide()
local DUI_PANE = CreateFrame("Frame", nil, DUI_WINDOW)
DUI_PANE:SetWidth(300)

local S = {}
function S:Line(spec)
    local b = table.remove(pool)
    if not b then
        b = CreateFrame("Button", nil, DUI_PANE)
        b.icon = b:CreateTexture()
        b.chance = b:CreateFontString()
        b.profit = b:CreateFontString()
    end
    b.lineSpec = spec
    b:Show()
    used[#used + 1] = b
    return b
end

function List.Matches(r, want)
    if want.lo then return false end
    if string.find(string.lower(r.name), want.word, 1, true) then return true end
    for _, m in ipairs(r.mats or {}) do
        if m.name and string.find(string.lower(m.name), want.word, 1, true) then return true end
    end
    return false
end
local function keep(r)
    if List.chipOn.skill and not (r.canSkillUp and r.difficulty ~= 3) then return false end
    if List.chipOn.mats and not (r.count > 0 or r.free) then return false end
    if List.filter and not List.Matches(r, List.filter) then return false end
    return true
end
function List.Line(s, r)
    local b = s:Line({ recipe = r, icon = r.icon, text = r.name, sub = r.sub, value = tostring(r.count), id = "recipe:" .. r.id })
    b.icon:SetDesaturated(false)
    b.chance:Show()
    return b
end
function List.Render(pane)
    pane = pane or List.pane
    for _, b in ipairs(used) do
        b:Hide()
        pool[#pool + 1] = b
    end
    used = {}
    List.lines, List.order, List.heads = {}, {}, {}
    RENDERS = RENDERS + 1
    for _, section in ipairs(List.data.sections) do
        local shown = {}
        for _, r in ipairs(section.recipes) do
            if keep(r) then shown[#shown + 1] = r end
        end
        if #shown > 0 then
            List.heads[#List.heads + 1] = section
            for _, r in ipairs(shown) do
                PROFITS[r.id] = Profit.Of(r)
                local b = List.Line(S, r, false)
                List.lines[r.id] = b
                List.order[#List.order + 1] = r.id
            end
        end
    end
    List.ReportRows()
end
function List.Patch()
    for _, id in ipairs(List.order or {}) do
        if not List.data.byID[id] then return false end
    end
    return true
end
function List.ReportRows()
    REPORTED = {}
    for _, id in ipairs(List.order or {}) do REPORTED[#REPORTED + 1] = id end
end
function List.First()
    for _, s in ipairs(List.data.sections) do
        for _, r in ipairs(s.recipes) do
            if keep(r) then return r.id end
        end
    end
end
function List.LayoutChips(pane)
    local x, row = List.EDGE, 0
    for _, b in ipairs({ pane.skill, pane.mats, pane.profit, pane.slot }) do
        if b:IsShown() then
            b.FitWidth()
            local bw = b:GetWidth()
            if x > List.EDGE and x + bw > pane:GetWidth() - List.EDGE then x, row = List.EDGE, row + 1 end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", pane, "TOPLEFT", x, -(List.CHIPS_Y + row * 30))
            x = x + bw + 6
        end
    end
    pane.stack.scroll:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, -(List.TOP + row * 30))
end
if MODE == "duifallback" then List.LayoutChips = nil end

-- What Daylight UI's own read of the list holds: the known recipes, by category, with the first
-- one a favorite.
local function readOwn()
    local data = { prof = { id = PROF.professionID, name = PROF.professionName }, sections = {}, byID = {} }
    local bySection = {}
    local ids = C_TradeSkillUI.GetAllRecipeIDs()
    for i, id in ipairs(ids) do
        local fav = i == 1
        local key = fav and "favorites" or (CATS[id] or 0)
        local s = bySection[key]
        if not s then
            local info = not fav and CATS[id] and C_TradeSkillUI.GetCategoryInfo(CATS[id])
            s = { id = key, name = fav and "Favorites" or (info and info.name or "Other"),
                  order = fav and -1 or (info and info.uiOrder or 1e6), recipes = {} }
            bySection[key] = s
            data.sections[#data.sections + 1] = s
        end
        local r = { id = id, name = "Spell" .. id, icon = 1, count = id % 3, free = false, canSkillUp = true,
                    difficulty = id % 4, mats = { { name = "Item" .. (id + 1) } }, sub = "" }
        s.recipes[#s.recipes + 1] = r
        data.byID[id] = r
    end
    table.sort(data.sections, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        return a.name < b.name
    end)
    return data
end

local function makeChip(parent, text)
    local b = CreateFrame("Button", nil, parent)
    b.text = b:CreateFontString()
    b.text:SetText(text)
    function b.FitWidth() b:SetWidth(20 + 7 * #text) end
    function b.SetOn(on) b.on = on end
    b.FitWidth()
    return b
end

---------------------------------------------------------------- Daylight UI's Skills page
-- One list: professions and secondary skills first, then the rest; a click on a header folds it
-- the game's way, a click on a row picks it and the pane on the right shows the pick's name and
-- text.
CHAR = { Skills = {}, List = { PANE_PAD = 14 }, Window = {} }
local Page, CList, CWin = CHAR.Skills, CHAR.List, CHAR.Window
local LEFT_CATS, HIDDEN_CATS = { [11] = true, [9] = true }, { [7] = true }
function Page.Read()
    local out = {}
    for i = 1, C_SkillInfo.GetNumSkillLines() do
        local l = C_SkillInfo.GetSkillLineInfo(i)
        out[#out + 1] = { index = i, id = l.skillID, name = l.name, desc = l.description, header = l.isHeader,
                          child = l.isChild, category = l.isHeader and l.skillID or l.skillLineCategoryID,
                          rank = l.rank or 0, max = l.maxRank or 0, modifier = 0, collapsed = l.isCollapsed }
    end
    return out
end
function Page.Columns(lines)
    local left, right, into, skip = {}, {}, nil, false
    for _, l in ipairs(lines) do
        if l.header then
            into = LEFT_CATS[l.category] and left or right
            skip = HIDDEN_CATS[l.category] == true
            if not skip then into[#into + 1] = { kind = "head", key = "h" .. l.index, text = l.name, folded = l.collapsed, data = l } end
            if l.collapsed then skip = true end
        elseif not skip and into then
            into[#into + 1] = { kind = "row", key = "s" .. l.name, text = l.name, indent = 0, data = l,
                                right = l.max > 1 and (l.rank .. " / " .. l.max) or nil }
        end
    end
    return left, right
end
function Page.ShowPane(page)
    local P, s = page.pane, nil
    for _, item in ipairs(page.list.items) do
        if item.kind == "row" and item.key == page.list.selectedKey then s = item.data end
    end
    P:SetShown(s ~= nil)
    if not s then return end
    P.title:SetText(s.name)
    P.bar:SetShown(s.max > 1)
    P.body:SetText(s.desc or "")
end
function Page.Refresh(page)
    local left, right = Page.Columns(Page.Read())
    for _, item in ipairs(right) do left[#left + 1] = item end
    local L, found = page.list, false
    for _, item in ipairs(left) do if item.key == L.selectedKey then found = true end end
    if not found then
        L.selectedKey = nil
        for _, item in ipairs(left) do if item.kind == "row" then L.selectedKey = item.key break end end
    end
    L.items = left
    Page.ShowPane(page)
end
function CList.Click(L, item)
    if item.kind == "head" then return L.opts.onFold(item) end
    L.selectedKey = item.key
    L.opts.onPick(item)
end
function CWin.Refresh()
    C_Timer.After(0, function()
        local w = CHAR.window
        if w and w.current == "skills" then Page.Refresh(w.pages.skills) end
    end)
end
SKILLS_PAGE = nil
do
    local P = CreateFrame("Frame", nil, UIParent)
    P.title, P.body = P:CreateFontString(), P:CreateFontString()
    P.bar = CreateFrame("StatusBar", nil, P)
    local page = { pane = P }
    page.list = { items = {}, opts = {
        onFold = function(item)
            local l = item.data
            if l.collapsed then C_SkillInfo.ExpandSkillHeader(l.index) else C_SkillInfo.CollapseSkillHeader(l.index) end
            CWin.Refresh()
        end,
        onPick = function() Page.ShowPane(page) end,
    } }
    SKILLS_PAGE = page
    CHAR.window = { current = "skills", pages = { skills = page } }
end

local duiEvents, COMMANDS, WRAPS = {}, {}, {}, {}
local REGISTERED, CRAFT_PANE
if DUI_ON then
    local me = {
        Wrap = function(tbl, name, fn)
            local orig = tbl[name]
            check(type(orig) == "function", "wrap of a missing function", name)
            tbl[name] = function(...) return fn(orig, ...) end
            WRAPS[name] = true
        end,
        On = function(event, fn)
            duiEvents[event] = duiEvents[event] or {}
            table.insert(duiEvents[event], fn)
        end,
        RegisterCommand = function(word, fn, help)
            check(type(help) == "string" and help ~= "", "command help")
            COMMANDS[word] = fn
            return true
        end,
        AttachCraftPane = function(width)
            CRAFT_PANE = CRAFT_PANE or CreateFrame("Frame", nil, DUI_WINDOW)
            CRAFT_PANE:SetWidth(width)
            return CRAFT_PANE
        end,
    }
    DaylightUI = {
        API = {
            major = 1, minor = 28,
            For = function(name) check(name == "YoDaylight", "API.For", name); return me end,
            Chip = makeChip,
            Colors = function() return { OFF = { 0.5, 0.5, 0.5 }, LABEL = { 0.7, 0.7, 0.7 }, BAD = { 1, 0, 0 } } end,
        },
        Widgets = { CHIP_GAP = 6, CHIP_HEIGHT = 24 },
        Craft = { Data = { TRIVIAL = 3, FAVORITES = { id = "favorites", name = "Favorites", order = -1 } },
                  List = List, Profit = Profit },
    }
    -- Registering would give YoDaylight a section in Daylight UI's options window.
    function DaylightUI:RegisterPlugin() REGISTERED = true end
    function DaylightUI:RegisterModule() REGISTERED = true end
    DUI_PANE.skill = makeChip(DUI_PANE, "Skill-ups")
    DUI_PANE.mats = makeChip(DUI_PANE, "Have materials")
    DUI_PANE.profit = makeChip(DUI_PANE, "Profit")
    DUI_PANE.profit:Hide()
    DUI_PANE.slot = makeChip(DUI_PANE, "Slot")
    DUI_PANE.slot:Hide()
    DUI_PANE.stack = { scroll = CreateFrame("ScrollFrame", nil, DUI_PANE) }
    List.pane = DUI_PANE
    if List.LayoutChips then List.LayoutChips(DUI_PANE) end
    DaylightUI.Char = CHAR
end
local function fireDUI(event, ...)
    for _, fn in ipairs(duiEvents[event] or {}) do fn(...) end
end

---------------------------------------------------------------- DaylightMogul's profession window
local MOGUL_ROWS = {}
local function buildMogul()
    local win = CreateFrame("Frame", "DaylightMogulCraft", UIParent)
    local pane = CreateFrame("Frame", nil, win)
    win.pages = { recipes = { list = pane } }
    pane.search = CreateFrame("EditBox", nil, pane)
    pane.search._text = ""
    pane.rarity = CreateFrame("Button", nil, pane)
    if MODE ~= "mogulfallback" then
        pane.chips = { skill = CreateFrame("Button", nil, pane), mats = CreateFrame("Button", nil, pane) }
    end
    pane.slot = CreateFrame("Button", nil, pane)
    pane.slot:Hide()
    local spells = CreateFrame("Frame", nil, pane)
    spells.icons, spells.unlearn = {}, pane:CreateFontString()
    for i = 1, 5 do MOGUL_ROWS[i] = CreateFrame("Button", nil, pane) end
    pane.empty, pane.note = pane:CreateFontString(), pane:CreateFontString()
    return win, pane, spells
end

---------------------------------------------------------------- Daylight UI's naming rules
-- Every title, the localized ones too, ends in "(DaylightUI Plugin)"; the addon sits under the
-- "DaylightUI Plugins" heading in a group of its own; its folder isn't named like Daylight UI's.
do
    local titles, category, group = 0, nil, nil
    for line in io.lines("YoDaylight.toc") do
        line = line:gsub("\r", "")
        local key, value = line:match("^## ([%w%-]+): (.+)$")
        if key and key:match("^Title") then
            titles = titles + 1
            local bare = value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^(.-)%s+%(DaylightUI Plugin%)$")
            check(bare and bare ~= "", key, "doesn't end in (DaylightUI Plugin):", value)
        end
        check(not (key and key:match("^Category%-")), "a translated Category leaves the plugins' heading")
        if key == "Category" then category = value end
        if key == "Group" then group = value end
    end
    check(titles > 0 and category == "DaylightUI Plugins" and group == "YoDaylight", "Category or Group", category, group)
    check(not ("YoDaylight"):lower():find("^daylightui_"), "a folder named like Daylight UI's")
end

---------------------------------------------------------------- YoDaylight
local before = {}
for k in pairs(_G) do before[k] = true end
local yd = {}
for _, f in ipairs(readToc(".", "YoDaylight")) do
    assert(loadfile(f))("YoDaylight", yd)
end
local L = yd.L
if not DUI_ON then check(DaylightUI == nil, "Daylight UI stand-in present") end
fire("PLAYER_LOGIN")
check(not REGISTERED, "registered with Daylight UI: an options section of its own")
for k in pairs(_G) do
    check(before[k] or k == "YoDaylightRecipesPane", "YoDaylight left a global:", k)
end

---------------------------------------------------------------- what's bridged
-- Each Yo addon is bridged when it's there, and only then.
-- (in duifallback Daylight UI's recipe list lacks a function, so it's left alone)
check((WRAPS.Render ~= nil) == (HAVE_YMR and MODE ~= "duifallback") or not DUI_ON, "recipe list wrapped", WRAPS.Render)
check((COMMANDS.missingrecipes ~= nil) == HAVE_YMR or not DUI_ON, "recipe command")
check((WRAPS.Columns ~= nil) == (HAVE_YMS and DUI_ON), "Skills page wrapped", WRAPS.Columns)
if not HAVE_YMR and not HAVE_YMS then
    check(next(WRAPS) == nil and next(COMMANDS) == nil and next(duiEvents) == nil, "bridged something with no Yo addon")
end

---------------------------------------------------------------- Daylight UI's Skills page
local function skillItems()
    runTimers()
    return SKILLS_PAGE.list.items
end
local function ourSkills(group)
    local out = {}
    for i, item in ipairs(skillItems()) do
        local e = type(item.data) == "table" and item.data.yoSkill
        if e and (not group or e.group == group) then out[#out + 1] = { at = i, item = item, e = e } end
    end
    return out
end
local function headOf(items, i)
    for j = i - 1, 1, -1 do
        if items[j].kind == "head" and (items[j].indent or 0) == 0 then return items[j] end
    end
end
local function holder()
    for _, c in ipairs({ SKILLS_PAGE.pane:GetChildren() }) do
        if c.heading then return c end
    end
end
local function shownPlaces(h)
    local n = 0
    for _, b in ipairs(h.places) do if b:IsShown() then n = n + 1 end end
    return n
end

if HAVE_YMS and DUI_ON then
    CWin.Refresh()
    local groups = { secondary = 9, weapons = 6, armor = 8 }
    local total = 0
    for _, grp in ipairs(Skill.GROUPS) do
        local want = #Skill.GetMissing(grp.key)
        local mine = ourSkills(grp.key)
        check(#mine == want, "Skills page", grp.key, #mine, want)
        local items = skillItems()
        for _, m in ipairs(mine) do
            local h = headOf(items, m.at)
            check(h and h.data.category == groups[grp.key], "under the wrong header", m.e.key)
            local nextItem = items[m.at + 1]
            check(not nextItem or nextItem.data.yoSkill or (nextItem.kind == "head" and (nextItem.indent or 0) == 0),
                "not at the end of its group", m.e.key)
            local status, short = Skill.GetStatus(m.e)
            check(m.item.right == short and m.item.color and m.item.rightColor, "row look", m.e.key)
        end
        total = total + want
    end
    check(total > 3 and #ourSkills("weapons") > 0 and #ourSkills("armor") > 0, "too few missing skills", total)

    -- a collapsed group shows none of ours; Daylight UI's own fold still works
    local weaponsHead
    for _, item in ipairs(skillItems()) do if item.kind == "head" and item.data.category == 6 then weaponsHead = item end end
    CList.Click(SKILLS_PAGE.list, weaponsHead)
    check(#ourSkills("weapons") == 0, "ours under a collapsed group")
    for _, item in ipairs(skillItems()) do if item.kind == "head" and item.data.category == 6 then weaponsHead = item end end
    CList.Click(SKILLS_PAGE.list, weaponsHead)
    check(#ourSkills("weapons") == #Skill.GetMissing("weapons"), "ours after unfolding")

    -- picking ours: Daylight UI's pane shows its name and text, ours who teaches it
    local clicked = 0
    for _, key in ipairs({ "weapons", "armor", "secondary" }) do
        local m = ourSkills(key)[1]
        if m then
            CList.Click(SKILLS_PAGE.list, m.item)
            local P, h = SKILLS_PAGE.pane, holder()
            local t = Skill.GetTeachers(m.e)
            local _, _, long = Skill.GetStatus(m.e)
            check(P:IsShown() and P.title:GetText() == m.e.name and P.body:GetText() == long, "pane text", key)
            check(h and h:IsShown() and h.heading:GetText() == t.heading, "who teaches it", key)
            check(shownPlaces(h) == math.min(#t.places, 9), "trainers shown", key, shownPlaces(h), #t.places)
            if #t.places > 0 then
                LASTPIN = nil
                h.places[1]:Click()
                check(LASTPIN and LASTPIN.m == t.places[1].map, "trainer click didn't mark", key)
                h.places[1]:Enter()
                check(tipLines[1] == t.places[1].name, "trainer tooltip", key)
                clicked = clicked + 1
            end
        end
    end
    check(clicked > 0, "no trainer to click")
    -- picking one of Daylight UI's own: our part of the pane goes
    for _, item in ipairs(skillItems()) do
        if item.kind == "row" and item.key == "sSwords" then CList.Click(SKILLS_PAGE.list, item) end
    end
    check(SKILLS_PAGE.pane.title:GetText() == "Swords" and not holder():IsShown(), "own pick after ours")

    -- learning a weapon changes no skill line by itself: the page redraws
    local before = #ourSkills("weapons")
    table.insert(SKILL_LINES, 4, line(44, "Axes", 6, 1, 100))
    fire("SPELLS_CHANGED")
    check(#ourSkills("weapons") == before - 1, "page not redrawn after learning", before, #ourSkills("weapons"))

    -- with no secondary skill learned, ours come under a header of our own, which folds
    SKILL_LINES = warriorLines(false)
    CWin.Refresh()
    local items, ownHead = skillItems(), nil
    for i, item in ipairs(items) do
        if item.kind == "head" and type(item.data) == "table" and item.data.yoHead then ownHead = i end
    end
    local n = #Skill.GetMissing("secondary")
    check(ownHead and items[ownHead].text == Skill.L.SECONDARY_HEAD and #ourSkills("secondary") == n, "own header")
    check(items[ownHead + n + 1] and items[ownHead + n + 1].data.category == 6, "own header not before Weapon Skills")
    CList.Click(SKILLS_PAGE.list, items[ownHead])
    check(#ourSkills("secondary") == 0 and skillItems()[ownHead].folded == true, "own header didn't fold")
    CList.Click(SKILLS_PAGE.list, skillItems()[ownHead])
    check(#ourSkills("secondary") == n, "own header didn't open")
    print("Daylight UI Skills page: rows, folds, pane, trainers", total)
end
if not HAVE_YMR then
    print("OK")
    return
end

---------------------------------------------------------------- the professions
local catOf, g = {}, nil
ymr.Data.Load()
g = YoMissingRecipesData.tables
for id, row in pairs(g.Recipes) do catOf[id] = (g.ShelfSpellCats and g.ShelfSpellCats[id]) or row[6] end
local function knowUnder(line, skill)
    local list = {}
    for id, row in pairs(g.Recipes) do
        if row[1] == line and (g.AutomaticRecipes[id] or (row[2][1] or 0) < skill) then list[#list + 1] = id end
    end
    return list
end
local function setProfession(line, skill)
    PROF = { professionID = line, professionName = "Prof" .. line, skillLevel = skill, maxSkillLevel = 300 }
    KNOWN, CATS = {}, {}
    for _, id in ipairs(knowUnder(line, 75)) do KNOWN[id] = true; CATS[id] = catOf[id] end
end
local function expected(search)
    local read = Yo.Read()
    local now, later = Yo.Pick(read, search)
    return #now + #later, now, later
end
local function inside(f, root)
    while f do
        if f == root then return true end
        f = f._parent
    end
end
local function viewRows(root)
    local n = 0
    for _, f in ipairs(registry) do
        if f.kind == "Button" and f.info and f:IsVisible() and inside(f, root) then n = n + 1 end
    end
    return n
end

---------------------------------------------------------------- Daylight UI
local function openDUI(line, skill)
    setProfession(line, skill)
    DUI_WINDOW:Show()
    fire("TRADE_SKILL_SHOW")
    fireDUI("CraftShown")
    fireDUI("CraftProfessionChanged", line)
    List.data = readOwn()
    List.Render(DUI_PANE)
    runTimers()
end
local function closeDUI()
    DUI_WINDOW:Hide()
    fireDUI("CraftHidden")
end
local function oursDrawn()
    local out = {}
    for _, b in ipairs(used) do
        if b.lineSpec.recipe.yoMissing then out[#out + 1] = b end
    end
    return out
end

if MODE == "dui" then
    check(WRAPS.Render and WRAPS.Patch and WRAPS.Line and WRAPS.First and WRAPS.ReportRows and WRAPS.LayoutChips
        and WRAPS.Matches and WRAPS.Of, "not every list function wrapped")
    local total = 0
    for _, line in ipairs({ 164, 165, 171, 197, 202, 333, 185, 129, 186 }) do
        openDUI(line, 150)
        local want = expected()
        local drawn = oursDrawn()
        check(#drawn == want, "profession", line, "rows", #drawn, "expected", want)
        -- After the learned recipes of their category; headings of their own never before Favorites.
        for _, s in ipairs(List.data.sections) do
            local seen = false
            for _, r in ipairs(s.recipes) do
                if r.yoMissing then seen = true else check(not seen, "a learned recipe after a missing one") end
            end
        end
        check(List.data.sections[1].id == "favorites", "a heading before Favorites")
        for i = 2, #List.data.sections do
            local a, b = List.data.sections[i - 1], List.data.sections[i]
            if a.id ~= "favorites" then check(a.order < b.order or (a.order == b.order and a.name <= b.name), "headings out of order") end
        end
        for _, b in ipairs(drawn) do
            local info = b.lineSpec.recipe.yo
            check(b.lineSpec.value == string.format(L["Skill %d"], info.learn), "skill text")
            check(b.icon._desat == true and not b.chance:IsShown(), "our row not greyed")
            check(PROFITS[b.lineSpec.recipe.id] == nil, "a profit for ours")
        end
        local first = List.First()
        check(first == nil or List.data.byID[first], "First picked one of ours")
        for _, id in ipairs(REPORTED) do check(List.data.byID[id], "one of ours reported to plugins") end
        local order = #List.order
        check(List.Patch(DUI_PANE) == true and #List.order == order, "Patch didn't keep the order")
        total = total + #drawn
        closeDUI()
        print(string.format("profession %d: %d missing rows", line, #drawn))
    end
    check(total > 400, "too few rows", total)

    openDUI(171, 150)
    local all = #oursDrawn()

    -- a skill point: Patch hands over to a full draw so the colors change
    PROF.skillLevel = 160
    List.data = readOwn()
    check(List.Patch(DUI_PANE) == false, "Patch kept rows drawn at another skill")
    PROF.skillLevel = 150
    List.data = readOwn()
    List.Render(DUI_PANE)

    -- the tooltip and the clicks
    local b = oursDrawn()[1]
    b.lineSpec.tooltip(b)
    check(#tipLines > 3, "short tooltip")
    LASTPIN = nil
    b.lineSpec.onClick(b)
    check(LASTPIN or #CHAT > 0, "click did nothing")

    -- Daylight UI's own rows get their look back on a reused frame
    Yo.SetSetting("enabled", false)
    check(#oursDrawn() == 0, "rows after Show missing recipes went off")
    for _, f in ipairs(used) do check(f.icon._desat == false, "own row left greyed") end
    Yo.SetSetting("enabled", true)
    check(#oursDrawn() == all, "rows after Show missing recipes came on")

    -- our chips after the others, each on a row of its own when it doesn't fit
    local chip, nowChip
    for _, c in ipairs({ DUI_PANE:GetChildren() }) do
        if c.text and c.text:GetText() == YL["Missing recipes"] then chip = c end
        if c.text and c.text:GetText() == YL["Learnable now"] then nowChip = c end
    end
    check(chip and chip:IsShown() and chip.on == true, "no chip")
    check(nowChip and nowChip:IsShown() and nowChip.on == Yo.GetSetting("learnableOnly"), "no Learnable now chip")
    DUI_PANE:SetWidth(600)
    List.LayoutChips(DUI_PANE)
    local _, _, _, x, y = chip:GetPoint(1)
    local _, _, _, mx, my = DUI_PANE.mats:GetPoint(1)
    check(y == my and x == mx + DUI_PANE.mats:GetWidth() + 6, "chip not after Have materials")
    local _, _, _, nx, ny = nowChip:GetPoint(1)
    if x + chip:GetWidth() + 6 + nowChip:GetWidth() <= 600 - List.EDGE then
        check(ny == y and nx == x + chip:GetWidth() + 6, "Learnable now chip not after Missing recipes", nx, ny)
    else
        check(nx == List.EDGE and ny == y - 30, "Learnable now chip didn't wrap", nx, ny)
    end
    DUI_PANE:SetWidth(200)
    List.LayoutChips(DUI_PANE)
    _, _, _, x, y = chip:GetPoint(1)
    local _, _, _, _, ownY = DUI_PANE.mats:GetPoint(1)
    local ownRows = (-ownY - List.CHIPS_Y) / 30
    local _, _, _, _, sy = DUI_PANE.stack.scroll:GetPoint(1)
    _, _, _, nx, ny = nowChip:GetPoint(1)
    local besides = List.EDGE + chip:GetWidth() + 6 + nowChip:GetWidth() <= 200 - List.EDGE
    local rows = besides and 1 or 2
    check(x == List.EDGE and y == ownY - 30, "chip didn't wrap", x, y)
    if besides then
        check(ny == y and nx == x + chip:GetWidth() + 6, "Learnable now chip not beside Missing recipes", nx, ny)
    else
        check(nx == List.EDGE and ny == y - 30, "Learnable now chip didn't wrap", nx, ny)
    end
    check(sy == -(List.TOP + 30 * (ownRows + rows)), "list not under our chips", sy)
    DUI_PANE:SetWidth(300)
    List.LayoutChips(DUI_PANE)
    -- the chip is YoMissingRecipes's own "Show missing recipes", and stays to turn it back on;
    -- "Learnable now" hides with the missing recipes, and the list moves up into its place
    chip:Click()
    check(Yo.GetSetting("enabled") == false and #oursDrawn() == 0 and chip.on == false and chip:IsShown(), "chip click off")
    check(not nowChip:IsShown(), "Learnable now chip without missing recipes")
    DUI_PANE:SetWidth(200)
    List.LayoutChips(DUI_PANE)
    _, _, _, _, sy = DUI_PANE.stack.scroll:GetPoint(1)
    check(sy == -(List.TOP + 30 * (ownRows + 1)), "a row left for the hidden Learnable now chip", sy)
    DUI_PANE:SetWidth(300)
    chip:Click()
    check(Yo.GetSetting("enabled") == true and #oursDrawn() == all and chip.on == true, "chip click on")
    check(nowChip:IsShown(), "Learnable now chip didn't come back")

    -- "Learnable now" is YoMissingRecipes's own filter: a click flips it, and a change made
    -- elsewhere shows on the chip
    local was = Yo.GetSetting("learnableOnly")
    nowChip:Click()
    check(Yo.GetSetting("learnableOnly") == not was and nowChip.on == not was, "Learnable now chip click")
    local flipped = #oursDrawn()
    check(flipped == expected() and flipped ~= all, "rows after Learnable now flipped", flipped, all)
    if was then check(flipped > all, "Learnable now off didn't show more") end
    for _, b in ipairs(oursDrawn()) do
        check(not Yo.GetSetting("learnableOnly") or b.lineSpec.recipe.yo.learn <= 150, "a recipe needing more skill drawn")
    end
    Yo.SetSetting("learnableOnly", was)
    check(nowChip.on == was and #oursDrawn() == all, "Learnable now set elsewhere")

    -- Daylight UI's chips for what you can make leave ours out
    List.chipOn.mats = true
    List.Render(DUI_PANE)
    check(#oursDrawn() == 0, "ours under Have materials")
    List.chipOn.mats = false

    -- the search finds ours as YoMissingRecipes does (made items too, not only names and materials),
    -- for a recipe its filters let through: by default, only those the skill can learn now
    local word
    for _, list in ipairs({ Yo.Pick(Yo.Read(), "") }) do
        for _, info in ipairs(list) do
            if not word and info.product then word = string.lower("Item" .. info.product) end
        end
    end
    List.filter = { word = word }
    List.Render(DUI_PANE)
    local found = 0
    local now, later = Yo.Pick(Yo.Read(), "")
    for _, list in ipairs({ now, later }) do
        for _, info in ipairs(list) do
            if Yo.Matches(info, word) then found = found + 1 end
        end
    end
    check(found > 0 and #oursDrawn() == found, "search", word, #oursDrawn(), found)
    List.filter = { lo = 1, hi = 10 }
    List.Render(DUI_PANE)
    check(#oursDrawn() == 0, "ours in a level search")
    List.filter = nil
    List.Render(DUI_PANE)

    -- YoMissingRecipes's own filters, set where it keeps them, show here at once
    Yo.SetSetting("source", "vendor")
    check(#oursDrawn() == expected() and #oursDrawn() < all, "rows after the source changed")
    Yo.SetSetting("source", "all")
    check(#oursDrawn() == all, "rows after the source changed back")

    -- /dui missingrecipes
    COMMANDS.missingrecipes("")
    check(Yo.GetSetting("enabled") == false and #oursDrawn() == 0, "command didn't hide")
    check(CHAT[#CHAT]:find(L["Missing recipes hidden."], 1, true), "command said", CHAT[#CHAT])
    COMMANDS.missingrecipes("")
    check(Yo.GetSetting("enabled") == true and #oursDrawn() == all, "command didn't show")
    check(CHAT[#CHAT]:find(L["Missing recipes shown."], 1, true), "command said", CHAT[#CHAT])
    check(LOCALE == "enUS" or L["Missing recipes shown."] ~= "Missing recipes shown.", "command's text untranslated")
    print("Daylight UI: rows, chips, search, filters and command")
end

if MODE == "duifallback" then
    openDUI(197, 150)
    check(CRAFT_PANE and CRAFT_PANE:IsVisible(), "no panel docked on Daylight UI's window")
    local n = viewRows(CRAFT_PANE)
    check(n == expected(), "panel rows", n, expected())
    Yo.SetSetting("enabled", false)
    check(viewRows(CRAFT_PANE) == 0, "panel rows while switched off")
    print("Daylight UI fallback: panel rows", n)
end

---------------------------------------------------------------- DaylightMogul
if MOGUL_ON then
    setProfession(197, 150)
    local win, pane = buildMogul()
    fire("TRADE_SKILL_SHOW")
    runTimers()
    local want = expected()
    if MODE == "mogulfallback" then
        local side = rawget(_G, "YoDaylightRecipesPane")
        check(side and side:IsVisible() and side:GetParent() == win, "no pane beside DaylightMogul's window")
        check(viewRows(side) == want, "pane rows", viewRows(side), want)
        print("DaylightMogul fallback: pane rows", want)
    else
        local chip
        for _, c in ipairs({ pane:GetChildren() }) do
            if c.kind == "Button" and ((c.text and c.text:GetText()) or (c._fs and c._fs:GetText())) == YL["Missing recipes"] then chip = c end
        end
        check(chip, "no chip on DaylightMogul's window")
        if MODE == "nodui" then check(chip.template == "UIPanelButtonTemplate", "chip without Daylight UI") end
        chip:Click()
        runTimers()
        local holder
        for _, c in ipairs({ pane:GetChildren() }) do
            if c:IsShown() and c._level == 31 then holder = c end
        end
        check(holder, "no list over DaylightMogul's")
        check(viewRows(holder) == want, "rows over DaylightMogul's", viewRows(holder), want)
        for _, r in ipairs(MOGUL_ROWS) do check(r:GetAlpha() == 0, "DaylightMogul's row left showing") end
        MOGUL_ROWS[1]:SetAlpha(1)
        check(MOGUL_ROWS[1]:GetAlpha() == 0, "DaylightMogul's fade showed its row")
        pane.search:SetText("zzzz")
        check(viewRows(holder) == 0, "DaylightMogul's search box didn't search ours")
        pane.search:SetText("")
        check(viewRows(holder) == want, "rows after the search")
        chip:Click()
        check(not holder:IsShown(), "list still over DaylightMogul's")
        for _, r in ipairs(MOGUL_ROWS) do check(r:GetAlpha() == 1, "DaylightMogul's row left hidden") end
        -- a page opened on purpose: it works with Show missing recipes off too
        Yo.SetSetting("enabled", false)
        chip:Click()
        check(chip:IsShown() and holder:IsShown() and viewRows(holder) == want, "chip with Show missing recipes off")
        chip:Click()
        Yo.SetSetting("enabled", true)
        print("DaylightMogul: chip, rows, search", want)
    end
end

print("OK")
