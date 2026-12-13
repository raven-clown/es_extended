fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_expire"
description "Expiring and bound items, weapons and box rewards for es_extended"
author "Ekdanai Kummee"
version "1.0.1"

provide "Undg_itemexpired"

dependencies {
    "es_extended",
    "oxmysql",
}

shared_scripts {
    "shared/time.lua",
    "config/config.general.lua",
    "config/config.items.lua",
    "config/config.boxes.lua",
    "config/config.locale.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "config/functions/config.functions.server.lua",
    "server/ledger.lua",
    "server/db.lua",
    "server/main.lua",
    "server/boxes.lua",
    "server/commands.lua",
}
