fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_fashions"
description "Attached fashion props worn through items, checked by the server"
author "raven-clown"
version "2.2.0"

provide "r5x_fashions"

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
    "config/items/**/*.lua",
    "shared/rules.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
