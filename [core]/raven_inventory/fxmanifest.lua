fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_inventory"
description "Inventory UI, hotbar and player search for es_extended"
author "raven-clown"
version "1.6.0"

dependencies {
    "es_extended",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.filters.lua",
    "config/config.items.lua",
    "config/config.accounts.lua",
    "config/config.weapons.lua",
    "config/config.search.lua",
    "config/config.locale.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "lib/storeview.lua",
    "client/main.lua",
    "client/shortcuts.lua",
    "client/weapons.lua",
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
