require("monitors")
require("look")
require("input")
require("rules")
require("binds")
require("autostart")

-- this machine only, see local.example.lua
if package.searchpath("local", package.path) then
    require("local")
end
