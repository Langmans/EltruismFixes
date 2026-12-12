-- Eltruism's power and hit datatext, with the addon in between.

local NAME = "Eltruism Stats 2"

---What the datatext shows in combat for a character with these options.
---@param opts TestClientOptions?
local function ShownInCombat(opts)
    local client = NewClient(opts)
    client:EnterCombat()
    client:Fire("UNIT_STATS")
    return client:Shown(NAME)
end

describe(NAME, function()
    it("shows what Eltruism shows while the stats are readable", function()
        assert.equal("Power: 240 Hit: 2.0%", NewClient():Shown(NAME))
    end)

    it("shows melee attack power and hit in combat, and follows them", function()
        local client = NewClient()
        client:EnterCombat()
        client.stats.effectivePower, client.stats.meleeHit = 1500, 5
        client:Fire("UNIT_STATS")
        assert.equal("Power: 1,500 Hit: 5.0%", client:Shown(NAME))
    end)

    it("recognises a power of 1000 and up by its separator", function()
        local stats = { power = { 1000, 250, 0 }, effectivePower = 1250 }
        assert.equal("Power: 1,250 Hit: 2.0%", ShownInCombat({ stats = stats }))
    end)

    it("shows a hunter's ranged numbers", function()
        assert.equal("Power: 320 Hit: 3.0%", ShownInCombat({ class = "HUNTER", statType = "RANGED" }))
    end)

    it("shows a caster's best school and spell hit", function()
        local stats = { spellDamage = { [2] = 10, [3] = 10, [4] = 10, [5] = 70, [6] = 10, [7] = 10 } }
        assert.equal("Power: 70 Hit: 4.0%", ShownInCombat({ class = "MAGE", statType = "SPELL", stats = stats }))
    end)

    it("shows a healer's healing", function()
        assert.equal("Power: 90 Hit: 4.0%", ShownInCombat({ statType = "HEAL", stats = { healing = 90 } }))
    end)

    it("shows the power's parts when the game's own total is another number", function()
        local client = NewClient({ stats = { effectivePower = 900 } })
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        assert.equal("Power: 200+50-10 Hit: 2.0%", client:Shown(NAME))
        client.stats.power = { 1200, 0, 0 }
        client:Fire("UNIT_STATS")
        assert.equal("Power: 1,200 Hit: 2.0%", client:Shown(NAME))
    end)

    it("goes back to one number when the game's total is right again", function()
        local client = NewClient({ stats = { effectivePower = 900 } })
        client.stats.effectivePower = 240
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        assert.equal("Power: 240 Hit: 2.0%", client:Shown(NAME))
    end)

    it("leaves the hit N/A when part of it comes from rating, which cannot be added up", function()
        assert.equal("Power: 240 Hit: N/A", ShownInCombat({ stats = { hitRating = 1 } }))
    end)

    it("leaves both N/A for a power it does not recognise", function()
        -- A hunter shown melee numbers: neither the ranged power nor a spell one.
        assert.equal("Power: N/A Hit: N/A", ShownInCombat({ class = "HUNTER", statType = "MELEE" }))
    end)

    it("leaves N/A after a reload in combat, until the stats are readable", function()
        local client = NewClient({ secret = true })
        assert.equal("Power: N/A Hit: N/A", client:Shown(NAME))
        client:LeaveCombat()
        assert.equal("Power: 240 Hit: 2.0%", client:Shown(NAME))
    end)
end)
