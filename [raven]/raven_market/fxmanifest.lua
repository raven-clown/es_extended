fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_market"
description "Shops for players: a general shop for cash or bank with tax, a gang shop for tickets, the welfare of a gang and its rewards, each in a popup of its own at places on the map, and no purchase that is only half done"
author "raven-clown"
version "1.1.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/shared/domain/row.lua",
    "@raven_lib/shared/domain/things.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.features.lua",
    "config/config.places.lua",
    "config/goods/*.lua",
    "shared/domain/features.lua",
    "shared/domain/price.lua",
    "shared/domain/goods.lua",
    "shared/domain/cart.lua",
    "shared/domain/places.lua",
    "shared/domain/wire.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/window.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/locks.lua",
    "@raven_lib/adapters/wallet.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.calls.server.lua",
    "config/functions/config.gangs.server.lua",
    "config/functions/config.garage.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/order.lua",
    "server/stock.lua",
    "server/hands.lua",
    "server/shop.lua",
    "server/orders.lua",
    "server/desk.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
