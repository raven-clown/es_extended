fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_hud"
description "The screen of a player: health, food and voice below the map, dials for every kind of vehicle in two layouts, a car panel with rules about who works what, and seat belts"
author "raven-clown"
version "1.0.0"

dependencies {
    "/onesync",
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/notice.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.look.lua",
    "config/config.vehicles.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/check.lua",
    "shared/domain/features.lua",
    "shared/domain/settings.lua",
    "shared/domain/values.lua",
    "shared/domain/rights.lua",
}

client_scripts {
    "shared/domain/changes.lua",
    "shared/domain/hiders.lua",
    "shared/domain/places.lua",
    "shared/domain/map.lua",
    "shared/domain/vehicles.lua",
    "shared/domain/belt.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.voice.client.lua",
    "config/functions/config.functions.client.lua",
    "client/page.lua",
    "client/map.lua",
    "client/view.lua",
    "client/status.lua",
    "client/belt.lua",
    "client/car.lua",
    "client/panel.lua",
    "client/acts.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/duty.lua",
    "shared/domain/seats.lua",
    "server/setup.lua",
    "server/duty.lua",
    "server/vehicle.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
