if GetLocale() ~= "ruRU" then return end
local L = select(2, ...).L

L["Skill %d"] = "Навык %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Показывает в списке неизученные рецепты этой профессии серым цветом в их разделе, а также где изучить или получить каждый."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Показывает вместо списка неизученные рецепты этой профессии, а также где изучить или получить каждый."
L["Show or hide the missing recipes in the open profession window"] =
    "Показать или скрыть неизученные рецепты в открытом окне профессии"
L["Missing recipes shown."] = "Неизученные рецепты показаны."
L["Missing recipes hidden."] = "Неизученные рецепты скрыты."
