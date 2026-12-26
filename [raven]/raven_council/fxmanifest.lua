fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_council"
description "The council of the city: a menu with everything it needs, and community service on a beach where the server picks every spot, keeps the time and counts, also after a restart"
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
    "config/config.council.lua",
    "config/config.service.lua",
    "config/config.places.lua",
    "shared/domain/features.lua",
    "shared/domain/settings.lua",
    "shared/domain/rules.lua",
    "shared/domain/book.lua",
    "shared/domain/wire.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.others.client.lua",
    "config/functions/config.functions.client.lua",
    "client/service.lua",
    "client/ask.lua",
    "client/orders.lua",
    "client/menu.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.others.server.lua",
    "config/functions/config.functions.server.lua",
    "server/council.lua",
    "server/writer.lua",
    "server/services.lua",
    "server/work.lua",
    "server/orders.lua",
    "server/desk.lua",
    "server/exports.lua",
    "server/main.lua",
}
