fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_breakdown"
description "Cars that take crash damage in the engine, lose power and finally break down without exploding, and a soft top speed for each model"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.classes.lua",
    "config/config.speeds.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/settings.lua",
    "shared/domain/damage.lua",
    "shared/domain/holds.lua",
    "shared/domain/speed.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "shared/domain/ledger.lua",
    "shared/domain/extras.lua",
    "client/car.lua",
    "client/pause.lua",
    "client/frames.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "server/main.lua",
}
