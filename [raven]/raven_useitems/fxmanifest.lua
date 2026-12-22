fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_useitems"
description "Usable items: the client animates at once, the server checks the item, job, distance and time and applies the effect"
author "raven-clown"
version "2.4.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.items.lua",
    "config/config.events.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/session.lua",
    "server/effects.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
