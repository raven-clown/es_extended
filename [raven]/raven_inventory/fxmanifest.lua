fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_inventory"
description "Inventory UI, hotbar, player search and robbing for raven_core"
author "raven-clown"
version "1.10.0"

dependencies {
    "raven_core",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.filters.lua",
    "config/config.items.lua",
    "config/config.accounts.lua",
    "config/config.weapons.lua",
    "config/config.search.lua",
    "config/config.rob.lua",
    "config/config.locale.lua",
    "lib/robrules.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "lib/storeview.lua",
    "client/main.lua",
    "client/shortcuts.lua",
    "client/weapons.lua",
    "client/rob.lua",
}

server_scripts {
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
    "html/img/assets/*.*",
    "html/img/items/*.*",
    "lib/points.lua",
}
