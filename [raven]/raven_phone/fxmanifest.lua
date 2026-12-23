fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_phone"
description "A phone: lock and home screen, contacts, pictures from outside the game, clock, notes, weather, calculator and an app store other resources add their apps to"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.models.lua",
    "config/config.apps.lua",
    "config/config.pictures.lua",
    "config/config.sounds.lua",
    "config/config.weather.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/text.lua",
    "shared/domain/number.lua",
    "shared/domain/settings.lua",
    "shared/domain/apps.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/hand.lua",
    "client/apps.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.storage.server.lua",
    "shared/domain/picture.lua",
    "shared/domain/secret.lua",
    "server/people.lua",
    "server/pictures.lua",
    "server/apps.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/addon.js",
    "html/addon.css",
    "html/assets/*.*",
    "html/img/*.*",
}
