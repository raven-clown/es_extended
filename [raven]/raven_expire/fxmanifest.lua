fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_expire"
description "Expiring and bound items, weapons and box rewards for raven_core"
author "raven-clown"
version "2.2.0"

provide "Undg_itemexpired"

dependencies {
    "raven_core",
    "raven_lib",
    "oxmysql",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "shared/time.lua",
    "config/config.general.lua",
    "config/config.items.lua",
    "config/config.boxes.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/ledger.lua",
    "server/db.lua",
    "server/main.lua",
    "server/boxes.lua",
    "server/commands.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}
