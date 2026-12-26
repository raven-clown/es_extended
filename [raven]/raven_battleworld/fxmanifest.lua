fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_battleworld"
description "Fights between two sides that run by themselves: rooms, arenas, a limit for each weapon, breaks for buffs, a score bar and a table in two looks, a winner in 3D, and every match and every kill written down"
author "raven-clown"
version "1.3.0"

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
    "config/config.room.lua",
    "config/config.match.lua",
    "config/config.council.lua",
    "config/config.history.lua",
    "config/config.weapons.lua",
    "config/config.arenas.lua",
    "config/config.kits.lua",
    "config/config.schedule.lua",
    "config/config.challenge.lua",
    "config/config.spectate.lua",
    "config/config.prizes.lua",
    "config/config.screen.lua",
    "shared/domain/read.lua",
    "shared/domain/features.lua",
    "shared/domain/arena.lua",
    "shared/domain/weapons.lua",
    "shared/domain/kits.lua",
    "shared/domain/calendar.lua",
    "shared/domain/boards.lua",
    "shared/domain/play.lua",
    "shared/domain/tape.lua",
    "shared/domain/prizes.lua",
    "shared/domain/settings.lua",
    "shared/domain/rules.lua",
    "shared/domain/wire.lua",
}

client_scripts {
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.others.client.lua",
    "config/functions/config.functions.client.lua",
    "client/screen.lua",
    "client/keys.lua",
    "client/window.lua",
    "client/state.lua",
    "client/body.lua",
    "client/zone.lua",
    "client/hand.lua",
    "client/faces.lua",
    "client/copies.lua",
    "client/lens.lua",
    "client/again.lua",
    "client/scene.lua",
    "client/pages.lua",
    "client/council.lua",
    "client/stands.lua",
    "client/chat.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "@raven_lib/shared/domain/marks.lua",
    "@raven_lib/adapters/wallet.lua",
    "config/config.database.lua",
    "config/config.database.history.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.others.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/code.lua",
    "shared/domain/flow.lua",
    "shared/domain/limits.lua",
    "shared/domain/tally.lua",
    "shared/domain/reports.lua",
    "server/book.lua",
    "server/records.lua",
    "server/points.lua",
    "server/rewards.lua",
    "server/lookup.lua",
    "server/extra.lua",
    "server/state.lua",
    "server/sides.lua",
    "server/bodies.lua",
    "server/live.lua",
    "server/gear.lua",
    "server/buffs.lua",
    "server/replay.lua",
    "server/news.lua",
    "server/match.lua",
    "server/fight.lua",
    "server/council.lua",
    "server/chat.lua",
    "server/stands.lua",
    "server/rooms.lua",
    "server/ranking.lua",
    "server/archive.lua",
    "server/schedule.lua",
    "server/challenge.lua",
    "server/window.lua",
    "server/pages.lua",
    "server/exports.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}
