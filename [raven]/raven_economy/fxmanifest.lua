fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_economy"
description "Shops, sell points, item exchanges and daily missions configured per shop point, checked by the server"
author "raven-clown"
version "1.0.1"

dependencies {
    "es_extended",
    "oxmysql",
    "raven_inventory",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/shops/*.lua",
    "shared/catalog.lua",
}

client_scripts {
    "@raven_inventory/lib/points.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "config/functions/config.functions.server.lua",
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
