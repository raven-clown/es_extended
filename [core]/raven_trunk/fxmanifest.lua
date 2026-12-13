fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_trunk"
description "Vehicle trunk storage for es_extended, shown in raven_inventory"
author "Ekdanai Kummee"
version "1.2.1"

dependencies {
    "es_extended",
    "oxmysql",
    "raven_inventory",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.capacity.lua",
    "config/config.locale.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "@raven_inventory/lib/storage.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}
