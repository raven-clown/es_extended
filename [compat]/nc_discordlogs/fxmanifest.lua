fx_version "cerulean"
game "gta5"
lua54 "yes"

name "nc_discordlogs"
description "Keeps scripts written for nc_discordlogs logging into raven_logs"
author "raven-clown"
version "1.1.0"

server_scripts {
    "console.lua",
    "config/config.general.lua",
    "config/config.main.lua",
    "config/config.functions.lua",
    "compat.lua",
    "forward.lua",
    "convert.lua",
    "server.lua",
}

client_script "client.lua"
