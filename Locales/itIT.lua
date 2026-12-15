if GetLocale() ~= "itIT" then return end
local L = select(2, ...).L

L["Skill %d"] = "Abilità %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Mostra nell'elenco le ricette di questa professione che non conosci ancora, in grigio sotto la loro categoria, e dove impararle o ottenerle."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Mostra al posto dell'elenco le ricette di questa professione che non conosci ancora, e dove impararle o ottenerle."
L["Show or hide the missing recipes in the open profession window"] =
    "Mostra o nascondi le ricette mancanti nella finestra della professione aperta"
L["Missing recipes shown."] = "Ricette mancanti mostrate."
L["Missing recipes hidden."] = "Ricette mancanti nascoste."
