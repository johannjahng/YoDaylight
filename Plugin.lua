-- No settings and no options page: each part starts at login when its Yo addon is installed.
-- YoDaylight doesn't register as a Daylight UI plugin (that would give it a section in Daylight
-- UI's options window); General > Plugins still lists it, with a switch to turn it off.

local _, ns = ...

if #ns.parts == 0 then return end

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
    for _, part in ipairs(ns.parts) do
        local ok, err = pcall(part.Enable)
        if not ok then geterrorhandler()(err) end
    end
end)
