if GetLocale() ~= "koKR" then return end
local L = select(2, ...).L

L["Skill %d"] = "숙련도 %d"
L["Show this profession's recipes you haven't learned in the list, greyed out under their category, and where to learn or get each one."] =
    "이 전문 기술에서 아직 배우지 않은 제조법을 목록의 각 분류 아래에 회색으로 표시하고, 어디서 배우거나 얻는지 알려 줍니다."
L["Show this profession's recipes you haven't learned in place of the list, and where to learn or get each one."] =
    "목록 대신 이 전문 기술에서 아직 배우지 않은 제조법을 표시하고, 어디서 배우거나 얻는지 알려 줍니다."
L["Show or hide the missing recipes in the open profession window"] =
    "열린 전문 기술 창에서 배우지 않은 제조법 표시 또는 숨기기"
L["Missing recipes shown."] = "배우지 않은 제조법을 표시합니다."
L["Missing recipes hidden."] = "배우지 않은 제조법을 숨깁니다."
