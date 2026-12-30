fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_voice"
description "Voices of players near by, on the radio and in calls. Takes the place of pma-voice, scripts for it go on working"
author "raven-clown"
version "1.0.0"

dependencies {
    "/onesync",
    "raven_core",
    "raven_lib",
}

provide "pma-voice"
provide "tokovoip_script"

ui_page "html/index.html"

shared_scripts {
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.radio.lua",
    "config/config.look.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/settings.lua",
}

client_scripts {
    "config/functions/config.functions.client.lua",
    "shared/domain/ranges.lua",
    "shared/domain/reach.lua",
    "shared/domain/hear.lua",
    "shared/voice.lua",
    "client/voice.lua",
    "client/page.lua",
    "client/range.lua",
    "client/targets.lua",
    "client/radio.lua",
    "client/calls.lua",
    "client/own.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/pool.lua",
    "shared/domain/rooms.lua",
    "shared/domain/wish.lua",
    "shared/domain/seats.lua",
    "shared/voice.lua",
    "server/players.lua",
    "server/channels.lua",
    "server/radio.lua",
    "server/calls.lua",
    "server/mute.lua",
    "server/main.lua",
}

files {
    "html/index.html",
    "html/custom.css",
    "html/assets/*.*",
}

convar_category "raven_voice" {
    "The settings of pma-voice, they win over the config files",
    {
        { "Sound of the game", "$voice_useNativeAudio", "CV_BOOL", "false" },
        { "Sound with a direction", "$voice_use3dAudio", "CV_BOOL", "false" },
        { "Sound without a direction", "$voice_use2dAudio", "CV_BOOL", "false" },
        { "Only hear who is in range", "$voice_useSendingRangeOnly", "CV_BOOL", "false" },
        { "Address of another voice server", "$voice_externalAddress", "CV_STRING", "" },
        { "Port of another voice server", "$voice_externalPort", "CV_INT", "0" },
        { "What is printed (0, 1 or 4)", "$voice_debugMode", "CV_INT", "0" },
    },
}
