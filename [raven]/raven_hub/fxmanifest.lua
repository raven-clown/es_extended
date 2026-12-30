fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_hub"
description "The front page of the city: who is online, the rewards of the day, banners, what comes next, announcements, and buttons that lead to everything else. Buttons come from the config and from other scripts"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/things.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.features.lua",
    "config/config.buttons.lua",
    "config/config.banners.lua",
    "config/config.schedule.lua",
    "config/config.news.lua",
    "shared/domain/features.lua",
    "shared/domain/book.lua",
    "shared/domain/wire.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "config/functions/config.services.client.lua",
    "client/buttons.lua",
    "client/window.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.services.server.lua",
    "server/desk.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
    "images/*.*",
}
