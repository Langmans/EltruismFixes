---@meta
-- Editor-only types: the parts of ElvUI's DataTexts module and of Eltruism's datatext the addon
-- touches. Not in the .toc, not in releases.

---ElvUI's global: { E, L, V, P, G }; the addon uses the engine (E).
---@class ElvUIGlobal
---@field [1] ElvUIEngine

---@type ElvUIGlobal
ElvUI = nil

---@class ElvUIEngine
---@field myclass string
---@field GetModule fun(self: ElvUIEngine, name: "DataTexts"): ElvUIDataTexts

---@class ElvUIDataTexts
---@field RegisteredDataTexts table<string, ElvUIDataText?>

---A registered datatext; ElvUI registers its events and sets eventFunc as OnEvent at login.
---@class ElvUIDataText
---@field events string[]
---@field eventFunc fun(panel: ElvUIDataTextPanel|EltruismFixesStandInPanel)

---A slot of a datatext panel.
---@class ElvUIDataTextPanel
---@field text FontString

---What Eltruism draws on instead of the real panel; its text takes "N/A" twice for secret stats.
---@class EltruismFixesStandInPanel
---@field text EltruismFixesStandInText

---@class EltruismFixesStandInText
---@field SetFormattedText fun(self: EltruismFixesStandInText, fmt: string, crit: number|string, haste: number|string)
