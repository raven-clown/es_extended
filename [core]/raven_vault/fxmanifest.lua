fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_vault"
description "Personal and shared vaults for es_extended, shown in raven_inventory"
author "Ekdanai Kummee"
version "2.0.0"

dependencies {
    "es_extended",
    "oxmysql",
    "raven_inventory",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.vaults.lua",
    "config/config.locale.lua",
}

client_scripts {
    "@raven_inventory/lib/points.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "@raven_inventory/lib/storage.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}
