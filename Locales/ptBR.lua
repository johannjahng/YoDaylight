if GetLocale() ~= "ptBR" then return end
local L = select(2, ...).L

L["Skill %d"] = "Perícia %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Mostra na lista as receitas desta profissão que você ainda não aprendeu, em cinza sob a categoria, e onde aprender ou obter cada uma."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Mostra no lugar da lista as receitas desta profissão que você ainda não aprendeu, e onde aprender ou obter cada uma."
L["Show or hide the missing recipes in the open profession window"] =
    "Mostrar ou ocultar as receitas que faltam na janela de profissão aberta"
L["Missing recipes shown."] = "Receitas que faltam exibidas."
L["Missing recipes hidden."] = "Receitas que faltam ocultas."
