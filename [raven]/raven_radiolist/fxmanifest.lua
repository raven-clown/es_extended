fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_radiolist"
description "The radio: join a channel, see who is on it and who talks. For pma-voice"
author "raven-clown"
version "1.1.0"

dependencies {
    "raven_core",
    "raven_lib",
}

ui_page "html/index.html"

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "@raven_lib/shared/domain/notice.lua",
    "config/config.general.lua",
    "config/config.channels.lua",
    "config/config.look.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/tags.lua",
    "shared/domain/rules.lua",
    "shared/domain/book.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.voice.client.lua",
    "config/functions/config.functions.client.lua",
    "client/page.lua",
    "client/main.lua",
    "client/radio.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.voice.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/channels.lua",
    "server/main.lua",
}

files {
    "html/index.html",
    "html/assets/*.*",
}
