-- Eltruism's crit and haste datatext, with the addon in between.

local NAME = "Eltruism Stats 1"

describe(NAME, function()
    it("shows what Eltruism shows while the stats are readable", function()
        assert.equal("Crit: 5.0% Haste: 0.0%", NewClient():Shown(NAME))
    end)

    it("shows the real numbers in combat instead of N/A, and follows them", function()
        local client = NewClient()
        client:EnterCombat()
        client.stats.meleeCrit, client.stats.meleeHaste = 10, 30
        client:Fire("UNIT_STATS")
        assert.equal("Crit: 10.0% Haste: 30.0%", client:Shown(NAME))
    end)

    it("keeps to the spell numbers for a caster", function()
        local client = NewClient({ class = "MAGE", statType = "SPELL" })
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        assert.equal("Crit: 9.0% Haste: 3.0%", client:Shown(NAME))
    end)

    it("keeps to the ranged numbers for a hunter", function()
        local client = NewClient({ class = "HUNTER", statType = "RANGED" })
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        assert.equal("Crit: 6.0% Haste: 15.0%", client:Shown(NAME))
    end)

    it("follows a change of spec made outside combat", function()
        local client = NewClient()
        client.statType = "SPELL"
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        assert.equal("Crit: 9.0% Haste: 3.0%", client:Shown(NAME))
    end)

    it("keeps ElvUI's value colour, also when it changes in combat", function()
        local client = NewClient()
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        client:SetValueColor("|cff00ff00")
        client:Fire("UNIT_STATS")
        assert.equal("Crit: |cff00ff005.0%|r Haste: |cff00ff000.0%|r", client:ShownRaw(NAME))
    end)

    it("updates when the stats become readable again", function()
        local client = NewClient()
        client:EnterCombat()
        client:Fire("UNIT_STATS")
        client.stats.meleeCrit = 7
        client:LeaveCombat()
        assert.equal("Crit: 7.0% Haste: 0.0%", client:Shown(NAME))
    end)

    it("leaves N/A after a reload in combat, until the stats are readable", function()
        local client = NewClient({ secret = true })
        assert.equal("Crit: N/A Haste: N/A", client:Shown(NAME))
        client:LeaveCombat()
        assert.equal("Crit: 5.0% Haste: 0.0%", client:Shown(NAME))
    end)

    it("does nothing when Eltruism has no such datatext", function()
        assert.has_no.errors(function()
            NewClient({ noDatatexts = true })
        end)
    end)
end)
