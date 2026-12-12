---@meta
-- Editor-only types: the addon's own table, and the parts of ElvUI's DataTexts module and of
-- Eltruism's datatexts it touches. Not in the .toc, not in releases.

---The table the addon's files share.
---@class EltruismFixes
---@field Datatext fun(name: string): ElvUIDataText?
---@field FixDatatext fun(name: string, read: (fun(): string?, string?), learn?: fun(first: number|string, second: number|string))
---@field IsShown fun(value: number?, shown: number|string): boolean

---ElvUI's global: { E, L, V, P, G }; the addon uses the engine (E) and the locale (L).
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [2] table<string, string>

---@type ElvUIGlobal
ElvUI = nil

---@class ElvUIEngine
---@field myclass string
---@field media ElvUIMedia
---@field GetModule fun(self: ElvUIEngine, name: "DataTexts"): ElvUIDataTexts

---@class ElvUIMedia
---@field hexvaluecolor string the value colour, as "|cffrrggbb"

---@class ElvUIDataTexts
---@field RegisteredDataTexts table<string, ElvUIDataText?>

---A registered datatext; ElvUI registers its events and sets eventFunc as OnEvent at login.
---@class ElvUIDataText
---@field events string[]
---@field eventFunc fun(panel: ElvUIDataTextPanel|EltruismFixesStandInPanel)

---A slot of a datatext panel.
---@class ElvUIDataTextPanel
---@field text FontString

---What Eltruism draws on instead of the real panel.
---@class EltruismFixesStandInPanel
---@field text EltruismFixesStandInText

---@class EltruismFixesStandInText
---@field SetFormattedText fun(self: EltruismFixesStandInText, fmt: string, first: number|string, second: number|string)
