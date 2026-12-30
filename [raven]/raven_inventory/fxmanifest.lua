fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_inventory"
description "Inventory UI, hotbar, player search and robbing for raven_core"
author "raven-clown"
version "1.21.1"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.filters.lua",
    "config/config.items.lua",
    "config/config.accounts.lua",
    "config/config.weapons.lua",
    "config/config.search.lua",
    "config/config.rob.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "@raven_lib/shared/domain/robrules.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "@raven_lib/shared/domain/storeview.lua",
    "client/main.lua",
    "client/containers.lua",
    "client/shortcuts.lua",
    "client/weapons.lua",
    "client/rob.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "server/robbans.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
    "html/img/assets/*.*",
    "html/img/items/*.*",
}
