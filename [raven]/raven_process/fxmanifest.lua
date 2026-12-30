fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_process"
description "Places where raw goods become products: by hand, round after round, all at once, in furnaces and from station to station"
author "raven-clown"
version "1.0.1"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/things.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.effects.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.extensions.lua",
    "config/places/*.lua",
    "shared/domain/book.lua",
    "shared/domain/rules.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "@raven_lib/adapters/act.lua",
    "@raven_lib/adapters/effects.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/view.lua",
    "client/furnace.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/wallet.lua",
    "@raven_lib/adapters/locks.lua",
    "@raven_lib/adapters/nearby.lua",
    "shared/domain/furnace.lua",
    "shared/domain/output.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/clock.lua",
    "server/gate.lua",
    "server/trade.lua",
    "server/ledger.lua",
    "server/work.lua",
    "server/furnace.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
