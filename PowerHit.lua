-- Attack or spell power and hit ("Eltruism Stats 2"). Eltruism adds up several numbers for both,
-- which is not possible while they are secret. So the addon looks for one function that gives the
-- same total, checks it against what Eltruism shows while that is readable, and uses it in combat.

---@type string, EltruismFixes
local _, ns = ...

local isHunter = ElvUI[1].myclass == "HUNTER"
local weaponPowerParts = isHunter and UnitRangedAttackPower or UnitAttackPower
local weaponHit = isHunter and GetRangedHitModifier or GetHitModifier

---The game's own total of the weapon's attack power.
---@return number?
local function WeaponPower()
    local mainHand, _, ranged = PlayerEffectiveAttackPower()
    if isHunter then return ranged end
    return mainHand
end

---What Eltruism can show for a caster: healing or the best school's damage.
---@type (fun(): number?)[]
local spellPowers = { GetSpellBonusHealing }
for school = 2, MAX_SPELL_SCHOOLS or 7 do
    spellPowers[#spellPowers + 1] = function()
        return GetSpellBonusDamage(school)
    end
end

---The functions that gave the shown numbers when they were last readable; nil when none did.
---@type (fun(): number?)?, (fun(): number?)?
local readPower, readHit

---@param power number|string
---@param hit number|string
local function Learn(power, hit)
    readPower, readHit = nil, nil
    local base, bonus, malus = weaponPowerParts("player")
    if not canaccessvalue(base) or not canaccessvalue(bonus) or not canaccessvalue(malus) then return end
    if ns.IsShown(base + bonus + malus, power) then
        readPower = ns.IsShown(WeaponPower(), power) and WeaponPower or nil
        readHit = ns.IsShown(weaponHit(), hit) and weaponHit or nil
        return
    end
    for _, spellPower in ipairs(spellPowers) do
        if ns.IsShown(spellPower(), power) then
            readPower = spellPower
            readHit = ns.IsShown(GetSpellHitModifier(), hit) and GetSpellHitModifier or nil
            return
        end
    end
end

---@return string?, string?
local function Read()
    local power = readPower and readPower()
    local hit = readHit and readHit()
    return power and BreakUpLargeNumbers(power), hit and format("%.1f%%", hit)
end

ns.FixDatatext("Eltruism Stats 2", Read, Learn)
