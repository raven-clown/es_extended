fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_weather"
description "Weather, blackout and a day and night clock kept in GlobalState, with the weather of a real place or an automatic cycle"
author "raven-clown"
version "1.6.1"

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "shared/domain/clock.lua",
}

server_scripts {
    "server/console.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/state.lua",
    "shared/domain/cycle.lua",
    "shared/domain/real.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
