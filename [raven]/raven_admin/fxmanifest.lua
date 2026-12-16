fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_admin"
author "raven-clown"
description "Staff panel: roles by rank, bans with hardware IDs, player search, profiles, giving, self tools, weather and time"
version "1.2.1"

dependencies {
    "es_extended",
    "oxmysql",
}

shared_scripts {
    "config/config.general.lua",
    "config/config.locale.lua",
    "shared/clock.lua",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/lib/perms.lua",
    "server/lib/ids.lua",
    "server/lib/sql.lua",
    "server/lib/input.lua",
    "server/lib/cart.lua",
    "server/lib/tools.lua",
    "server/lib/box.lua",
    "server/lib/char.lua",
    "server/lib/group.lua",
    "server/lib/sweep.lua",
    "server/lib/links.lua",
    "server/lib/reports.lua",
    "server/lib/duty.lua",
    "server/lib/restart.lua",
    "server/lib/feed.lua",
    "server/lib/plate.lua",
    "server/store.lua",
    "server/players.lua",
    "server/staff.lua",
    "server/bans.lua",
    "server/avatars.lua",
    "server/core.lua",
    "server/chars.lua",
    "server/self.lua",
    "server/world.lua",
    "server/reports.lua",
    "server/duty.lua",
    "server/restart.lua",
    "server/feed.lua",
    "server/actions/players.lua",
    "server/actions/discipline.lua",
    "server/actions/economy.lua",
    "server/actions/control.lua",
    "server/actions/assets.lua",
    "server/actions/chars.lua",
    "server/actions/garage.lua",
    "server/main.lua",
}

client_scripts {
    "client/base64.lua",
    "client/main.lua",
    "client/tools.lua",
    "client/control.lua",
    "client/world.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
}
