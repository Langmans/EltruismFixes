-- Eltruism's crit and haste datatext shows N/A while the game keeps the player's stats secret (in
-- combat). An addon may not calculate with a secret number, but it may hand one to a FontString,
-- which shows it. So Eltruism draws on a stand-in panel: readable numbers go to the real text
-- unchanged, and an N/A is replaced by the secret numbers themselves.

local E = ElvUI[1]
local data = E:GetModule("DataTexts").RegisteredDataTexts["Eltruism Stats 1"]
if not data then return end

-- Fires right before the stats become secret and right after they are readable again.
data.events[#data.events + 1] = "ADDON_RESTRICTION_STATE_CHANGED"

local weaponCrit = E.myclass == "HUNTER" and GetRangedCritChance or GetCritChance
local weaponHaste = E.myclass == "HUNTER" and GetRangedHaste or GetMeleeHaste

---Whether Eltruism shows the spell numbers rather than the weapon ones, read off the last readable
---crit it drew; nil until there was one (a reload in combat).
---@type boolean?
local showsSpell

---Eltruism's N/A formats with a number's placeholder instead of the text's; one per value colour.
---@type table<string, string>
local numberFormats = {}

---@param naFormat string
---@return string
local function NumberFormat(naFormat)
    local numberFormat = numberFormats[naFormat]
    if not numberFormat then
        numberFormat = naFormat:gsub("%%s", "%%.1f%%%%")
        numberFormats[naFormat] = numberFormat
    end
    return numberFormat
end

---The real panel's text, set before each draw.
---@type FontString
local text

---@param _ EltruismFixesStandInText
---@param fmt string
---@param crit number|string
---@param haste number|string
local function SetFormattedText(_, fmt, crit, haste)
    local ownCrit = weaponCrit()
    if canaccessvalue(ownCrit) then
        showsSpell = crit ~= ownCrit
        text:SetFormattedText(fmt, crit, haste)
    elseif showsSpell == nil then
        text:SetFormattedText(fmt, crit, haste)
    elseif showsSpell then
        text:SetFormattedText(NumberFormat(fmt), GetSpellCritChance(), UnitSpellHaste("player"))
    else
        text:SetFormattedText(NumberFormat(fmt), ownCrit, weaponHaste())
    end
end

---@type EltruismFixesStandInPanel
local standIn = { text = { SetFormattedText = SetFormattedText } }

local original = data.eventFunc
---@param panel ElvUIDataTextPanel
function data.eventFunc(panel)
    text = panel.text
    original(standIn)
end
