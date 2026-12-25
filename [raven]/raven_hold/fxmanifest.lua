fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_hold"
description "Carrying other players: bodies and living people who agreed, in poses of the config, with the server alone knowing who carries whom"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/notice.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.poses.lua",
    "config/config.zones.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/check.lua",
    "shared/domain/features.lua",
    "shared/domain/poses.lua",
    "shared/domain/rules.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/pose.lua",
    "client/question.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/book.lua",
    "shared/domain/forbid.lua",
    "server/people.lua",
    "server/after.lua",
    "server/follow.lua",
    "server/rot.lua",
    "server/holds.lua",
    "server/questions.lua",
    "server/main.lua",
}
