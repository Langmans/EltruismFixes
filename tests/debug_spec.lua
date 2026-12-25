-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has each datatext fixed, and those Eltruism does not have", function()
        NewClient()
        assert.are.equal("EltruismFixes: datatext~fixed: Eltruism Stats 1", lines[1])
        lines = {}
        NewClient({ noDatatexts = true, noSystem = true })
        assert.are.equal("EltruismFixes: WARN~datatext~not in Eltruism: Eltruism Stats 1", lines[1])
    end)

    it("has where power and hit come from in combat, when that changes", function()
        local client = NewClient()
        lines = {}
        client:Fire("UNIT_STATS")
        assert.are.same({}, lines)
        client.stats.effectivePower = 900
        client:Fire("UNIT_STATS")
        assert.are.same({ "EltruismFixes: stats~power: its parts, hit: known" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "EltruismFixes: skin~a || b ≈8 100%" }, lines)
    end)
end)
