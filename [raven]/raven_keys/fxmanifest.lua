fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_keys"
description "Vehicle locks for owners, renters and granted keys, locked by the server through the vehicle state bag"
author "raven-clown"
version "1.2.1"

dependencies {
    "raven_core",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
}

server_scripts {
    "config/functions/config.functions.server.lua",
    "server/rights.lua",
    "server/main.lua",
}

client_scripts {
    "client/main.lua",
}
