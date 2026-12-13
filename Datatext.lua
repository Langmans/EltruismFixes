-- Shared by the datatext fixes. The game keeps the player's stats secret in combat: an addon may
-- not calculate with a secret number or compare it, but it may format one and show the result.

---@type string, EltruismFixes
local _, ns = ...

local DT = ElvUI[1]:GetModule("DataTexts")

---An Eltruism datatext, made to redraw when the stats become secret or readable again too; nil when
---Eltruism has none by that name.
---@param name string
---@return ElvUIDataText?
function ns.Datatext(name)
    local data = DT.RegisteredDataTexts[name]
    if not data then
        ns.Log("datatext", name, "not in Eltruism")
        return
    end
    ns.Log("datatext", "fixed: " .. name)
    -- Fires right before the stats become secret and right after they are readable again.
    data.events[#data.events + 1] = "ADDON_RESTRICTION_STATE_CHANGED"
    return data
end

---Fixes a datatext that draws two stats with one SetFormattedText, as N/A while they are secret.
---Eltruism draws on a stand-in panel: what it can read goes to the real text unchanged, and for the
---rest `read` gives the two stats as text (nil leaves Eltruism's N/A).
---@param name string
---@param read fun(): string?, string?
---@param learn? fun(first: number|string, second: number|string) gets the two stats whenever they are readable
function ns.FixDatatext(name, read, learn)
    local data = ns.Datatext(name)
    if not data then return end

    ---The real panel's text, set before each draw.
    ---@type FontString
    local text

    ---@param _ EltruismFixesStandInText
    ---@param fmt string
    ---@param first number|string
    ---@param second number|string
    local function SetFormattedText(_, fmt, first, second)
        -- The second stat is always a percentage, so text there is N/A.
        if type(second) == "string" then
            local readFirst, readSecond = read()
            first, second = readFirst or first, readSecond or second
        elseif learn then
            learn(first, second)
        end
        text:SetFormattedText(fmt, first, second)
    end

    ---@type EltruismFixesStandInPanel
    local standIn = { text = { SetFormattedText = SetFormattedText } }

    local original = data.eventFunc
    ---@param panel ElvUIDataTextPanel
    function data.eventFunc(panel)
        text = panel.text
        original(standIn)
    end
end

---Whether a stat is the number Eltruism shows, which is text with a separator from 1000 on.
---@param value number?
---@param shown number|string
---@return boolean
function ns.IsShown(value, shown)
    if not value or not canaccessvalue(value) or not canaccessvalue(shown) then return false end
    return value == shown or BreakUpLargeNumbers(value) == shown
end
