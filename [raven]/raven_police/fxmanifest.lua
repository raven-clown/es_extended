fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_police"
description "The work of the police: a menu with rights for every job and grade, handcuffs the server keeps, an identity card, and a board of cases that is taken, closed and written down"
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
    "config/config.jobs.lua",
    "config/config.cuffs.lua",
    "config/config.actions.lua",
    "config/config.board.lua",
    "shared/domain/features.lua",
    "shared/domain/rights.lua",
    "shared/domain/wire.lua",
    "shared/domain/settings.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/me.lua",
    "client/keys.lua",
    "client/screen.lua",
    "client/people.lua",
    "client/cuffs.lua",
    "client/alerts.lua",
    "client/window.lua",
    "client/card.lua",
    "client/actions.lua",
    "client/menu.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.others.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/rules.lua",
    "shared/domain/pile.lua",
    "server/writer.lua",
    "server/officers.lua",
    "server/people.lua",
    "server/cuffs.lua",
    "server/actions.lua",
    "server/cases.lua",
    "server/history.lua",
    "server/board.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
