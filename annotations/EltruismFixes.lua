---@meta
-- Editor-only types: the addon's own table, and the parts of ElvUI's DataTexts module and of
-- Eltruism's datatexts it touches. Not in the .toc, not in releases.

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The table the addon's files share.
---@class EltruismFixes
---@field Datatext fun(name: string): ElvUIDataText?
---@field FixDatatext fun(name: string, read: (fun(): string?, string?), learn?: fun(first: number|string, second: number|string))
---@field IsShown fun(value: number?, shown: number|string): boolean
---@field Log fun(category: string, text: string, problem: string?)

---ElvUI's global: { E, L, V, P, G }; the addon uses the engine (E) and the locale (L).
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [2] table<string, string>

---@type ElvUIGlobal
ElvUI = nil

---@class ElvUIEngine
---@field myclass string
---@field media ElvUIMedia
---@field global { datatexts: { settings: { System: { showTooltip: boolean } } } }
---@field GetModule fun(self: ElvUIEngine, name: "DataTexts"): ElvUIDataTexts

---@class ElvUIMedia
---@field hexvaluecolor string the value colour, as "|cffrrggbb"

---@class ElvUIDataTexts
---@field RegisteredDataTexts table<string, ElvUIDataText?>
---@field tooltip GameTooltip

---A registered datatext; ElvUI registers its events and sets eventFunc as OnEvent at login.
---@class ElvUIDataText
---@field events string[]
---@field eventFunc fun(panel: ElvUIDataTextPanel|EltruismFixesStandInPanel, event?: string)
---@field onEnter fun(panel: ElvUIDataTextPanel, slow?: number)
---@field onLeave fun(panel: ElvUIDataTextPanel)
---@field onClick fun(panel: ElvUIDataTextPanel, button: string)

---A slot of a datatext panel.
---@class ElvUIDataTextPanel
---@field text FontString

---What Eltruism draws on instead of the real panel.
---@class EltruismFixesStandInPanel
---@field text EltruismFixesStandInText

---@class EltruismFixesStandInText
---@field SetFormattedText fun(self: EltruismFixesStandInText, fmt: string, first: number|string, second: number|string)
