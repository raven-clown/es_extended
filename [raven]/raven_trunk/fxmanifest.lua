fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_trunk"
description "Vehicle trunk storage for raven_core, shown in raven_inventory"
author "raven-clown"
version "1.14.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
    "raven_inventory",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.capacity.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/trunk.lua",
}

client_scripts {
    "@raven_lib/shared/domain/storage.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.inventory.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/storage.lua",
    "@raven_lib/storage.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}
