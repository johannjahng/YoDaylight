if GetLocale() ~= "deDE" then return end
local L = select(2, ...).L

L["Skill %d"] = "Fertigkeit %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Zeigt die Rezepte dieses Berufs, die du noch nicht kennst, ausgegraut unter ihrer Kategorie in der Liste, und wo du jedes lernst oder bekommst."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Zeigt anstelle der Liste die Rezepte dieses Berufs, die du noch nicht kennst, und wo du jedes lernst oder bekommst."
L["Show or hide the missing recipes in the open profession window"] =
    "Fehlende Rezepte im offenen Berufsfenster zeigen oder verbergen"
L["Missing recipes shown."] = "Fehlende Rezepte werden angezeigt."
L["Missing recipes hidden."] = "Fehlende Rezepte werden ausgeblendet."
