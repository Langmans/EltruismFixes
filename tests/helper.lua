-- Loaded once by busted before the spec files (see .busted). Reads the addon's .toc for the files it
-- loads, in order, and defines NewClient (tests/wow.lua). busted runs from the repository root.

local sh = require("tests.sh")

local tocName
for _, name in ipairs(sh.list(".")) do
    if name:match("%.toc$") then tocName = name end
end
ADDON_NAME = assert(tocName, "no .toc in the repository root"):gsub("%.toc$", "")

TOC_FILES = {}
for line in sh.read(tocName):gmatch("[^\r\n]+") do
    line = line:match("^%s*(.-)%s*$")
    if line ~= "" and not line:match("^#") then TOC_FILES[#TOC_FILES + 1] = line:gsub("\\", "/") end
end

dofile("tests/wow.lua")
