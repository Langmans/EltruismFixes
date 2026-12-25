-- The mouse on ElvUI's System datatext (fps and latency). Its tooltip lists the memory of every addon, and
-- ElvUI measures that when the mouse enters, each second after that and at each modifier key. Measuring goes
-- through all memory at once, so with many addons the game stands still for a moment each time. Here it is
-- done behind the loading screen, and when the player presses Shift.

---@type string, EltruismFixes
local _, ns = ...

local E = ElvUI[1]
local DT = E:GetModule("DataTexts")
local system = DT.RegisteredDataTexts.System
if not system then
    ns.Log("datatext", "System", "not in ElvUI")
    return
end
ns.Log("datatext", "fixed: System")

-- ElvUI's own word, as onEnter's second argument, for a tooltip without measuring.
local NO_MEASURING = 2
local HINT = "Memory as of %s. Shift: measure again"

local drawTooltip, leave, onEvent, onClick = system.onEnter, system.onLeave, system.eventFunc, system.onClick
-- When the memory was last measured, as a time of day.
local measuredAt = ""

local function Measure()
    local start = debugprofilestop()
    UpdateAddOnMemoryUsage()
    if C_CVar.GetCVarBool("scriptProfile") then UpdateAddOnCPUUsage() end
    measuredAt = date("%H:%M") --[[@as string]]
    ns.Log("memory", ("measured in %d ms"):format(debugprofilestop() - start))
end

---Draws the tooltip with what was measured last.
---@param panel ElvUIDataTextPanel
local function Draw(panel)
    if not E.global.datatexts.settings.System.showTooltip then return end
    drawTooltip(panel, NO_MEASURING)
    -- For ElvUI the mouse is gone again: it does not draw, and measure, each second.
    leave(panel)
    DT.tooltip:AddLine(HINT:format(measuredAt), 0.6, 0.6, 0.6)
    DT.tooltip:Show()
end

system.onEnter = Draw

---@param panel ElvUIDataTextPanel
---@param event string
function system.eventFunc(panel, event)
    if event ~= "MODIFIER_STATE_CHANGED" then
        onEvent(panel, event)
        return
    end
    if IsShiftKeyDown() and not InCombatLockdown() then Measure() end
    Draw(panel)
end

---@param panel ElvUIDataTextPanel
---@param button string
function system.onClick(panel, button)
    onClick(panel, button)
    -- Shift and a click cleans up memory.
    if not IsShiftKeyDown() then return end
    Measure()
    Draw(panel)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", Measure)
