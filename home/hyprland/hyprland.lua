package.path = package.path .. ";" .. debug.getinfo(1, "S").source:sub(2):gsub("/[^/]+$", "") .. "/lua/?.lua"

require("init")

-- DMS Include Configs
require("dms.outputs")
require("dms.cursor")
require("dms.windowrules")
require("dms.binds")
require("dms.binds-user")
require("dms.input")
require("dms.layout")
