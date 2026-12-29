fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_police"
description "The work of the police: a menu with rights for every job and grade, handcuffs the server keeps, an identity card, a board of cases that is taken, closed and written down, charges with fines and jail, records and warrants, curfews and a countdown for vehicles that have to stop"
author "raven-clown"
version "1.5.0"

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
    "config/config.charges.lua",
    "config/config.jail.lua",
    "config/config.records.lua",
    "config/config.curfew.lua",
    "shared/domain/features.lua",
    "shared/domain/rights.lua",
    "shared/domain/wire.lua",
    "shared/domain/settings.lua",
    "shared/domain/book.lua",
    "shared/domain/ring.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "config/functions/config.phone.client.lua",
    "client/me.lua",
    "client/keys.lua",
    "client/screen.lua",
    "client/people.lua",
    "client/cuffs.lua",
    "client/alerts.lua",
    "client/window.lua",
    "client/card.lua",
    "client/jail.lua",
    "client/count.lua",
    "client/curfew.lua",
    "client/actions.lua",
    "client/menu.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/locks.lua",
    "@raven_lib/adapters/wallet.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.others.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/rules.lua",
    "shared/domain/pile.lua",
    "shared/domain/charges.lua",
    "shared/domain/term.lua",
    "shared/domain/bans.lua",
    "server/writer.lua",
    "server/numbers.lua",
    "server/officers.lua",
    "server/people.lua",
    "server/cuffs.lua",
    "server/guard.lua",
    "server/wanted.lua",
    "server/actions.lua",
    "server/cases.lua",
    "server/history.lua",
    "server/fees.lua",
    "server/jail.lua",
    "server/curfew.lua",
    "server/charge.lua",
    "server/records.lua",
    "server/pages.lua",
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
