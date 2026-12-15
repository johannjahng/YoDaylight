-- YoMissingSkills's part: its missing skills on Daylight UI's Skills page, read through its API
-- (YoMissingSkills/docs/api.md). DaylightMogul has no Skills page.

local _, ns = ...

local Yo = rawget(_G, "YoMissingSkills")
local NEEDS = { "GetMissing", "GetStatus", "GetTeachers", "MapName", "Money", "Mark" }
if type(Yo) ~= "table" or type(Yo.GROUPS) ~= "table" or type(Yo.L) ~= "table" then return end
for _, name in ipairs(NEEDS) do
    if type(Yo[name]) ~= "function" then return end
end

ns.Skills = { Yo = Yo }
