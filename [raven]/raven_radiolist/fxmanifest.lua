fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_radiolist"
description "The radio: rooms and channels, who is in them and who talks. For raven_voice or pma-voice"
author "raven-clown"
version "1.3.0"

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
    "config/config.features.lua",
    "config/config.rooms.lua",
    "config/config.pictures.lua",
    "shared/domain/tags.lua",
    "shared/domain/rules.lua",
    "shared/domain/book.lua",
    "shared/domain/frequency.lua",
    "shared/domain/settings.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.voice.client.lua",
    "config/functions/config.phone.client.lua",
    "config/functions/config.functions.client.lua",
    "client/page.lua",
    "client/quiet.lua",
    "client/main.lua",
    "client/window.lua",
    "client/radio.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.voice.server.lua",
    "config/functions/config.phone.server.lua",
    "config/functions/config.storage.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/channels.lua",
    "shared/domain/rooms.lua",
    "shared/domain/tries.lua",
    "shared/domain/desk.lua",
    "shared/domain/secret.lua",
    "shared/domain/picture.lua",
    "server/faces.lua",
    "server/rooms.lua",
    "server/requests.lua",
    "server/main.lua",
}

files {
    "html/index.html",
    "html/assets/*.*",
}
