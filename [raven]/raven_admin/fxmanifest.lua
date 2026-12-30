fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_admin"
author "raven-clown"
description "Staff panel: roles by rank, bans with hardware IDs, player search, profiles, giving, self tools, weather and time"
version "1.15.3"

dependencies {
    "raven_core",
    "raven_lib",
    "oxmysql",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/row.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/clock.lua",
    "shared/perms.lua",
    "shared/wire.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.resources.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.city.server.lua",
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
    "server/store.lua",
    "server/players.lua",
    "server/staff.lua",
    "server/bans.lua",
    "server/autoban.lua",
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
    "server/actions/city.lua",
    "server/actions/clothes.lua",
    "server/main.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/view.lua",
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
