fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_alljob"
description "Gathering jobs with levels, perks, VIP and level gates and trunk delivery, gathered by hand"
author "raven-clown"
version "1.2.0"

dependencies {
    "es_extended",
    "oxmysql",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.jobs.lua",
    "config/config.locale.lua",
    "shared/logic.lua",
    "shared/points.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.vehicles.server.lua",
    "server/items.lua",
    "server/store.lua",
    "server/trunk.lua",
    "server/main.lua",
}

client_scripts {
    "client/main.lua",
}
