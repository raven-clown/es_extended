fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_optimize"
description "Deletes old rows from the database bit by bit, and shows props on players without creating them over the network"
author "raven-clown"
version "1.1.0"

dependencies {
    "raven_core",
    "raven_lib",
    "oxmysql",
}

shared_scripts {
    "config/config.props.lua",
    "shared/domain/props.lua",
}

client_scripts {
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.clean.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/clean.lua",
    "server/clean.lua",
    "server/props.lua",
}
