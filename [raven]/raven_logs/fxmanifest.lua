fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_logs"
description "Central logs: SQL first, rate limited Discord copy, screenshots, video and a search page"
author "raven-clown"
version "1.3.0"

dependencies {
    "oxmysql",
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "config/config.general.lua",
    "config/config.capture.lua",
    "server/lib/id.lua",
    "server/lib/text.lua",
    "server/lib/batch.lua",
    "server/lib/db.lua",
    "server/lib/image.lua",
    "server/lib/embed.lua",
    "server/lib/fold.lua",
    "server/lib/sql.lua",
    "server/lib/base64.lua",
    "server/lib/sha256.lua",
    "server/lib/items_sql.lua",
    "server/lib/graph.lua",
    "server/lib/cars_sql.lua",
    "server/people.lua",
    "server/journal.lua",
    "server/store.lua",
    "server/items.lua",
    "server/cars.lua",
    "server/media.lua",
    "server/discord.lua",
    "server/main.lua",
    "server/deaths.lua",
    "server/guard.lua",
    "server/txadmin.lua",
    "server/http.lua",
}

client_scripts {
    "client/main.lua",
}
