fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_weather"
description "Weather, blackout and a day and night clock kept in GlobalState, with an automatic weather cycle"
author "raven-clown"
version "1.0.0"

provide "raven_syns"

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "shared/clock.lua",
}

server_scripts {
    "server/state.lua",
    "server/cycle.lua",
    "server/main.lua",
}

client_scripts {
    "client/main.lua",
}
