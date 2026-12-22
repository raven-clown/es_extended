fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_weather"
description "Weather, blackout and a day and night clock kept in GlobalState, with an automatic weather cycle"
author "raven-clown"
version "1.3.0"

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "shared/domain/clock.lua",
}

server_scripts {
    "config/functions/config.functions.server.lua",
    "shared/domain/state.lua",
    "shared/domain/cycle.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
