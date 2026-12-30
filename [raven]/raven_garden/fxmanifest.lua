fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_garden"
description "Plants of the players: seeds, water, fertiliser and harvests, with growth worked out from the time and nothing of it an entity of the server"
author "raven-clown"
version "1.0.0"

dependencies {
    "/onesync",
    "raven_core",
    "raven_lib",
    "oxmysql",
}

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/notice.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.plants.lua",
    "config/config.tools.lua",
    "config/config.zones.lua",
    "config/config.look.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/check.lua",
    "shared/domain/features.lua",
    "shared/domain/growth.lua",
    "shared/domain/grid.lua",
    "shared/domain/zones.lua",
    "shared/domain/can.lua",
    "shared/domain/wire.lua",
    "shared/domain/settings.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "shared/domain/target.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/field.lua",
    "client/draw.lua",
    "client/ground.lua",
    "client/plate.lua",
    "client/work.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/locks.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/yield.lua",
    "server/setup.lua",
    "server/clock.lua",
    "server/store.lua",
    "server/near.lua",
    "server/moves.lua",
    "server/work.lua",
    "server/staff.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
