fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_garage"
description "Garages, pounds, store points, rentals and vehicle keys"
author "raven-clown"
version "3.4.0"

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
    "shared/domain/wire.lua",
    "shared/domain/groups.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/garages/*.lua",
    "config/pounds/*.lua",
    "config/stores/*.lua",
}

client_scripts {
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
    "shared/domain/garage.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.groups.server.lua",
    "server/history.lua",
    "server/vehicles.lua",
    "server/groups.lua",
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
