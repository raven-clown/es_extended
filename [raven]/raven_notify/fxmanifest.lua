fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_notify"
description "Notifications in one place: messages, item changes, messages that stay until removed, and texts sent as a number"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/row.lua",
    "config/config.general.lua",
    "config/config.templates.lua",
    "shared/domain/note.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "config/functions/config.functions.server.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
}
