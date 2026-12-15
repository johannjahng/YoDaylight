local ADDON, ns = ...
local L = ns.L

ns.COLOR = { 0.878, 0.698, 0.361 }
ns.parts = {}

function ns.Say(text)
    local frame = DEFAULT_CHAT_FRAME
    if not frame then return end
    local c = ns.COLOR
    frame:AddMessage(string.format("|cff%02x%02x%02x%s|r: %s", c[1] * 255, c[2] * 255, c[3] * 255, L["YoDaylight"], text))
end

function ns.IsFrame(f) return type(f) == "table" and type(f.GetObjectType) == "function" end

local DUI = rawget(_G, "DaylightUI")
local API = type(DUI) == "table" and DUI.API
if type(API) == "table" and API.major == 1 and (tonumber(API.minor) or 0) >= 23 and type(API.For) == "function" then
    ns.DUI, ns.API = DUI, API
    ns.me = API.For(ADDON)
end

function ns.Chip(parent, text)
    if ns.API and type(ns.API.Chip) == "function" then
        local ok, chip = pcall(ns.API.Chip, parent, text)
        if ok and ns.IsFrame(chip) then return chip end
    end
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetHeight(22)
    b:SetText(text)
    function b.FitWidth()
        local fs = b:GetFontString()
        b:SetWidth(math.max(60, (fs and fs:GetStringWidth() or 60) + 24))
    end
    function b.SetOn(on)
        if on then b:LockHighlight() else b:UnlockHighlight() end
    end
    return b
end

local FALLBACK_COLORS = { TEXT = { 1, 1, 1 }, OFF = { 0.5, 0.5, 0.5 }, LABEL = { 0.72, 0.72, 0.72 },
    GOOD = { 0.1, 1, 0.1 }, WARN = { 1, 0.82, 0 }, BAD = { 1, 0.13, 0.13 } }

function ns.Colors()
    if ns.API and type(ns.API.Colors) == "function" then
        local ok, c = pcall(ns.API.Colors)
        if ok and type(c) == "table" then
            local out = {}
            for k, v in pairs(FALLBACK_COLORS) do out[k] = type(c[k]) == "table" and c[k] or v end
            return out
        end
    end
    return FALLBACK_COLORS
end

-- size: "tiny", "small", "body", "head" or "title", as Daylight UI's API.Text takes it.
function ns.Text(parent, size, justify)
    if ns.API and type(ns.API.Text) == "function" then
        local ok, fs = pcall(ns.API.Text, parent, size, justify)
        if ok and ns.IsFrame(fs) then return fs end
    end
    local fs = parent:CreateFontString(nil, "OVERLAY", size == "body" and "GameFontHighlight" or "GameFontHighlightSmall")
    if justify then fs:SetJustifyH(justify) end
    return fs
end

function ns.Paint(fs, c) fs:SetTextColor(c[1], c[2], c[3]) end

function ns.Tooltip(owner, title, text)
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:SetText(title)
    GameTooltip:AddLine(text, 1, 1, 1, true)
    GameTooltip:Show()
end
