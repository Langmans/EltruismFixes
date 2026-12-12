-- A simulated client: ElvUI's DataTexts module as far as registering and assigning a datatext goes,
-- and Eltruism's "Eltruism Stats 1" on it. NewClient() resets the globals, loads the .toc's files
-- and returns the client; client:Fire(event) is the game sending an event to the datatext.

---@class TestStats
---@field meleeCrit number?
---@field meleeHaste number?
---@field rangedCrit number?
---@field rangedHaste number?
---@field spellCrit number?
---@field spellHaste number?

---@class TestClientOptions
---@field class string? default "PALADIN"
---@field statType "MELEE"|"RANGED"|"SPELL"|nil the stats Eltruism shows, default "MELEE"
---@field secret boolean? log in with the stats already secret
---@field noDatatext boolean? Eltruism without its Stats 1 datatext

local NA = "N/A"

---A secret value: any arithmetic, comparison or concatenation on it errors, as in the game.
local function Secret(value)
    local function refuse()
        error("attempt to use a secret value")
    end
    return setmetatable({ secretValue = value }, {
        __eq = refuse,
        __lt = refuse,
        __le = refuse,
        __add = refuse,
        __concat = refuse,
        __tostring = refuse,
    })
end

local function IsSecret(value)
    return type(value) == "table" and value.secretValue ~= nil
end

---The FontString: shows what it was given, secret or not (the game may read a secret value).
local function FontString()
    local text = {}
    function text:SetFormattedText(fmt, ...)
        local args = { ... }
        for i, arg in ipairs(args) do
            if IsSecret(arg) then args[i] = arg.secretValue end
        end
        self.shown = fmt:format(unpack(args))
    end
    return text
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local client = {
        secret = opts.secret or false,
        statType = opts.statType or "MELEE",
        ---@type TestStats
        stats = { meleeCrit = 5, meleeHaste = 0, rangedCrit = 6, rangedHaste = 15, spellCrit = 9, spellHaste = 3 },
    }

    ---A stat as the game's functions return it: secret while the stats are restricted.
    local function stat(key)
        return function()
            local value = client.stats[key]
            return client.secret and Secret(value) or value
        end
    end
    GetCritChance, GetMeleeHaste = stat("meleeCrit"), stat("meleeHaste")
    GetRangedCritChance, GetRangedHaste = stat("rangedCrit"), stat("rangedHaste")
    GetSpellCritChance, UnitSpellHaste = stat("spellCrit"), stat("spellHaste")

    function canaccessvalue(value)
        return not IsSecret(value)
    end

    local DT = { RegisteredDataTexts = {} }
    local E = { myclass = opts.class or "PALADIN" }
    function E:GetModule(name)
        assert(name == "DataTexts")
        return DT
    end
    ElvUI = { E }

    -- Eltruism's datatext (Modules\DataTexts\Stats.lua): N/A for what it may not read. Its formats
    -- change with ElvUI's value colour, through applySettings.
    local hex = "|cffffffff"
    function client:SetValueColor(newHex)
        hex = newHex
    end
    local sources = {
        MELEE = { GetCritChance, GetMeleeHaste },
        RANGED = { GetRangedCritChance, GetRangedHaste },
        SPELL = { GetSpellCritChance, UnitSpellHaste },
    }
    if not opts.noDatatext then
        DT.RegisteredDataTexts["Eltruism Stats 1"] = {
            events = { "UNIT_STATS" },
            eventFunc = function(dt)
                local source = sources[client.statType]
                local crit, haste = source[1](), source[2]()
                if IsSecret(crit) then
                    dt.text:SetFormattedText("Crit: " .. hex .. "%s|r Haste: " .. hex .. "%s|r", NA, NA)
                else
                    dt.text:SetFormattedText("Crit: " .. hex .. "%.1f%%|r Haste: " .. hex .. "%.1f%%|r", crit, haste)
                end
            end,
        }
    end

    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(ADDON_NAME, {})
    end

    -- ElvUI assigns the datatext to its panel at login: registers the events, draws it once.
    local data = DT.RegisteredDataTexts["Eltruism Stats 1"]
    local panel = { text = FontString() }
    local registered = {}
    if data then
        for _, event in ipairs(data.events) do
            registered[event] = true
        end
        data.eventFunc(panel, "ELVUI_FORCE_UPDATE")
    end

    ---The game sends an event; only a registered one reaches the datatext.
    function client:Fire(event)
        if registered[event] then data.eventFunc(panel, event) end
    end

    ---The stats become secret. The event comes before that.
    function client:EnterCombat()
        self:Fire("ADDON_RESTRICTION_STATE_CHANGED")
        self.secret = true
    end

    ---The stats are readable again. The event comes after that.
    function client:LeaveCombat()
        self.secret = false
        self:Fire("ADDON_RESTRICTION_STATE_CHANGED")
    end

    ---What the datatext shows, without the colour codes.
    ---@return string
    function client:Shown()
        return (panel.text.shown:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end

    ---What the datatext shows, colour codes included.
    ---@return string
    function client:ShownRaw()
        return panel.text.shown
    end

    return client
end
