fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_gangsystem"
description "Gangs, families and other groups next to the job: tiers, ranks with rights, invitations, a board, vehicles, vaults, a shop for tickets, a ranking with prizes, a council that looks after them, and a history of who came and left"
author "raven-clown"
version "1.12.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.fields.lua",
    "config/config.logo.lua",
    "config/config.members.lua",
    "config/config.council.lua",
    "config/config.story.lua",
    "config/config.garage.lua",
    "config/config.vault.lua",
    "config/config.together.lua",
    "config/config.shop.lua",
    "config/config.welfare.lua",
    "config/config.ranking.lua",
    "config/config.types.lua",
    "config/types/*.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/limits.lua",
    "shared/domain/text.lua",
    "shared/domain/goods.lua",
    "shared/domain/welfare.lua",
    "shared/domain/ranking.lua",
    "shared/domain/fields.lua",
    "shared/domain/kinds.lua",
    "shared/domain/deeds.lua",
    "shared/domain/council.lua",
    "shared/domain/story.lua",
    "shared/domain/cars.lua",
    "shared/domain/logo.lua",
    "shared/domain/window.lua",
}

client_scripts {
    "@raven_core/lib/itempieces.lua",
    "@raven_lib/shared/domain/points.lua",
    "@raven_lib/adapters/points.lua",
    "@raven_lib/points.lua",
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.garage.server.lua",
    "config/functions/config.vault.server.lua",
    "config/functions/config.together.server.lua",
    "config/functions/config.bank.server.lua",
    "shared/domain/sign.lua",
    "config/functions/config.logos.server.lua",
    "shared/domain/book.lua",
    "shared/domain/rules.lua",
    "shared/domain/vault.lua",
    "shared/domain/together.lua",
    "server/state.lua",
    "server/wishes.lua",
    "server/logos.lua",
    "server/views.lua",
    "server/cards.lua",
    "server/stories.lua",
    "server/cars.lua",
    "server/vault.lua",
    "server/together.lua",
    "server/goods.lua",
    "server/shop.lua",
    "server/welfare.lua",
    "server/ranking.lua",
    "server/rewards.lua",
    "server/market.lua",
    "server/gangs.lua",
    "server/council.lua",
    "server/clock.lua",
    "server/main.lua",
    "server/exports.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/assets/*.*",
    "html/logos/*.*",
}
