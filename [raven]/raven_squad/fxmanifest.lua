fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_squad"
description "Shows the members of a job or a team to each other on the map, with their vehicle, heading and who is down"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.blips.lua",
    "config/config.events.lua",
    "config/squads/*.lua",
    "shared/domain/wire.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "shared/domain/board.lua",
    "client/blips.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/roster.lua",
    "shared/domain/changes.lua",
    "server/look.lua",
    "server/squads.lua",
    "server/main.lua",
}
