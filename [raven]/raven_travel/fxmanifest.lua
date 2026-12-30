fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_travel"
description "Pick a place from a picture and go there. With a price, opening hours, jobs, gangs, levels and items, a countdown a hit ends, and vehicles that come along. The server checks and moves"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/shared/domain/things.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.features.lua",
    "config/config.destinations.lua",
    "config/config.points.lua",
    "shared/domain/features.lua",
    "shared/domain/book.lua",
    "shared/domain/rules.lua",
    "shared/domain/wire.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/window.lua",
    "client/journey.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.state.server.lua",
    "config/functions/config.functions.server.lua",
    "server/trips.lua",
    "server/desk.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
    "images/*.*",
}
