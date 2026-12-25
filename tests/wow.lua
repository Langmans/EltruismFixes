-- A simulated client: ElvUI's DataTexts module as far as registering and assigning a datatext goes,
-- and Eltruism's stat datatexts on it. NewClient() resets the globals, loads the .toc's files and
-- returns the client; client:Fire(event) is the game sending an event to the datatexts.

---@class TestStats
---@field meleeCrit number?
---@field meleeHaste number?
---@field rangedCrit number?
---@field rangedHaste number?
---@field spellCrit number?
---@field spellHaste number?
---@field power number[]? melee attack power: base, bonus, malus
---@field rangedPower number[]? the same, ranged
---@field effectivePower number? what PlayerEffectiveAttackPower says for the main hand
---@field effectiveRangedPower number?
---@field spellDamage number[]? by school, 2-7
---@field healing number?
---@field meleeHit number?
---@field rangedHit number?
---@field spellHit number?
---@field hitRating number? the part of hit that comes from rating
---@field hasteRating number? the spell haste that comes from rating
---@field armor number?
---@field dodge number?

---@class TestClientOptions
---@field class string? default "PALADIN"
---@field statType "MELEE"|"RANGED"|"SPELL"|"HEAL"|nil the stats Eltruism shows, default "MELEE"
---@field stats TestStats? replaces the default stats it names
---@field secret boolean? log in with the stats already secret
---@field noDatatexts boolean? Eltruism without any of its stat datatexts

local NA = "N/A"

---A secret value: arithmetic and comparison on it error, as in the game. Formatting it is allowed
---and gives a secret string.
local function Secret(value)
    local function refuse()
        error("attempt to use a secret value")
    end
    return setmetatable(
        { secretValue = value },
        { __eq = refuse, __lt = refuse, __le = refuse, __add = refuse, __mul = refuse }
    )
end

local function IsSecret(value)
    return type(value) == "table" and value.secretValue ~= nil
end

---Calls fn with the secret arguments opened up; the second result says whether there were any.
local function Open(fn, ...)
    local args, count, secret = { ... }, select("#", ...), false
    for i = 1, count do
        if IsSecret(args[i]) then
            args[i], secret = args[i].secretValue, true
        end
    end
    return fn(unpack(args, 1, count)), secret
end

---A game function that takes secret values: its result is secret when an argument was.
local function TakesSecrets(fn)
    return function(...)
        local result, secret = Open(fn, ...)
        return secret and Secret(result) or result
    end
end

