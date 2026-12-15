local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then return end
local L = select(2, ...).L

L["Skill %d"] = "Habilidad %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "Muestra en la lista las recetas de esta profesión que aún no conoces, en gris bajo su categoría, y dónde aprender u obtener cada una."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "Muestra en lugar de la lista las recetas de esta profesión que aún no conoces, y dónde aprender u obtener cada una."
L["Show or hide the missing recipes in the open profession window"] =
    "Mostrar u ocultar las recetas que faltan en la ventana de profesión abierta"
L["Missing recipes shown."] = "Se muestran las recetas que faltan."
L["Missing recipes hidden."] = "Se ocultan las recetas que faltan."
