fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_ambulance"
description "Being down and getting up again: the server confirms a death and keeps its time, a screen with real choices also inside of events, medics who treat for a bill, and every case written down"
author "raven-clown"
version "1.4.1"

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
    "config/config.death.lua",
    "config/config.treatments.lua",
    "config/config.calls.lua",
    "config/config.dispatch.lua",
    "shared/domain/features.lua",
    "shared/domain/zones.lua",
    "shared/domain/queue.lua",
    "shared/domain/settings.lua",
    "shared/domain/wait.lua",
    "shared/domain/mode.lua",
    "shared/domain/wire.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "@raven_lib/adapters/act.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "config/functions/config.phone.client.lua",
    "client/camera.lua",
    "client/screen.lua",
    "client/keys.lua",
    "client/down.lua",
    "client/dispatch.lua",
    "client/medic.lua",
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
    "shared/domain/crew.lua",
    "server/medics.lua",
    "server/fees.lua",
    "server/cases.lua",
    "server/modes.lua",
    "server/down.lua",
    "server/blacklist.lua",
    "server/records.lua",
    "server/quiet.lua",
    "server/dispatch.lua",
    "server/calls.lua",
    "server/service.lua",
    "server/treat.lua",
    "server/desk.lua",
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