---The FontString: shows what it was given, secret or not (the game may read a secret value).
local function FontString()
    local text = {}
    function text:SetFormattedText(fmt, ...)
        self.shown = Open(string.format, fmt, ...)
    end
    return text
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local client = {
        ns = {},
        secret = opts.secret or false,
        statType = opts.statType or "MELEE",
        ---@type TestStats
        stats = {
            meleeCrit = 5,
            meleeHaste = 0,
            rangedCrit = 6,
            rangedHaste = 15,
            spellCrit = 9,
            spellHaste = 3,
            power = { 200, 50, -10 },
            rangedPower = { 300, 20, 0 },
            effectivePower = 240,
            effectiveRangedPower = 320,
            spellDamage = { [2] = 40, [3] = 30, [4] = 30, [5] = 30, [6] = 30, [7] = 30 },
            healing = 35,
            meleeHit = 2,
            rangedHit = 3,
            spellHit = 4,
            hitRating = 0,
            hasteRating = 1.5,
            armor = 1234,
            dodge = 6.25,
        },
    }
    for key, value in pairs(opts.stats or {}) do
        client.stats[key] = value
    end

    ---A value as the game's functions return it: secret while the stats are restricted.
    local function guard(value)
        return value and client.secret and Secret(value) or value
    end
    local function stat(key)
        return function()
            return guard(client.stats[key])
        end
    end
    local function power(key)
        return function(unit)
            assert(unit == "player")
            local value = client.stats[key]
            return guard(value[1]), guard(value[2]), guard(value[3])
        end
    end
    GetCritChance, GetMeleeHaste = stat("meleeCrit"), stat("meleeHaste")
    GetRangedCritChance, GetRangedHaste = stat("rangedCrit"), stat("rangedHaste")
    GetSpellCritChance, UnitSpellHaste = stat("spellCrit"), stat("spellHaste")
    GetHitModifier, GetRangedHitModifier = stat("meleeHit"), stat("rangedHit")
    GetSpellHitModifier, GetSpellBonusHealing = stat("spellHit"), stat("healing")
    GetDodgeChance = stat("dodge")
    UnitAttackPower, UnitRangedAttackPower = power("power"), power("rangedPower")
    function PlayerEffectiveAttackPower()
        local main = guard(client.stats.effectivePower)
        return main, main, guard(client.stats.effectiveRangedPower)
    end
    function GetSpellBonusDamage(school)
        return guard(client.stats.spellDamage[school])
    end
    function UnitArmor()
        return guard(1), guard(client.stats.armor), guard(2), guard(3)
    end
    CR_HASTE_SPELL = 20
    function GetCombatRatingBonus(rating)
        return guard(rating == CR_HASTE_SPELL and client.stats.hasteRating or client.stats.hitRating)
    end
    function canaccessvalue(value)
        return not IsSecret(value)
    end
    format = TakesSecrets(string.format)
    BreakUpLargeNumbers = TakesSecrets(function(value)
        return (("%d"):format(value):gsub("^(%d+)(%d%d%d)$", "%1,%2"))
    end)
    C_StringUtil = {
        TruncateWhenZero = TakesSecrets(function(value)
            return value == 0 and "" or ("%d"):format(value)
        end),
        WrapString = TakesSecrets(function(infix, prefix, suffix)
            return infix == "" and "" or (prefix or "") .. infix .. (suffix or "")
        end),
    }

    local DT = { RegisteredDataTexts = {} }
    local E = { myclass = opts.class or "PALADIN", media = { hexvaluecolor = "|cffffffff" } }
    function E:GetModule(name)
        assert(name == "DataTexts")
        return DT
    end
    ElvUI = { E, { ["Spell Haste"] = "Spell Haste" } }
    function client:SetValueColor(hex)
        E.media.hexvaluecolor = hex
    end

    -- Eltruism's datatexts (Modules\DataTexts\Stats.lua and Other.lua): N/A for what they may not
    -- read, except the spell haste one, which calculates with it.
    local critHaste = {
        MELEE = { GetCritChance, GetMeleeHaste },
        RANGED = { GetRangedCritChance, GetRangedHaste },
        SPELL = { GetSpellCritChance, UnitSpellHaste },
    }
    critHaste.HEAL = critHaste.SPELL
    local hit = { MELEE = GetHitModifier, RANGED = GetRangedHitModifier, SPELL = GetSpellHitModifier }
    hit.HEAL = hit.SPELL
    local function shownPower()
        if client.statType == "MELEE" or client.statType == "RANGED" then
            local base, plus, minus = (client.statType == "RANGED" and UnitRangedAttackPower or UnitAttackPower)(
                "player"
            )
            return base + plus + minus
        end
        local best = client.statType == "HEAL" and client.stats.healing or 0
        for school = 2, 7 do
            best = math.max(best, client.stats.spellDamage[school])
        end
        return best
    end
    ---A number as Eltruism shows it: with a thousands separator from 1000 on.
    local function formatStat(value)
        return value >= 1000 and BreakUpLargeNumbers(value) or value
    end
    ---Draws two stats in one text, N/A while they are secret.
    local function draw(dt, fmt, firstFormat, secondFormat, first, second)
        local hex = E.media.hexvaluecolor
        dt.text:SetFormattedText(fmt:format(hex, firstFormat, hex, secondFormat), first, second)
    end
    local datatexts = {
        ["Eltruism Stats 1"] = function(dt)
            local source = critHaste[client.statType]
            if client.secret then
                draw(dt, "Crit: %s%s|r Haste: %s%s|r", "%s", "%s", NA, NA)
            else
                draw(dt, "Crit: %s%s|r Haste: %s%s|r", "%.1f%%", "%.1f%%", source[1](), source[2]())
            end
        end,
        ["Eltruism Stats 2"] = function(dt)
            if client.secret then
                draw(dt, "Power: %s%s|r Hit: %s%s|r", "%s", "%s", NA, NA)
            else
                local value = GetCombatRatingBonus(6) + hit[client.statType]()
                draw(dt, "Power: %s%s|r Hit: %s%s|r", "%s", "%.1f%%", formatStat(shownPower()), value)
            end
        end,
        ["Eltruism Stats 3"] = function(dt)
            if client.secret then
                draw(dt, "Armor: %s%s|r Dodge: %s%s|r", "%s", "%s", NA, NA)
            else
                draw(
                    dt,
                    "Armor: %s%s|r Dodge: %s%s|r",
                    "%s",
                    "%.2f%%",
                    formatStat(client.stats.armor),
                    GetDodgeChance()
                )
            end
        end,
        ["Eltruism Spellhaste"] = function(dt)
            local value = math.ceil(GetCombatRatingBonus(CR_HASTE_SPELL) * 100) * 0.01
            dt.text:SetFormattedText("%s: %s%s|r", "Spell Haste", E.media.hexvaluecolor, value .. "%")
        end,
    }
    if not opts.noDatatexts then
        for name, eventFunc in pairs(datatexts) do
            DT.RegisteredDataTexts[name] = { events = { "UNIT_STATS" }, eventFunc = eventFunc }
        end
    end

    -- ElvUI's System datatext (System.lua): its tooltip measures the memory of every addon, unless it is
    -- told that it is slow, and is drawn anew each second while the mouse is on it.
    -- client.measured: how often; client.tooltip: its lines; client.shift, client.combat: what is so now.
    client.measured, client.tooltip, client.shift, client.combat, client.clicked = 0, {}, false, false, nil
    client.time = 1000
    UpdateAddOnMemoryUsage = function()
        client.measured = client.measured + 1
        client.time = client.time + 180
    end
    UpdateAddOnCPUUsage = function()
        client.cpuMeasured = true
    end
    C_CVar = {
        GetCVarBool = function(name)
            return name == "scriptProfile" and opts.profiling or false
        end,
    }
    debugprofilestop = function()
        return client.time
    end
    date = function()
        return "20:15"
    end
    IsShiftKeyDown = function()
        return client.shift
    end
    InCombatLockdown = function()
        return client.combat
    end
    CreateFrame = function()
        local frame = {}
        function frame:RegisterEvent(event)
            self.event = event
        end
        function frame:SetScript(_, handler)
            client.listener = { event = self.event, run = handler }
        end
        return frame
    end
    E.global = { datatexts = { settings = { System = { showTooltip = not opts.noTooltip } } } }
    DT.tooltip = {
        AddLine = function(_, line)
            table.insert(client.tooltip, line)
        end,
        ClearLines = function()
            client.tooltip = {}
        end,
        Show = function() end,
    }
    if not opts.noSystem then
        local entered = false
        local function enter(_, slow)
            if opts.noTooltip then return end
            client.tooltip = { "Latency", "Memory" }
            entered = true
            if slow == 1 or not slow then UpdateAddOnMemoryUsage() end
        end
        DT.RegisteredDataTexts.System = {
            events = { "MODIFIER_STATE_CHANGED" },
            eventFunc = function(panel, event)
                if event == "MODIFIER_STATE_CHANGED" then
                    enter(panel)
                else
                    client.listed = true
                end
            end,
            onUpdate = function(panel)
                if entered then enter(panel) end
            end,
            onClick = function(_, button)
                client.clicked = button
            end,
            onEnter = enter,
            onLeave = function()
                entered = false
            end,
        }
    end
    client.system = DT.RegisteredDataTexts.System

    local ns = client.ns
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(ADDON_NAME, ns)
    end

    ---Draws a datatext. An error stops only that one, as in the game; Shown raises it.
    local function run(panel, event)
        local ok, err = pcall(panel.eventFunc, panel, event)
        panel.error = panel.error or not ok and err or nil
    end

    -- ElvUI assigns each datatext to its panel at login: registers the events, draws it once.
    local panels = {}
    for name, data in pairs(DT.RegisteredDataTexts) do
        local panel = { text = FontString(), registered = {}, eventFunc = data.eventFunc }
        for _, event in ipairs(data.events) do
            panel.registered[event] = true
        end
        panels[name] = panel
        run(panel, "ELVUI_FORCE_UPDATE")
    end

    ---The game sends an event; it reaches the datatexts registered for it.
    function client:Fire(event)
        for _, panel in pairs(panels) do
            if panel.registered[event] then run(panel, event) end
        end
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

    ---What a datatext shows, colour codes included.
    ---@param name string
    ---@return string
    function client:ShownRaw(name)
        assert(not panels[name].error, panels[name].error)
        return panels[name].text.shown
    end

    ---What a datatext shows, without the colour codes.
    ---@param name string
    ---@return string
    function client:Shown(name)
        return (self:ShownRaw(name):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
    end

    return client
end
