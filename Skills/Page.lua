-- Daylight UI's Skills page (its character window): the skills YoMissingSkills says the
-- character can still learn, greyed out at the end of their group, as on the game's own Skills
-- page. Picking one shows in the page's pane who teaches it, what it costs and where they stand;
-- clicking a trainer marks them on the map.
--
-- Daylight UI promises no call to add rows to that page, so this wraps its functions, each
-- checked first (without them the page stays as it was):
--   DaylightUI.Char.Skills.Columns   the page's rows get ours, at the end of their groups
--   DaylightUI.Char.Skills.ShowPane  under the pane's own text for ours, who teaches it
--   DaylightUI.Char.List.Click       our Secondary Skills header (when the game has none) folds
-- and calls DaylightUI.Char.Window.Refresh, reading DaylightUI.Char.window.current and
-- DaylightUI.Char.List.PANE_PAD. Our rows hand the pane what it reads for a skill with no rank
-- (a name and a description), so Daylight UI draws their title and text itself.

local _, ns = ...
local S = ns.Skills
if not S then return end
local Yo = S.Yo
local YL = Yo.L

local DUI = ns.DUI
local Char = DUI and type(DUI.Char) == "table" and DUI.Char or nil
local Page = Char and type(Char.Skills) == "table" and Char.Skills or nil
local List = Char and type(Char.List) == "table" and Char.List or nil
local Window = Char and type(Char.Window) == "table" and Char.Window or nil

local MAX_PLACES = 9
local GAP = 6
local STATUS = { ready = "GOOD", level = "OFF", open = "WARN" }

local folded = false
local holders = {}

local function usable()
    local me = ns.me
    if not (me and type(me.Wrap) == "function" and Page and List and Window) then return false end
    return type(Page.Columns) == "function" and type(Page.ShowPane) == "function"
        and type(List.Click) == "function" and type(Window.Refresh) == "function"
end

local function ourHead(item)
    return type(item) == "table" and type(item.data) == "table" and item.data.yoHead == true
end

local function row(e, indent)
    local status, short, long = Yo.GetStatus(e)
    local C = ns.Colors()
    return { kind = "row", key = "yo:" .. e.key, text = e.name, indent = indent, color = C.OFF,
             right = short, rightColor = C[STATUS[status] or "OFF"],
             data = { name = e.name, desc = long, rank = 0, max = 0, modifier = 0, id = 0,
                      header = false, child = false, yoSkill = e } }
end

local function isTop(item) return item.kind == "head" and (item.indent or 0) == 0 end

-- A group's header: by its category, or above a row of its skill lines.
local function find(list, g)
    for i, item in ipairs(list) do
        if isTop(item) and type(item.data) == "table" and item.data.category == g.category then return i end
    end
    for i, item in ipairs(list) do
        local d = item.data
        if item.kind == "row" and type(d) == "table" and (d.category == g.category or (g.lines or {})[d.id]) then
            for j = i - 1, 1, -1 do
                if isTop(list[j]) then return j end
            end
        end
    end
end

local function insert(list, at, rows)
    for k, r in ipairs(rows) do table.insert(list, at + k - 1, r) end
end

