fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_playersname"
description "Names over the heads of players with id, job, ping, health and armor, and rules for who sees which part of whom"
author "raven-clown"
version "1.2.0"

dependencies {
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.parts.lua",
    "config/config.look.lua",
    "config/config.locale.lua",
    "shared/domain/rules.lua",
    "shared/domain/mode.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "shared/domain/label.lua",
    "shared/domain/slots.lua",
    "client/draw.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/layers.lua",
    "server/main.lua",
}

files {
    "html/index.html",
    "html/assets/*.*",
}
