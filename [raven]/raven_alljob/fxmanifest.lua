fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_alljob"
description "Gathering jobs with levels, perks, VIP and level gates and trunk delivery, gathered by hand"
author "raven-clown"
version "2.1.1"

dependencies {
    "raven_core",
    "raven_lib",
    "oxmysql",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/row.lua",
    "config/config.general.lua",
    "config/config.jobs.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/logic.lua",
    "shared/points.lua",
    "shared/catalog.lua",
    "shared/wire.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.vehicles.server.lua",
    "server/items.lua",
    "server/store.lua",
    "server/trunk.lua",
    "server/main.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/view.lua",
    "client/main.lua",
}
