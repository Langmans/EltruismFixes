-- Eltruism's armor and dodge datatext and its spell haste one, with the addon in between.

describe("Eltruism Stats 3", function()
    local NAME = "Eltruism Stats 3"

    it("shows what Eltruism shows while the stats are readable", function()
        assert.equal("Armor: 1,234 Dodge: 6.25%", NewClient():Shown(NAME))
    end)

    it("shows armor and dodge in combat, and follows them", function()
        local client = NewClient()
        client:EnterCombat()
        client.stats.armor, client.stats.dodge = 900, 8
        client:Fire("UNIT_STATS")
        assert.equal("Armor: 900 Dodge: 8.00%", client:Shown(NAME))
    end)

    it("shows them after a reload in combat too", function()
        assert.equal("Armor: 1,234 Dodge: 6.25%", NewClient({ secret = true }):Shown(NAME))
    end)
end)

describe("Eltruism Spellhaste", function()
    local NAME = "Eltruism Spellhaste"

    it("shows what Eltruism shows while the stats are readable", function()
        assert.equal("Spell Haste: 1.5%", NewClient():Shown(NAME))
    end)

    it("shows the number in combat instead of erroring", function()
        local client = NewClient()
        client:EnterCombat()
        client.stats.hasteRating = 4
        client:SetValueColor("|cff00ff00")
        client:Fire("UNIT_STATS")
        assert.equal("Spell Haste: |cff00ff004.00%|r", client:ShownRaw(NAME))
    end)
end)
