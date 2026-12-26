fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_skin"
description "Characters: a creator for new ones, shops for clothes, hair, masks, hats, glasses, jewellery and faces, a wardrobe with outfits to wear and to send, pieces only for a job, a gang, a rank or an item, and a staff menu to lock pieces while looking at them"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/shared/domain/row.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.features.lua",
    "config/config.prices.lua",
    "config/config.shops.lua",
    "config/config.wardrobe.lua",
    "config/config.locks.lua",
    "config/config.staff.lua",
    "config/config.pieces.lua",
    "shared/domain/parts.lua",
    "shared/domain/who.lua",
    "shared/domain/locks.lua",
    "shared/domain/features.lua",
    "shared/domain/wire.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/stage.lua",
    "client/pieces.lua",
    "client/window.lua",
    "client/offer.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/adapters/locks.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/stock.lua",
    "server/closet.lua",
    "server/shop.lua",
    "server/wardrobe.lua",
    "server/staff.lua",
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
