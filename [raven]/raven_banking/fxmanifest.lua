fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_banking"
description "A bank: main, savings, shared and job accounts with numbers, members and rights, ATMs and branches, deposits, withdrawals and transfers that survive a crash, a history of all of it and exports for other scripts"
author "raven-clown"
version "1.7.1"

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
    "config/config.rights.lua",
    "config/config.accounts.lua",
    "config/config.channels.lua",
    "config/config.atms.lua",
    "config/config.places.lua",
    "shared/domain/number.lua",
    "shared/domain/limits.lua",
    "shared/domain/move.lua",
    "shared/domain/office.lua",
    "shared/domain/wire.lua",
    "shared/domain/envelope.lua",
    "shared/domain/features.lua",
    "shared/domain/rights.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/window.lua",
    "client/admin.lua",
    "client/scan.lua",
    "client/place.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.gangs.server.lua",
    "server/locks.lua",
    "server/people.lua",
    "server/accounts.lua",
    "server/history.lua",
    "server/members.lua",
    "server/changes.lua",
    "server/main_account.lua",
    "server/moves.lua",
    "server/places.lua",
    "server/main.lua",
    "server/remote.lua",
    "server/bills.lua",
    "server/gangs.lua",
    "server/envelopes.lua",
    "server/pin.lua",
    "server/confirm.lua",
    "server/goals.lua",
    "server/favorites.lua",
    "server/privacy.lua",
    "server/slips.lua",
    "server/approvals.lua",
    "server/payroll.lua",
    "server/schedules.lua",
    "server/salaries.lua",
    "server/sharing.lua",
    "server/closing.lua",
    "server/freeze.lua",
    "shared/domain/search.lua",
    "server/admin.lua",
    "server/exports.lua",
    "server/clean.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
