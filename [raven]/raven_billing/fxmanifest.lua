fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_billing"
description "Bills: fines, invoices, bills of staff and of other scripts, paid in a window or taken by itself when the time is over, never the last money of a player and never twice, with refunds, disputes, instalments, windows for the leaders of an agency and for staff, and exports for a phone and other scripts"
author "raven-clown"
version "1.2.0"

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
    "config/config.agencies.lua",
    "config/config.collect.lua",
    "config/config.places.lua",
    "shared/domain/bill.lua",
    "shared/domain/split.lua",
    "shared/domain/grace.lua",
    "shared/domain/issue.lua",
    "shared/domain/dispute.lua",
    "shared/domain/plan.lua",
    "shared/domain/penalty.lua",
    "shared/domain/features.lua",
    "shared/domain/wire.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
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
    "config/config.channels.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/channels.lua",
    "shared/domain/search.lua",
    "server/people.lua",
    "server/bank.lua",
    "server/payments.lua",
    "server/debtors.lua",
    "server/collect.lua",
    "server/payout.lua",
    "server/cancel.lua",
    "server/issue.lua",
    "server/dispute.lua",
    "server/days.lua",
    "server/office.lua",
    "server/desk.lua",
    "server/admin.lua",
    "server/commands.lua",
    "server/remote.lua",
    "server/exports.lua",
    "server/clean.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
