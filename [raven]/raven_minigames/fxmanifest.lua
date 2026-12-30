fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_minigames"
description "Twenty four short games other scripts start and wait for: won or lost"
author "raven-clown"
version "1.6.1"

dependencies {
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/shared/domain/row.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.games.lua",
    "config/config.presets.lua",
    "config/config.events.lua",
    "shared/domain/games.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "server/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
}
