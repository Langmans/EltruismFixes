-- Armor and dodge ("Eltruism Stats 3").

---@type string, EltruismFixes
local _, ns = ...

---@return string?, string?
local function Read()
    local _, armor = UnitArmor("player")
    return BreakUpLargeNumbers(armor), format("%.2f%%", GetDodgeChance())
end

ns.FixDatatext("Eltruism Stats 3", Read)
