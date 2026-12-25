fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_vault"
description "Personal, family, gang and job vaults for raven_core, shown in raven_inventory"
author "raven-clown"
version "2.14.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
    "raven_inventory",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.vaults.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "@raven_lib/shared/domain/things.lua",
    "shared/domain/texts.lua",
    "shared/domain/vault.lua",
    "shared/domain/owned.lua",
}

client_scripts {
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.inventory.client.lua",
    "config/functions/config.functions.client.lua",
    "client/screen.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "@raven_lib/shared/domain/storage.lua",
    "@raven_lib/adapters/storage.lua",
    "@raven_lib/storage.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.groups.server.lua",
    "server/registry.lua",
    "server/history.lua",
    "server/groups.lua",
    "server/seats.lua",
    "server/main.lua",
    "server/manage.lua",
}
