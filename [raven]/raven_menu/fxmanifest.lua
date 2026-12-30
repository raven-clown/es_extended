fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_menu"
description "The menus scripts open with ESX.UI.Menu.Open: rows to choose from, a field to type in and a table with buttons"
author "raven-clown"
version "1.1.1"

dependencies {
    "raven_core",
    "raven_lib",
}

provide "esx_menu_default"
provide "esx_menu_dialog"
provide "esx_menu_list"

shared_scripts {
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.keys.lua",
    "config/config.menus.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/settings.lua",
}

client_scripts {
    "@raven_lib/adapters/hooks.lua",
    "shared/domain/rows.lua",
    "shared/domain/answers.lua",
    "shared/domain/stack.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/page.lua",
    "client/menus.lua",
    "client/keys.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
