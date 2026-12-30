fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_gameshop"
description "The shop of a server: boxes and machines in sixteen looks, a store front with packages and promotions, top ups by QR code, slip or gift link, points, changing offers and a history of all of it"
author "raven-clown"
version "1.3.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/things.lua",
    "@raven_lib/shared/domain/limits.lua",
    "config/config.general.lua",
    "config/config.effects.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.lists.lua",
    "config/config.machines.lua",
    "config/config.store.lua",
    "config/config.topup.lua",
    "config/sets/*.lua",
    "shared/domain/topup.lua",
    "shared/domain/store.lua",
    "shared/domain/book.lua",
    "shared/domain/shelf.lua",
    "shared/domain/draw.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "@raven_lib/adapters/act.lua",
    "@raven_lib/adapters/effects.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/window.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/nearby.lua",
    "@raven_lib/adapters/spots.lua",
    "@raven_lib/adapters/counters.lua",
    "@raven_lib/adapters/places.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.custom.server.lua",
    "config/functions/config.vehicles.server.lua",
    "config/functions/config.payment.server.lua",
    "config/functions/config.functions.server.lua",
    "server/waiting.lua",
    "server/prizes.lua",
    "server/purse.lua",
    "server/history.lua",
    "server/till.lua",
    "server/main.lua",
    "server/store.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
    "html/img/**/*.*",
}
