fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_useitems"
description "Usable items: the client animates at once, the server checks the item, job, distance and time and applies the effect"
author "raven-clown"
version "2.0.0"

dependencies {
    "es_extended",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.items.lua",
}

server_scripts {
    "config/functions/config.functions.server.lua",
    "server/session.lua",
    "server/effects.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