-- Ours at the end of each open group; a collapsed group shows none. With no secondary skill
-- learned the game has no Secondary Skills header, so ours comes with a header of its own.
local function inject(left, right)
    for _, g in ipairs(Yo.GROUPS) do
        local missing = Yo.GetMissing(g.key)
        if #missing > 0 then
            local list, at = left, find(left, g)
            if not at then list, at = right, find(right, g) end
            local rows = {}
            if at then
                if not list[at].folded then
                    local stop, indent = at + 1, 0
                    while list[stop] and not isTop(list[stop]) do
                        if list[stop].kind == "row" then indent = list[stop].indent or 0 end
                        stop = stop + 1
                    end
                    for _, e in ipairs(missing) do rows[#rows + 1] = row(e, indent) end
                    insert(list, stop, rows)
                end
            elseif g.key == "secondary" then
                rows[1] = { kind = "head", key = "yo:secondary", text = YL.SECONDARY_HEAD, folded = folded,
                            data = { yoHead = true } }
                if not folded then
                    for _, e in ipairs(missing) do rows[#rows + 1] = row(e, 0) end
                end
                insert(left, #left + 1, rows)
            end
        end
    end
end

-- The pane

local function holderFor(P)
    local h = holders[P]
    if h then return h end
    local pad = type(List.PANE_PAD) == "number" and List.PANE_PAD or 14
    h = CreateFrame("Frame", nil, P)
    h:SetClipsChildren(true)
    if ns.IsFrame(P.body) then
        h:SetPoint("TOPLEFT", P.body, "BOTTOMLEFT", 0, -14)
    else
        h:SetPoint("TOPLEFT", P, "TOPLEFT", pad, -110)
    end
    h:SetPoint("BOTTOMRIGHT", P, "BOTTOMRIGHT", -pad, pad)
    h.heading = ns.Text(h, "small", "LEFT")
    h.costLabel = ns.Text(h, "body", "LEFT")
    h.cost = ns.Text(h, "body", "RIGHT")
    h.places, h.notes = {}, {}
    holders[P] = h
    return h
end

local function placeTip(self)
    local pl = self.place
    if not pl then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(pl.name)
    GameTooltip:AddLine(self.where:GetText(), 1, 1, 1)
    local g = ns.Colors().GOOD
    GameTooltip:AddLine(YL.CLICK_TO_MARK, g[1], g[2], g[3], true)
    GameTooltip:Show()
end

local function placeButton(h, i)
    local b = h.places[i]
    if b then return b end
    b = CreateFrame("Button", nil, h)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    b.who = ns.Text(b, "body", "LEFT")
    b.who:SetPoint("TOPLEFT", b, "TOPLEFT", 0, -2)
    b.who:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b.where = ns.Text(b, "small", "LEFT")
    b.where:SetPoint("TOPLEFT", b.who, "BOTTOMLEFT", 0, -2)
    b.where:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    b:SetScript("OnClick", function(self) if self.place then Yo.Mark(self.place) end end)
    b:SetScript("OnEnter", placeTip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    h.places[i] = b
    return b
end

local function note(h, i)
    local fs = h.notes[i]
    if fs then return fs end
    fs = ns.Text(h, "small", "LEFT")
    fs:SetWordWrap(true)
    h.notes[i] = fs
    return fs
end

local function below(f, above, gap)
    f:ClearAllPoints()
    if above then
        f:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -gap)
    else
        f:SetPoint("TOPLEFT", f:GetParent(), "TOPLEFT", 0, 0)
    end
    f:SetPoint("RIGHT", f:GetParent(), "RIGHT", 0, 0)
end

local function fill(h, e)
    local C = ns.Colors()
    local t = Yo.GetTeachers(e)
    below(h.heading, nil)
    h.heading:SetText(t.heading or "")
    ns.Paint(h.heading, C.LABEL)
    local above = h.heading
    h.costLabel:SetShown(t.cost ~= nil)
    h.cost:SetShown(t.cost ~= nil)
    if t.cost then
        below(h.costLabel, above, GAP)
        h.costLabel:SetText(YL.COST)
        ns.Paint(h.costLabel, C.LABEL)
        h.cost:ClearAllPoints()
        h.cost:SetPoint("TOPRIGHT", h.costLabel, "TOPRIGHT", 0, 0)
        h.cost:SetText(Yo.Money(t.cost))
        above = h.costLabel
    end
    local shown = math.min(#(t.places or {}), MAX_PLACES)
    for i = 1, shown do
        local pl, b = t.places[i], placeButton(h, i)
        b.place = pl
        local who = pl.name
        if pl.tag then who = who .. " (" .. pl.tag .. ")" end
        local where = Yo.MapName(pl.map)
        if pl.side then where = where .. " (" .. pl.side .. ")" end
        b.who:SetText(who)
        ns.Paint(b.who, C.TEXT)
        b.where:SetText(string.format("%s %.1f, %.1f", where, pl.x, pl.y))
        ns.Paint(b.where, C.OFF)
        below(b, above, i == 1 and GAP + 4 or 2)
        b:SetHeight(b.who:GetStringHeight() + b.where:GetStringHeight() + 6)
        b:Show()
        above = b
    end
    for i = shown + 1, #h.places do
        h.places[i].place = nil
        h.places[i]:Hide()
    end
    local notes = {}
    for _, text in ipairs(t.notes or {}) do notes[#notes + 1] = text end
    if shown > 0 then notes[#notes + 1] = YL.CLICK_TO_MARK end
    for i, text in ipairs(notes) do
        local fs = note(h, i)
        below(fs, above, i == 1 and GAP + 4 or 4)
        fs:SetText(text)
        ns.Paint(fs, C.OFF)
        fs:Show()
        above = fs
    end
    for i = #notes + 1, #h.notes do h.notes[i]:Hide() end
    h:Show()
end

local function picked(page)
    local L = type(page) == "table" and page.list
    if type(L) ~= "table" or type(L.items) ~= "table" then return nil end
    for _, item in ipairs(L.items) do
        if item.key == L.selectedKey then return item end
    end
end

local function paneFor(page)
    local P = type(page) == "table" and page.pane
    local item = picked(page)
    local e = item and type(item.data) == "table" and item.data.yoSkill
    if e and ns.IsFrame(P) then
        fill(holderFor(P), e)
    elseif ns.IsFrame(P) and holders[P] then
        holders[P]:Hide()
    end
end

-- Wiring

local function report(ok, err)
    if not ok then geterrorhandler()(err) end
end

local function onSkillsPage()
    local win = Char.window
    return type(win) == "table" and win.current == "skills"
end

local function enable()
    if not usable() then return end
    local me = ns.me
    me.Wrap(Page, "Columns", function(orig, ...)
        local left, right = orig(...)
        if type(left) == "table" and type(right) == "table" then report(pcall(inject, left, right)) end
        return left, right
    end)
    me.Wrap(Page, "ShowPane", function(orig, page, ...)
        local r = orig(page, ...)
        report(pcall(paneFor, page))
        return r
    end)
    me.Wrap(List, "Click", function(orig, L, item, ...)
        if ourHead(item) then
            folded = not folded
            Window.Refresh()
            return
        end
        return orig(L, item, ...)
    end)

    -- Learning dual wield, or a level, changes no skill line: the page wouldn't redraw by itself.
    local events = CreateFrame("Frame")
    events:RegisterEvent("SPELLS_CHANGED")
    events:RegisterEvent("PLAYER_LEVEL_UP")
    events:SetScript("OnEvent", function()
        if onSkillsPage() then Window.Refresh() end
    end)
    if onSkillsPage() then Window.Refresh() end
end

ns.parts[#ns.parts + 1] = { key = "skills", Enable = enable }
