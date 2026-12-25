-- The System datatext (System.lua): what it costs to have the mouse on it.

describe("the System datatext", function()
    local client, system, panel

    local function start(opts)
        client = NewClient(opts)
        system, panel = client.system, { text = {} }
    end
    before_each(function()
        start()
        client.listener.run()
    end)

    it("measures the addons' memory behind the loading screen, not under the mouse", function()
        assert.are.equal("PLAYER_ENTERING_WORLD", client.listener.event)
        assert.are.equal(1, client.measured)
        system.onEnter(panel)
        for _ = 1, 10 do
            system.onUpdate(panel, 1)
        end
        system.onLeave(panel)
        system.onEnter(panel)
        assert.are.equal(1, client.measured)
        assert.are.same({ "Latency", "Memory", "Memory as of 20:15. Shift: measure again" }, client.tooltip)
    end)

    it("measures again when you press Shift, but not when you let go or fight", function()
        system.onEnter(panel)
        client.shift = true
        system.eventFunc(panel, "MODIFIER_STATE_CHANGED")
        assert.are.equal(2, client.measured)
        client.shift = false
        system.eventFunc(panel, "MODIFIER_STATE_CHANGED")
        assert.are.equal(2, client.measured)
        client.shift, client.combat = true, true
        system.eventFunc(panel, "MODIFIER_STATE_CHANGED")
        assert.are.equal(2, client.measured)
        assert.are.equal(3, #client.tooltip)
        system.onUpdate(panel, 1)
        assert.are.equal(2, client.measured)
    end)

    it("shows what is left after you cleaned up with Shift and a click", function()
        system.onEnter(panel)
        system.onClick(panel, "LeftButton")
        assert.are.equal(1, client.measured)
        client.shift = true
        system.onClick(panel, "RightButton")
        assert.are.equal("RightButton", client.clicked)
        assert.are.equal(2, client.measured)
    end)

    it("still makes its list of addons, and measures their time while that is kept", function()
        system.eventFunc(panel, "ELVUI_FORCE_UPDATE")
        assert.is_true(client.listed)
        assert.is_nil(client.cpuMeasured)
        start({ profiling = true })
        client.listener.run()
        assert.is_true(client.cpuMeasured)
    end)

    it("adds nothing to a tooltip that is off", function()
        start({ noTooltip = true })
        system.onEnter(panel)
        assert.are.same({}, client.tooltip)
    end)

    it("logs how long measuring took, and that ElvUI has no such datatext", function()
        local lines = {}
        _G.DLAPI = {
            DebugLog = function(_, format, ...)
                lines[#lines + 1] = format:format(...)
            end,
        }
        client.listener.run()
        assert.are.equal("memory~measured in 180 ms", lines[1])
        start({ noSystem = true })
        assert.is_truthy(table.concat(lines, "\n"):find("WARN~datatext~not in ElvUI: System", 1, true))
        assert.is_nil(client.listener)
        _G.DLAPI = nil
    end)
end)
