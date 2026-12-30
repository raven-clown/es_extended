fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_economy"
description "Shops, sell points, item exchanges and daily missions configured per shop point, checked by the server"
author "raven-clown"
version "1.9.1"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
    "raven_inventory",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/row.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/shops/*.lua",
    "shared/catalog.lua",
    "shared/domain/view.lua",
    "shared/domain/tickets.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.gangs.server.lua",
    "server/period.lua",
    "server/usage.lua",
    "server/trade.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
}
