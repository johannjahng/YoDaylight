if GetLocale() ~= "frFR" then return end
local L = select(2, ...).L

L["Skill %d"] = "Compétence %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Affiche dans la liste les recettes de ce métier que vous ne connaissez pas encore, grisées sous leur catégorie, et où apprendre ou obtenir chacune."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Affiche à la place de la liste les recettes de ce métier que vous ne connaissez pas encore, et où apprendre ou obtenir chacune."
L["Show or hide the missing recipes in the open profession window"] =
    "Afficher ou masquer les recettes manquantes dans la fenêtre de métier ouverte"
L["Missing recipes shown."] = "Recettes manquantes affichées."
L["Missing recipes hidden."] = "Recettes manquantes masquées."
