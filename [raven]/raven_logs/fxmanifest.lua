fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_logs"
description "Central logs: SQL first, rate limited Discord copy, screenshots, video and a search page"
author "raven-clown"
version "1.28.0"

dependencies {
    "oxmysql",
}

server_scripts {
    "server/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.general.lua",
    "config/config.capture.lua",
    "config/config.events.lua",
    "config/config.database.lua",
    "config/config.city.lua",
    "config/config.database.city.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.city.server.lua",
    "server/lib/id.lua",
    "shared/domain/text.lua",
    "server/lib/batch.lua",
    "server/lib/db.lua",
    "shared/domain/image.lua",
    "shared/domain/external.lua",
    "server/lib/embed.lua",
    "shared/domain/fold.lua",
    "server/lib/sql.lua",
    "server/lib/base64.lua",
    "server/lib/sha256.lua",
    "server/lib/items_sql.lua",
    "server/lib/graph.lua",
    "server/lib/cars_sql.lua",
    "server/lib/history_sql.lua",
    "shared/domain/links.lua",
    "shared/domain/about.lua",
    "shared/domain/watch.lua",
    "shared/domain/economy.lua",
    "shared/domain/access.lua",
    "shared/domain/career.lua",
    "server/lib/economy_sql.lua",
    "server/people.lua",
    "server/journal.lua",
    "server/store.lua",
    "server/items.lua",
    "server/cars.lua",
    "server/media.lua",
    "server/discord.lua",
    "server/main.lua",
    "server/external.lua",
    "server/record.lua",
    "server/history.lua",
    "server/economy.lua",
    "server/city.lua",
    "server/deaths.lua",
    "server/guard.lua",
    "server/txadmin.lua",
    "server/http.lua",
}

client_scripts {
    "client/main.lua",
}
