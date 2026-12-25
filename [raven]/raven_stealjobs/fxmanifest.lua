fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_stealjobs"
description "Stealing from props of the map, from points and from props placed there, with cooldowns, police, minigames and keys to hold"
author "raven-clown"
version "1.2.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/things.lua",
    "config/config.general.lua",
    "config/config.effects.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/jobs/*.lua",
    "shared/domain/jobs.lua",
    "shared/domain/theft.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "@raven_lib/adapters/act.lua",
    "@raven_lib/adapters/effects.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/props.lua",
    "client/alert.lua",
    "client/debug.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/nearby.lua",
    "@raven_lib/adapters/spots.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/cooldowns.lua",
    "server/police.lua",
    "server/main.lua",
}
