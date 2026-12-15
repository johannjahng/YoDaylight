-- Checks every translation of YoDaylight's own texts (YL[...] ones are YoMissingRecipes's): no
-- text missing or left over, and each keeps the English placeholders in the same order.
-- usage: luajit tests/locales.lua   (from the repository root)

local LOCALES = { "deDE", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }
local OPTIONAL = { YoDaylight = true }
local BRAND = { zhCN = true, zhTW = true }

local function read(path)
    local f = assert(io.open(path, "rb"))
    local s = f:read("*a")
    f:close()
    return s
end

local used = {}
for line in io.lines("YoDaylight.toc") do
    line = line:gsub("\r", "")
    if line ~= "" and not line:match("^#") and not line:match("^Locales") then
        for before, key in read((line:gsub("\\", "/"))):gmatch('(.?)L%["(.-)"%]') do
            if before ~= "Y" then used[key] = true end
        end
    end
end

local function specs(s)
    local out = {}
    for spec in s:gmatch("%%[%d%.]*[ds]") do out[#out + 1] = spec end
    return table.concat(out, " ")
end

local failed = 0
for _, locale in ipairs(LOCALES) do
    GetLocale = function() return locale end
    local ns = {}
    assert(loadfile("Locales/enUS.lua"))("YoDaylight", ns)
    local file = locale == "esMX" and "Locales/esES.lua" or ("Locales/" .. locale .. ".lua")
    assert(loadfile(file))("YoDaylight", ns)
    local have = {}
    for key, value in pairs(ns.L) do
        have[key] = true
        if not used[key] then
            print(locale, "not used:", key)
            failed = failed + 1
        elseif specs(key) ~= specs(value) then
            print(locale, "placeholders differ:", key, "->", value)
            failed = failed + 1
        end
    end
    for key in pairs(used) do
        if not have[key] and not (OPTIONAL[key] and not BRAND[locale]) then
            print(locale, "missing:", key)
            failed = failed + 1
        end
    end
end

local n = 0
for _ in pairs(used) do n = n + 1 end
if failed > 0 then
    print(failed .. " problem(s)")
    os.exit(1)
end
print("locales OK: " .. n .. " texts in " .. #LOCALES .. " locales")
