-- YoMissingRecipes's part: its missing recipes in Daylight UI's and DaylightMogul's profession
-- windows, read through its API (YoMissingRecipes/docs/api.md).

local _, ns = ...

local Yo = rawget(_G, "YoMissingRecipes")
local NEEDS = { "Read", "Pick", "Name", "Icon", "Summary", "Materials", "Category", "Matches", "ShowTooltip",
                "Click", "GetSetting", "SetSetting", "OnSettingChanged", "NewListView" }
if type(Yo) ~= "table" then return end
for _, name in ipairs(NEEDS) do
    if type(Yo[name]) ~= "function" then return end
end

local R = { Yo = Yo }
ns.Recipes = R

-- YoMissingRecipes's own "Show missing recipes": YoDaylight keeps no settings of its own.
function R.Enabled() return Yo.GetSetting("enabled") ~= false end

function R.Toggle() Yo.SetSetting("enabled", not R.Enabled()) end
