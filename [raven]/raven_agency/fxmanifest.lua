fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_agency"
description "The jobs people work for together: duty and its hours counted by the server, members out of the real job, invitations that are answered, ranks, pay out of the account of the agency, and a history of all of it"
author "raven-clown"
version "1.1.0"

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
    "config/config.agencies.lua",
    "config/config.duty.lua",
    "config/config.members.lua",
    "config/config.pay.lua",
    "shared/domain/features.lua",
    "shared/domain/settings.lua",
    "shared/domain/book.lua",
    "shared/domain/wire.lua",
    "shared/domain/pay.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/keys.lua",
    "client/screen.lua",
    "client/points.lua",
    "client/invite.lua",
    "client/window.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/adapters/locks.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.others.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/rules.lua",
    "shared/domain/span.lua",
    "server/writer.lua",
    "server/people.lua",
    "server/history.lua",
    "server/shifts.lua",
    "server/idle.lua",
    "server/gear.lua",
    "server/roster.lua",
    "server/jobs.lua",
    "server/duty.lua",
    "server/invites.lua",
    "server/payroll.lua",
    "server/board.lua",
    "server/paydesk.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
