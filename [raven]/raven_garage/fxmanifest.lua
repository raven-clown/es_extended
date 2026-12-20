fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_garage"
description "Garages, pounds and store points for raven_core owned_vehicles"
author "raven-clown"
version "2.10.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
    "raven_inventory",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/garages/*.lua",
    "config/pounds/*.lua",
    "config/stores/*.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "config/functions/config.functions.server.lua",
    "server/history.lua",
    "server/vehicles.lua",
    "server/vault_route.lua",
    "server/rent_rules.lua",
    "server/expiry.lua",
    "server/rentals.lua",
    "server/main.lua",
    "server/keys.lua",
    "server/watch.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
    "html/img/*.*",
    "html/img/vehicles/*.*",
}
