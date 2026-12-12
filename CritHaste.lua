-- Crit and haste ("Eltruism Stats 1").

---@type string, EltruismFixes
local _, ns = ...

local isHunter = ElvUI[1].myclass == "HUNTER"
local weaponCrit = isHunter and GetRangedCritChance or GetCritChance
local weaponHaste = isHunter and GetRangedHaste or GetMeleeHaste

---Whether Eltruism shows the spell numbers rather than the weapon ones, read off the last readable
---crit it drew; nil until there was one (a reload in combat).
---@type boolean?
local showsSpell

---@return string?, string?
local function Read()
    if showsSpell == nil then return end
    local crit = showsSpell and GetSpellCritChance() or weaponCrit()
    local haste = showsSpell and UnitSpellHaste("player") or weaponHaste()
    return format("%.1f%%", crit), format("%.1f%%", haste)
end

ns.FixDatatext("Eltruism Stats 1", Read, function(crit)
    showsSpell = not ns.IsShown(weaponCrit(), crit)
end)
