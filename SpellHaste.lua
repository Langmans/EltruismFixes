-- Spell haste ("Eltruism Spellhaste"). Eltruism rounds the number itself, which errors while it is
-- secret, so then the addon draws the text instead.

---@type string, EltruismFixes
local _, ns = ...

local data = ns.Datatext("Eltruism Spellhaste")
if not data then return end

local E, L = ElvUI[1], ElvUI[2]

local original = data.eventFunc
---@param panel ElvUIDataTextPanel
function data.eventFunc(panel)
    local haste = GetCombatRatingBonus(CR_HASTE_SPELL)
    if canaccessvalue(haste) then
        original(panel)
    else
        panel.text:SetFormattedText("%s: %s%.2f%%|r", L["Spell Haste"], E.media.hexvaluecolor, haste)
    end
end
