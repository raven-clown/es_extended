fx_version "cerulean"
game "gta5"
lua54 "yes"

name "azael_dc-serverlogs"
description "Keeps scripts written for azael_dc-serverlogs logging into raven_logs"
author "raven-clown"
version "1.1.0"

server_scripts {
    "console.lua",
    "config/shared.config.lua",
    "config/server.config.lua",
    "compat.lua",
    "forward.lua",
    "convert.lua",
    "server.lua",
}

client_script "client.lua"
