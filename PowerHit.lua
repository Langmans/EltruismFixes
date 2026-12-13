-- Attack or spell power and hit ("Eltruism Stats 2"). Eltruism adds up several numbers for both,
-- which is not possible while they are secret. So the addon looks for one function that gives the
-- same total, checks it against what Eltruism shows while that is readable, and uses it in combat.
-- Attack power without such a function is shown as its parts: 200+50-10.

---@type string, EltruismFixes
local _, ns = ...

local isHunter = ElvUI[1].myclass == "HUNTER"
local weaponAttackPower = isHunter and UnitRangedAttackPower or UnitAttackPower
local weaponHit = isHunter and GetRangedHitModifier or GetHitModifier

---The game's own total of the weapon's attack power.
---@return number?
local function WeaponPower()
    local mainHand, _, ranged = PlayerEffectiveAttackPower()
    if isHunter then return ranged end
    return mainHand
end

---The weapon's attack power as its parts, those that are zero left out; the malus has its own minus.
---@return string
local function WeaponPowerParts()
    local base, bonus, malus = weaponAttackPower("player")
    return format(
        "%s%s%s",
        BreakUpLargeNumbers(base),
        C_StringUtil.WrapString(C_StringUtil.TruncateWhenZero(bonus), "+"),
        C_StringUtil.TruncateWhenZero(malus)
    )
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

---Whether Eltruism shows attack power and the game's own total is another number.
local showsParts = false

---@param power number|string
---@param hit number|string
local function Find(power, hit)
    readPower, readHit, showsParts = nil, nil, false
    local base, bonus, malus = weaponAttackPower("player")
    if not canaccessvalue(base) or not canaccessvalue(bonus) or not canaccessvalue(malus) then return end
    if ns.IsShown(base + bonus + malus, power) then
        readPower = ns.IsShown(WeaponPower(), power) and WeaponPower or nil
        showsParts = not readPower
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

-- What the log has last.
local logged ---@type string?

---Finds them again; the log has it when the outcome changed.
---@param power number|string
---@param hit number|string
local function Learn(power, hit)
    Find(power, hit)
    local powerFrom = showsParts and "its parts" or readPower and "one total" or "unknown"
    local found = "power: " .. powerFrom .. ", hit: " .. (readHit and "known" or "unknown")
    if found == logged then return end
    logged = found
    ns.Log("stats", found)
end

---@return string?, string?
local function Read()
    local power = readPower and readPower()
    local hit = readHit and readHit()
    local powerText = showsParts and WeaponPowerParts() or power and BreakUpLargeNumbers(power)
    return powerText, hit and format("%.1f%%", hit)
end

ns.FixDatatext("Eltruism Stats 2", Read, Learn)
