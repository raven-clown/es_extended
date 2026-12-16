fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_fashions"
description "Attached fashion props worn through items, checked by the server"
author "raven-clown"
version "1.0.1"

provide "r5x_fashions"

dependencies {
    "es_extended",
}

shared_scripts {
    "config/config.general.lua",
    "config/items/**/*.lua",
    "shared/rules.lua",
}

server_scripts {
    "config/config.locale.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}

client_scripts {
    "client/main.lua",
}
