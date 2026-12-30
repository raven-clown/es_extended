fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_notify"
description "Notifications in one place: messages, items, announcements, countdowns, key prompts, progress bars and sounds"
author "raven-clown"
version "1.6.1"

dependencies {
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/row.lua",
    "config/config.general.lua",
    "config/config.templates.lua",
    "config/config.panels.lua",
    "config/config.sounds.lua",
    "config/config.events.lua",
    "shared/domain/calls.lua",
    "shared/domain/note.lua",
    "shared/domain/look.lua",
    "shared/domain/panels.lua",
    "shared/domain/sound.lua",
}

client_scripts {
    "@raven_lib/adapters/act.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
    "client/sound.lua",
    "client/panels.lua",
    "client/prompts.lua",
    "client/progress.lua",
}

server_scripts {
    "server/console.lua",
    "config/functions/config.functions.server.lua",
    "server/send.lua",
    "server/main.lua",
    "server/panels.lua",
    "server/control.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
    "sounds/*.*",
}
