fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_rewards"
description "Rewards for being there: for the time online today, a calendar of days and hours with a normal and a premium track, and a bonus for days in a row. The server counts, and a reward is given once"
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
    "@raven_lib/shared/domain/things.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.features.lua",
    "config/config.rewards.lua",
    "shared/domain/days.lua",
    "shared/domain/features.lua",
    "shared/domain/book.lua",
    "shared/domain/rules.lua",
    "shared/domain/wire.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/window.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/locks.lua",
    "@raven_lib/adapters/wallet.lua",
    "shared/domain/claim.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.garage.server.lua",
    "config/functions/config.custom.server.lua",
    "config/functions/config.functions.server.lua",
    "server/people.lua",
    "server/hands.lua",
    "server/claims.lua",
    "server/desk.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
