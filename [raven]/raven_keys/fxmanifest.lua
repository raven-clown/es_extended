fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_keys"
description "Vehicle locks for owners, renters and granted keys, locked by the server through the vehicle state bag"
author "raven-clown"
version "1.5.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/rights.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.extensions.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "bridge/garage.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
