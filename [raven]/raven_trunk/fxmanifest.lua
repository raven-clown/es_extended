fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_trunk"
description "Vehicle trunk storage for raven_core, shown in raven_inventory"
author "raven-clown"
version "1.8.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
    "raven_inventory",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.capacity.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.inventory.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/storage.lua",
    "@raven_lib/storage.lua",
    "shared/domain/trunk.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}
